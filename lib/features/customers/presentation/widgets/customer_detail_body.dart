import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_data_table.dart';
import '../../../../shared/widgets/app_motion.dart';
import '../../../../shared/widgets/app_side_panel.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_detail_kit.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../finance/presentation/pages/payment_page.dart';
import '../../domain/entities/customer_entity.dart';
import '../../domain/entities/customer_sale_entity.dart';
import '../providers/customer_provider.dart';
import 'customer_form_route.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../pages/customer_detail_page.dart';

/// Everything about one customer, shared by the side panel (wide list) and
/// the full detail page (phones), so there is one way to show a customer.
///
/// [compact] (panel) shows the 5 latest sales and skips the long info
/// sections; the page shows everything.
class CustomerDetailBody extends ConsumerStatefulWidget {
  final String customerId;
  final bool compact;

  /// Called after an edit or a payment, so the list can refresh.
  final VoidCallback? onChanged;

  const CustomerDetailBody({
    super.key,
    required this.customerId,
    this.compact = false,
    this.onChanged,
  });

  @override
  ConsumerState<CustomerDetailBody> createState() => _CustomerDetailBodyState();
}

class _CustomerDetailBodyState extends ConsumerState<CustomerDetailBody> {
  /// Phone: the card lists the 5 latest invoices; "See all" shows the rest.
  bool _allInvoices = false;
  int _invoiceTotal = 0;
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void didUpdateWidget(CustomerDetailBody old) {
    super.didUpdateWidget(old);
    if (old.customerId != widget.customerId) Future.microtask(_load);
  }

  Future<void> _load() =>
      ref.read(customerDetailProvider.notifier).load(widget.customerId);

  Future<void> _launch(Uri uri) async {
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _edit(CustomerEntity c) async {
    final input = await openCustomerForm(context, existing: c);
    if (input == null) return;
    await ref.read(customerListProvider.notifier).update(c.id, input);
    if (!mounted) return;
    widget.onChanged?.call();
    _load();
  }

  Future<void> _openSale(
    CustomerSaleEntity s,
    CustomerEntity c,
    AppLocalizations l10n,
  ) async {
    await screenNavigator(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          saleId: s.id,
          party: c.name,
          reference: s.displayNumber,
          dueDate: s.dueDate,
        ),
      ),
    );
    if (!mounted) return;
    widget.onChanged?.call();
    _load();
  }

  String _lastOrder(CustomerEntity c, AppLocalizations l10n) {
    final days = c.daysSinceLastPurchase;
    if (days == null) return l10n.never;
    if (days == 0) return l10n.today;
    return l10n.daysAgo(days);
  }

  Widget _saleBadge(CustomerSaleEntity s, AppLocalizations l10n) =>
      AppStatusPill(
        s.isFullyPaid
            ? AppStatus.paid
            : s.isOverdue
            ? AppStatus.overdue
            : s.paid > 0.009
            ? AppStatus.partiallyPaid
            : AppStatus.unpaid,
      );

  List<WebAction> _webActions(CustomerEntity c, AppLocalizations l10n) => [
    if ((c.phone ?? '').isNotEmpty) ...[
      (
        icon: Icons.call_outlined,
        label: l10n.callAction,
        onTap: () => _launch(Uri(scheme: 'tel', path: c.phone)),
      ),
      (
        icon: Icons.sms_outlined,
        label: l10n.messageAction,
        onTap: () => _launch(Uri(scheme: 'sms', path: c.phone)),
      ),
    ],
    if ((c.email ?? '').isNotEmpty)
      (
        icon: Icons.mail_outline,
        label: l10n.emailAction,
        onTap: () => _launch(Uri(scheme: 'mailto', path: c.email)),
      ),
    (icon: Icons.edit_outlined, label: l10n.edit, onTap: () => _edit(c)),
  ];

  Widget _invoiceTable(
    CustomerEntity c,
    List<CustomerSaleEntity> sales,
    AppLocalizations l10n, {
    required bool narrow,
  }) => sales.isEmpty
      ? Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Text(l10n.noPurchaseHistory, style: AppTheme.label),
        )
      : WebLineTable(
          headers: [l10n.date, l10n.total, l10n.status],
          widths: [narrow ? 110 : 160, narrow ? 120 : 150],
          onRow: (i) => _openSale(sales[i], c, l10n),
          rows: [
            for (final s in sales)
              [
                Text(formatDate(s.createdAt), style: AppTheme.body),
                Text(
                  formatDT(s.total),
                  style: AppTheme.font(
                    size: 14,
                    weight: FontWeight.w600,
                    tabularFigures: true,
                  ),
                ),
                _saleBadge(s, l10n),
              ],
          ],
        );

  Widget _usage(CustomerEntity c, Color color, AppLocalizations l10n) {
    final balance = c.balance > 0 ? c.balance : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.amountOfLimit(formatDT(balance), formatDT(c.creditLimit)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.font(
            size: 14,
            weight: FontWeight.w600,
            tabularFigures: true,
          ),
        ),
        const SizedBox(height: 10),
        AppMeter(value: c.creditUsage, color: color, height: 8),
      ],
    );
  }

  /// Web side panel (Stitch "Customers").
  Widget _webPanel(
    CustomerEntity c,
    List<CustomerSaleEntity> sales,
    Color usageColor,
    AppLocalizations l10n,
  ) {
    Widget figure(String label, String value, {Color? color}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.label),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTheme.heading(
            size: 18,
            color: color ?? AppColors.textPrimary,
            tabularFigures: true,
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 32),
          child: Text(c.name, maxLines: 2, style: AppTheme.heading(size: 18)),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                '${l10n.lastOrder}: ${_lastOrder(c, l10n)}',
                style: AppTheme.label,
              ),
            ),
            IconButton(
              tooltip: l10n.openCustomer,
              visualDensity: VisualDensity.compact,
              onPressed: () => screenNavigator(context).push(
                MaterialPageRoute(
                  builder: (_) => CustomerDetailPage(customerId: c.id),
                ),
              ),
              icon: const Icon(
                Icons.open_in_full,
                size: 16,
                color: AppColors.iconMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        WebActionTiles(_webActions(c, l10n)),
        const Divider(height: 32),
        Row(
          children: [
            Expanded(
              child: figure(
                l10n.outstandingBalance,
                formatDT(c.balance > 0 ? c.balance : 0),
                color: c.isOverdue || c.isOverCreditLimit
                    ? AppColors.dangerText
                    : null,
              ),
            ),
            figure(l10n.orders, '${c.orderCount}'),
          ],
        ),
        if (c.creditLimit > 0) ...[
          const Divider(height: 32),
          Text(l10n.creditUsage, style: AppTheme.label),
          const SizedBox(height: 4),
          _usage(c, usageColor, l10n),
        ],
        const Divider(height: 32),
        Text(
          l10n.recentInvoices,
          style: AppTheme.font(size: 14, weight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        if (sales.isEmpty)
          Text(l10n.noPurchaseHistory, style: AppTheme.label)
        else
          for (final s in sales)
            InkWell(
              onTap: () => _openSale(s, c, l10n),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatDate(s.createdAt),
                        style: AppTheme.label,
                      ),
                    ),
                    Text(
                      formatDT(s.total),
                      style: AppTheme.font(
                        size: 14,
                        weight: FontWeight.w600,
                        tabularFigures: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _saleBadge(s, l10n),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  /// Web page (Stitch "Customer details").
  Widget _web(
    CustomerEntity c,
    List<CustomerSaleEntity> sales,
    ({List<double> values, List<DateTime> months}) months,
    Color usageColor,
    String locale,
    AppLocalizations l10n,
  ) {
    final first = months.values.indexWhere((v) => v > 0);
    final from = first < 0 ? months.values.length - 3 : first;
    final start = from.clamp(0, months.values.length - 3);
    final values = months.values.sublist(start);
    final monthDates = months.months.sublist(start);
    final shown = _allInvoices ? sales : sales.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WebEntityHeader(
          name: c.name,
          subtitle: '${l10n.lastOrder}: ${_lastOrder(c, l10n)}',
          actions: _webActions(c, l10n),
        ),
        const SizedBox(height: 20),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: WebStatCard(
                  label: l10n.outstandingBalance,
                  value: formatDT(c.balance > 0 ? c.balance : 0),
                  color: c.isOverdue || c.isOverCreditLimit
                      ? AppColors.dangerText
                      : null,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: WebStatCard(
                  label: l10n.orders,
                  value: '${c.orderCount}',
                ),
              ),
              if (c.creditLimit > 0) ...[
                const SizedBox(width: 20),
                Expanded(
                  child: WebStatCard(
                    label: l10n.creditUsage,
                    child: _usage(c, usageColor, l10n),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WebCard(
                    title: l10n.purchasesPerMonth,
                    child: AppMonthBars(
                      values: values,
                      labels: [
                        for (final m in monthDates)
                          DateFormat.MMM(locale).format(m),
                      ],
                      valueLabels: [for (final v in values) formatDT(v)],
                      height: 180,
                      semanticLabel: l10n.purchasesPerMonth,
                    ),
                  ),
                  const SizedBox(height: 20),
                  WebCard(
                    title: l10n.commercialInfo,
                    child: WebInfoRows([
                      if ((c.taxId ?? '').trim().isNotEmpty)
                        (l10n.taxId, c.taxId!),
                      (
                        l10n.paymentTerms,
                        c.paymentTermsDays <= 0
                            ? l10n.paymentTermsCash
                            : l10n.paymentTermsDays(c.paymentTermsDays),
                      ),
                      (l10n.creditLimit, formatDT(c.creditLimit)),
                      if ((c.phone ?? '').isNotEmpty)
                        (l10n.phone, formatPhone(c.phone)),
                      if ((c.email ?? '').isNotEmpty) (l10n.email, c.email!),
                      if ((c.address ?? '').isNotEmpty)
                        (l10n.address, c.address!),
                      if ((c.notes ?? '').trim().isNotEmpty)
                        (l10n.notes, c.notes!),
                    ]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 6,
              child: WebCard(
                title: l10n.recentInvoices,
                padding: EdgeInsets.zero,
                trailing: !_allInvoices && sales.length > shown.length
                    ? TextButton(
                        onPressed: () => setState(() => _allInvoices = true),
                        child: Text('${l10n.seeAll} (${sales.length})'),
                      )
                    : null,
                child: _invoiceTable(c, shown, l10n, narrow: true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Phones (Stitch "Customer details"): one card per subject.
  Widget _phone(
    CustomerEntity c,
    List<CustomerSaleEntity> sales,
    ({List<double> values, List<DateTime> months}) months,
    Color usageColor,
    String locale,
    AppLocalizations l10n,
  ) {
    // Months before the first purchase are empty bars: start there (at
    // least the last three months stay).
    final first = months.values.indexWhere((v) => v > 0);
    final from = first < 0 ? months.values.length - 3 : first;
    final start = from.clamp(0, months.values.length - 3);
    final values = months.values.sublist(start);
    final monthDates = months.months.sublist(start);
    final balance = c.balance > 0 ? c.balance : 0.0;

    final cards = <Widget>[
      AppDetailHeader(
        name: c.name,
        subtitle: '${l10n.lastOrder}: ${_lastOrder(c, l10n)}',
        actions: [
          if ((c.phone ?? '').isNotEmpty) ...[
            (
              icon: Icons.call_outlined,
              label: l10n.callAction,
              onTap: () => _launch(Uri(scheme: 'tel', path: c.phone)),
            ),
            (
              icon: Icons.sms_outlined,
              label: l10n.messageAction,
              onTap: () => _launch(Uri(scheme: 'sms', path: c.phone)),
            ),
          ],
          if ((c.email ?? '').isNotEmpty)
            (
              icon: Icons.mail_outline,
              label: l10n.emailAction,
              onTap: () => _launch(Uri(scheme: 'mailto', path: c.email)),
            ),
          (icon: Icons.edit_outlined, label: l10n.edit, onTap: () => _edit(c)),
        ],
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppSummaryCard(
              label: l10n.outstandingBalance,
              value: formatDT(balance),
              tone: c.isOverCreditLimit ? AppStatusTone.danger : null,
            ),
          ),
          const SizedBox(width: AppSpacing.gap),
          Expanded(
            child: AppSummaryCard(label: l10n.orders, value: '${c.orderCount}'),
          ),
        ],
      ),
      if (c.creditLimit > 0)
        AppDetailCard(
          title: l10n.creditUsage,
          trailing: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              l10n.amountOfLimit(formatDT(balance), formatDT(c.creditLimit)),
              maxLines: 1,
              style: AppTheme.font(
                size: 14,
                color: AppColors.textSecondary,
                tabularFigures: true,
              ),
            ),
          ),
          child: AppMeter(value: c.creditUsage, color: usageColor, height: 10),
        ),
      AppDetailCard(
        title: l10n.purchasesPerMonth,
        child: AppMonthBars(
          values: values,
          labels: [
            for (final m in monthDates) DateFormat.MMM(locale).format(m),
          ],
          valueLabels: [for (final v in values) formatDT(v)],
          labelSize: 15,
          height: 120,
          semanticLabel: l10n.purchasesPerMonth,
        ),
      ),
      AppDetailCard(
        title: l10n.recentInvoices,
        child: sales.isEmpty
            ? Text(
                l10n.noPurchaseHistory,
                style: AppTheme.font(size: 15, color: AppColors.textSecondary),
              )
            : Column(
                children: [
                  for (var i = 0; i < sales.length; i++)
                    AppPressable(
                      onTap: () => _openSale(sales[i], c, l10n),
                      semanticLabel:
                          '${formatDate(sales[i].createdAt)} ${formatDT(sales[i].total)}',
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: i == sales.length - 1
                              ? null
                              : const Border(
                                  bottom: BorderSide(color: AppColors.border),
                                ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    formatDate(sales[i].createdAt),
                                    style: AppTheme.font(
                                      size: 16,
                                      weight: FontWeight.w500,
                                      tabularFigures: true,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatDT(sales[i].total),
                                    style: AppTheme.font(
                                      size: 18,
                                      weight: FontWeight.w700,
                                      tabularFigures: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _saleBadge(sales[i], l10n),
                          ],
                        ),
                      ),
                    ),
                  if (!_allInvoices && _invoiceTotal > sales.length)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => setState(() => _allInvoices = true),
                        child: Text('${l10n.seeAll} ($_invoiceTotal)'),
                      ),
                    ),
                ],
              ),
      ),
      AppDetailCard(
        title: l10n.commercialInfo,
        child: Column(
          children: appDetailRows([
            if (c.taxId != null && c.taxId!.trim().isNotEmpty)
              (l10n.taxId, c.taxId!),
            (
              l10n.paymentTerms,
              c.paymentTermsDays <= 0
                  ? l10n.paymentTermsCash
                  : l10n.paymentTermsDays(c.paymentTermsDays),
            ),
            (l10n.creditLimit, formatDT(c.creditLimit)),
            if ((c.phone ?? '').isNotEmpty) (l10n.phone, formatPhone(c.phone)),
            if ((c.email ?? '').isNotEmpty) (l10n.email, c.email!),
            if ((c.address ?? '').isNotEmpty) (l10n.address, c.address!),
            if (c.notes != null && c.notes!.trim().isNotEmpty)
              (l10n.notes, c.notes!),
          ]),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.gap),
          AppEntrance(index: i, stagger: AppMotion.stagger, child: cards[i]),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(customerDetailProvider);
    final c = state.customer;

    if (state.isLoading || (c == null && state.error == null)) {
      return const AppPanelSkeleton();
    }
    if (c == null || c.id != widget.customerId) {
      return AppPanelError(
        message: errorText(state.error, l10n),
        retryLabel: l10n.retry,
        onRetry: _load,
      );
    }

    final usageColor = c.isOverCreditLimit
        ? AppColors.danger
        : c.isNearCreditLimit
        ? AppColors.warning
        : AppColors.primary;
    final months = lastMonths([
      for (final s in state.sales) (s.createdAt, s.total),
    ]);
    final locale = Localizations.localeOf(context).toString();
    final sales = widget.compact ? state.sales.take(5).toList() : state.sales;

    if (isDesktopLayout(context)) {
      return widget.compact
          ? _webPanel(c, sales, usageColor, l10n)
          : _web(c, sales, months, usageColor, locale, l10n);
    }

    if (!widget.compact && MediaQuery.sizeOf(context).width < 840) {
      _invoiceTotal = sales.length;
      final shown = _allInvoices ? sales : sales.take(5).toList();
      return _phone(c, shown, months, usageColor, locale, l10n);
    }

    final sections = <Widget>[
      // ── Identity ──
      Row(
        children: [
          AppAvatar(c.name, size: 48, square: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  // Room for the panel's close button.
                  padding: EdgeInsets.only(right: widget.compact ? 32 : 0),
                  child: Text(
                    c.name,
                    maxLines: 2,
                    style: AppTheme.heading(size: 18),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${l10n.lastOrder}: ${_lastOrder(c, l10n)}',
                  style: AppTheme.label,
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      // ── Actions ──
      // Phones: a row of large round actions, as on the mobile board (the
      // thumb reaches them, and Message opens the SMS app directly).
      if (!widget.compact && MediaQuery.sizeOf(context).width < 840)
        Row(
          children: [
            for (final (icon, label, onTap, primary) in [
              if ((c.phone ?? '').isNotEmpty) ...[
                (
                  Icons.call_outlined,
                  l10n.callAction,
                  () => _launch(Uri(scheme: 'tel', path: c.phone)),
                  false,
                ),
                (
                  Icons.sms_outlined,
                  l10n.messageAction,
                  () => _launch(Uri(scheme: 'sms', path: c.phone)),
                  false,
                ),
              ],
              if ((c.email ?? '').isNotEmpty)
                (
                  Icons.mail_outline,
                  l10n.emailAction,
                  () => _launch(Uri(scheme: 'mailto', path: c.email)),
                  false,
                ),
              (Icons.edit_outlined, l10n.edit, () => _edit(c), true),
            ])
              Expanded(
                child: _RoundAction(
                  icon: icon,
                  label: label,
                  onTap: onTap,
                  primary: primary,
                ),
              ),
          ],
        )
      else
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => _edit(c),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(l10n.edit),
            ),
            if ((c.phone ?? '').isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => _launch(Uri(scheme: 'tel', path: c.phone)),
                icon: const Icon(Icons.call_outlined, size: 18),
                label: Text(l10n.callCustomer),
              ),
            if ((c.email ?? '').isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => _launch(Uri(scheme: 'mailto', path: c.email)),
                icon: const Icon(Icons.mail_outline, size: 18),
                label: Text(l10n.sendEmail),
              ),
          ],
        ),
      const SizedBox(height: 16),
      // ── Figures ──
      Row(
        children: [
          Expanded(
            child: AppStatTile(
              label: l10n.outstandingBalance,
              value: formatDT(c.balance > 0 ? c.balance : 0),
              color: c.owesMoney ? AppColors.dangerText : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppStatTile(label: l10n.orders, value: '${c.orderCount}'),
          ),
        ],
      ),
      // ── Credit usage ──
      if (c.creditLimit > 0)
        AppPanelSection(
          title: l10n.creditUsage,
          trailing: Text(
            '${formatDT(c.balance > 0 ? c.balance : 0)} / ${formatDT(c.creditLimit)}',
            style: AppTheme.font(
              size: 12,
              weight: FontWeight.w600,
              tabularFigures: true,
            ),
          ),
          child: AppMeter(value: c.creditUsage, color: usageColor, height: 8),
        ),
      // ── Purchases per month ──
      AppPanelSection(
        title: l10n.totalPurchases,
        child: AppMonthBars(
          values: months.values,
          labels: [
            for (final m in months.months) DateFormat.MMM(locale).format(m),
          ],
          semanticLabel: l10n.totalPurchases,
        ),
      ),
      // ── Recent sales ──
      AppPanelSection(
        title: l10n.purchaseHistory,
        child: sales.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l10n.noPurchaseHistory, style: AppTheme.label),
              )
            : Column(
                children: [
                  for (final s in sales)
                    InkWell(
                      onTap: () => _openSale(s, c, l10n),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    formatDT(s.total),
                                    style: AppTheme.money,
                                  ),
                                  Text(
                                    formatDate(s.createdAt),
                                    style: AppTheme.label,
                                  ),
                                ],
                              ),
                            ),
                            _saleBadge(s, l10n),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
      if (!widget.compact) ...[
        AppPanelSection(
          title: l10n.commercialInfo,
          child: Column(
            children: [
              if (c.taxId != null && c.taxId!.trim().isNotEmpty)
                AppInfoRow(
                  icon: Icons.badge_outlined,
                  label: l10n.taxId,
                  value: c.taxId!,
                ),
              AppInfoRow(
                icon: Icons.payments_outlined,
                label: l10n.paymentTerms,
                value: c.paymentTermsDays <= 0
                    ? l10n.paymentTermsCash
                    : l10n.paymentTermsDays(c.paymentTermsDays),
              ),
              AppInfoRow(
                icon: Icons.credit_card_outlined,
                label: l10n.creditLimit,
                value: formatDT(c.creditLimit),
              ),
              if ((c.address ?? '').isNotEmpty)
                AppInfoRow(
                  icon: Icons.place_outlined,
                  label: l10n.address,
                  value: c.address!,
                ),
              if (c.notes != null && c.notes!.trim().isNotEmpty)
                AppInfoRow(
                  icon: Icons.notes_outlined,
                  label: l10n.notes,
                  value: c.notes!,
                ),
            ],
          ),
        ),
      ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++)
          AppEntrance(index: i, stagger: AppMotion.stagger, child: sections[i]),
      ],
    );
  }
}

/// Phones: a 52px rounded square with its label under it (Call, Message…).
class _RoundAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      semanticLabel: label,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: primary ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: primary ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Icon(
                icon,
                size: 21,
                color: primary ? Colors.white : AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.font(
                size: 12,
                weight: FontWeight.w500,
                color: AppColors.textLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
