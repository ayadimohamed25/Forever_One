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
import '../../../../shared/widgets/app_detail_kit.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../purchases/presentation/widgets/purchase_status.dart';
import '../../../finance/presentation/pages/payment_page.dart';
import '../../domain/entities/supplier_entity.dart';
import '../../domain/entities/supplier_purchase_entity.dart';
import '../pages/supplier_form_page.dart';
import '../providers/supplier_provider.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../pages/supplier_detail_page.dart';

/// Everything about one supplier, shared by the side panel (wide list) and
/// the full detail page (phones). [compact] = panel.
class SupplierDetailBody extends ConsumerStatefulWidget {
  final String supplierId;
  final bool compact;
  final VoidCallback? onChanged;

  const SupplierDetailBody({
    super.key,
    required this.supplierId,
    this.compact = false,
    this.onChanged,
  });

  @override
  ConsumerState<SupplierDetailBody> createState() => _SupplierDetailBodyState();
}

class _SupplierDetailBodyState extends ConsumerState<SupplierDetailBody> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void didUpdateWidget(SupplierDetailBody old) {
    super.didUpdateWidget(old);
    if (old.supplierId != widget.supplierId) Future.microtask(_load);
  }

  Future<void> _load() =>
      ref.read(supplierDetailProvider.notifier).load(widget.supplierId);

  Future<void> _launch(Uri uri) async {
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _edit(SupplierEntity s) async {
    final input = await openSupplierForm(context, existing: s);
    if (input == null) return;
    await ref.read(supplierListProvider.notifier).update(s.id, input);
    if (!mounted) return;
    widget.onChanged?.call();
    _load();
  }

  Future<void> _openPurchase(
    SupplierPurchaseEntity p,
    SupplierEntity s,
    AppLocalizations l10n,
  ) async {
    await screenNavigator(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          purchaseId: p.id,
          party: s.name,
          reference: p.displayNumber,
        ),
      ),
    );
    if (!mounted) return;
    widget.onChanged?.call();
    _load();
  }

  /// Delivery reliability tone: good from 80%, fair from 50%, poor below.
  Color _reliabilityColor(double rate) => rate >= 0.8
      ? AppColors.success
      : rate >= 0.5
      ? AppColors.warning
      : AppColors.danger;

  /// The same status as the Purchases list (delivery first, then payment).
  Widget _badge(SupplierPurchaseEntity p, AppLocalizations l10n) =>
      PurchaseStatusPill(
        purchaseStatusOf(
          status: p.status,
          total: p.total,
          paid: p.paid,
          expectedDate: p.expectedDate,
        ),
      );

  List<WebAction> _webActions(SupplierEntity s, AppLocalizations l10n) => [
    if ((s.phone ?? '').isNotEmpty)
      (
        icon: Icons.call_outlined,
        label: l10n.callAction,
        onTap: () => _launch(Uri(scheme: 'tel', path: s.phone)),
      ),
    if ((s.email ?? '').isNotEmpty)
      (
        icon: Icons.mail_outline,
        label: l10n.emailAction,
        onTap: () => _launch(Uri(scheme: 'mailto', path: s.email)),
      ),
    (icon: Icons.edit_outlined, label: l10n.edit, onTap: () => _edit(s)),
  ];

  Widget _reliability(SupplierEntity s, AppLocalizations l10n) {
    final rate = s.reliabilityRate;
    if (rate == null) {
      return Text(l10n.noDeliveryData, style: AppTheme.label);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${(rate * 100).toStringAsFixed(0)}% · ${l10n.onTimeDeliveries(s.onTimeDeliveries, s.trackedDeliveries)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.font(
            size: 14,
            weight: FontWeight.w600,
            tabularFigures: true,
          ),
        ),
        const SizedBox(height: 10),
        AppMeter(value: rate, color: _reliabilityColor(rate), height: 8),
      ],
    );
  }

  /// Web side panel.
  Widget _webPanel(
    SupplierEntity s,
    List<SupplierPurchaseEntity> purchases,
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
          child: Text(s.name, maxLines: 2, style: AppTheme.heading(size: 18)),
        ),
        Row(
          children: [
            Expanded(child: Text(s.contactPerson ?? '', style: AppTheme.label)),
            IconButton(
              tooltip: l10n.openSupplier,
              visualDensity: VisualDensity.compact,
              onPressed: () => screenNavigator(context).push(
                MaterialPageRoute(
                  builder: (_) => SupplierDetailPage(supplierId: s.id),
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
        WebActionTiles(_webActions(s, l10n)),
        const Divider(height: 32),
        Row(
          children: [
            Expanded(
              child: figure(
                l10n.amountOwed,
                formatDT(s.balance > 0 ? s.balance : 0),
                color: s.owesMoney ? AppColors.warningText : null,
              ),
            ),
            figure(l10n.orders, '${s.orderCount}'),
          ],
        ),
        const Divider(height: 32),
        Text(l10n.deliveryReliability, style: AppTheme.label),
        const SizedBox(height: 4),
        _reliability(s, l10n),
        const Divider(height: 32),
        Text(
          l10n.purchaseHistory,
          style: AppTheme.font(size: 14, weight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        if (purchases.isEmpty)
          Text(l10n.noPurchaseHistory, style: AppTheme.label)
        else
          for (final p in purchases)
            InkWell(
              onTap: () => _openPurchase(p, s, l10n),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatDate(p.createdAt),
                        style: AppTheme.label,
                      ),
                    ),
                    Text(
                      formatDT(p.total),
                      style: AppTheme.font(
                        size: 14,
                        weight: FontWeight.w600,
                        tabularFigures: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _badge(p, l10n),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  /// Web page (Stitch "Supplier details").
  Widget _web(
    SupplierEntity s,
    List<SupplierPurchaseEntity> purchases,
    ({List<double> values, List<DateTime> months}) months,
    String locale,
    AppLocalizations l10n,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WebEntityHeader(
        name: s.name,
        subtitle: s.contactPerson,
        actions: _webActions(s, l10n),
      ),
      const SizedBox(height: 20),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: WebStatCard(
                label: l10n.amountOwed,
                value: formatDT(s.balance > 0 ? s.balance : 0),
                color: s.owesMoney ? AppColors.warningText : null,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: WebStatCard(label: l10n.orders, value: '${s.orderCount}'),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: WebStatCard(
                label: l10n.deliveryReliability,
                child: _reliability(s, l10n),
              ),
            ),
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
                  title: l10n.commercialInfo,
                  child: WebInfoRows([
                    (
                      l10n.paymentTerms,
                      s.paymentTermsDays <= 0
                          ? l10n.paymentTermsCash
                          : l10n.paymentTermsDays(s.paymentTermsDays),
                    ),
                    (l10n.leadTime, '${s.leadTimeDays} ${l10n.days}'),
                    if ((s.taxId ?? '').trim().isNotEmpty)
                      (l10n.taxId, s.taxId!),
                    if ((s.bankAccount ?? '').trim().isNotEmpty)
                      (l10n.bankAccount, s.bankAccount!),
                    if ((s.phone ?? '').isNotEmpty)
                      (l10n.phone, formatPhone(s.phone)),
                    if ((s.email ?? '').isNotEmpty) (l10n.email, s.email!),
                    if ((s.address ?? '').isNotEmpty)
                      (l10n.address, s.address!),
                    if ((s.notes ?? '').trim().isNotEmpty)
                      (l10n.notes, s.notes!),
                  ]),
                ),
                const SizedBox(height: 20),
                WebCard(
                  title: l10n.purchases,
                  child: AppMonthBars(
                    values: months.values,
                    labels: [
                      for (final m in months.months)
                        DateFormat.MMM(locale).format(m),
                    ],
                    semanticLabel: l10n.purchases,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 6,
            child: WebCard(
              title: l10n.purchaseHistory,
              padding: EdgeInsets.zero,
              child: purchases.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: Text(
                        l10n.noPurchaseHistory,
                        style: AppTheme.label,
                      ),
                    )
                  : WebLineTable(
                      headers: [l10n.date, l10n.total, l10n.status],
                      widths: const [110, 130],
                      onRow: (i) => _openPurchase(purchases[i], s, l10n),
                      rows: [
                        for (final p in purchases)
                          [
                            Text(formatDate(p.createdAt), style: AppTheme.body),
                            Text(
                              formatDT(p.total),
                              style: AppTheme.font(
                                size: 14,
                                weight: FontWeight.w600,
                                tabularFigures: true,
                              ),
                            ),
                            _badge(p, l10n),
                          ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    ],
  );

  /// Phones (Stitch "Supplier details"): one card per subject.
  Widget _phone(
    SupplierEntity s,
    List<SupplierPurchaseEntity> purchases,
    double? rate,
    AppLocalizations l10n,
  ) {
    final commercial = <(String, String)>[
      (
        l10n.paymentTerms,
        s.paymentTermsDays <= 0
            ? l10n.paymentTermsCash
            : l10n.paymentTermsDays(s.paymentTermsDays),
      ),
      (l10n.leadTime, '${s.leadTimeDays} ${l10n.days}'),
      if ((s.taxId ?? '').trim().isNotEmpty) (l10n.taxId, s.taxId!),
      if ((s.bankAccount ?? '').trim().isNotEmpty)
        (l10n.bankAccount, s.bankAccount!),
    ];
    final contact = <(String, String)>[
      if ((s.phone ?? '').isNotEmpty) (l10n.phone, formatPhone(s.phone)),
      if ((s.email ?? '').isNotEmpty) (l10n.email, s.email!),
      if ((s.address ?? '').isNotEmpty) (l10n.address, s.address!),
      if ((s.notes ?? '').trim().isNotEmpty) (l10n.notes, s.notes!),
    ];

    final cards = <Widget>[
      AppDetailHeader(
        name: s.name,
        subtitle: s.contactPerson,
        actions: [
          if ((s.phone ?? '').isNotEmpty)
            (
              icon: Icons.call_outlined,
              label: l10n.callAction,
              onTap: () => _launch(Uri(scheme: 'tel', path: s.phone)),
            ),
          if ((s.email ?? '').isNotEmpty)
            (
              icon: Icons.mail_outline,
              label: l10n.emailAction,
              onTap: () => _launch(Uri(scheme: 'mailto', path: s.email)),
            ),
          (icon: Icons.edit_outlined, label: l10n.edit, onTap: () => _edit(s)),
        ],
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppSummaryCard(
              label: l10n.amountOwed,
              value: formatDT(s.balance > 0 ? s.balance : 0),
              valueColor: s.owesMoney ? AppColors.warningText : null,
            ),
          ),
          const SizedBox(width: AppSpacing.gap),
          Expanded(
            child: AppSummaryCard(label: l10n.orders, value: '${s.orderCount}'),
          ),
        ],
      ),
      AppDetailCard(
        title: l10n.deliveryReliability,
        trailing: rate == null
            ? null
            : FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  '${(rate * 100).toStringAsFixed(0)}% · ${l10n.onTimeDeliveries(s.onTimeDeliveries, s.trackedDeliveries)}',
                  maxLines: 1,
                  style: AppTheme.font(
                    size: 14,
                    color: AppColors.textSecondary,
                    tabularFigures: true,
                  ),
                ),
              ),
        child: rate == null
            ? Text(
                l10n.noDeliveryData,
                style: AppTheme.font(size: 15, color: AppColors.textSecondary),
              )
            : AppMeter(value: rate, color: _reliabilityColor(rate), height: 10),
      ),
      AppDetailCard(
        title: l10n.commercialInfo,
        child: Column(children: appDetailRows(commercial)),
      ),
      if (contact.isNotEmpty)
        AppDetailCard(
          title: l10n.contact,
          child: Column(children: appDetailRows(contact)),
        ),
      AppDetailCard(
        title: l10n.purchaseHistory,
        child: purchases.isEmpty
            ? Text(
                l10n.noPurchaseHistory,
                style: AppTheme.font(size: 15, color: AppColors.textSecondary),
              )
            : Column(
                children: [
                  for (var i = 0; i < purchases.length; i++)
                    AppPressable(
                      onTap: () => _openPurchase(purchases[i], s, l10n),
                      semanticLabel:
                          '${purchases[i].displayNumber ?? ''} ${formatDT(purchases[i].total)}',
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: i == purchases.length - 1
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
                                    (purchases[i].displayNumber ?? '')
                                            .isNotEmpty
                                        ? purchases[i].displayNumber!
                                        : formatDate(purchases[i].createdAt),
                                    style: AppTheme.font(
                                      size: 16,
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                  if ((purchases[i].displayNumber ?? '')
                                      .isNotEmpty)
                                    Text(
                                      formatDate(purchases[i].createdAt),
                                      style: AppTheme.font(
                                        size: 14,
                                        color: AppColors.textSecondary,
                                        tabularFigures: true,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formatDT(purchases[i].total),
                                  style: AppTheme.font(
                                    size: 17,
                                    weight: FontWeight.w700,
                                    tabularFigures: true,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _badge(purchases[i], l10n),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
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
    final state = ref.watch(supplierDetailProvider);
    final s = state.supplier;

    if (state.isLoading || (s == null && state.error == null)) {
      return const AppPanelSkeleton();
    }
    if (s == null || s.id != widget.supplierId) {
      return AppPanelError(
        message: errorText(state.error, l10n),
        retryLabel: l10n.retry,
        onRetry: _load,
      );
    }

    final rate = s.reliabilityRate;
    final months = lastMonths([
      for (final p in state.purchases) (p.createdAt, p.total),
    ]);
    final locale = Localizations.localeOf(context).toString();
    final purchases = widget.compact
        ? state.purchases.take(5).toList()
        : state.purchases;

    if (isDesktopLayout(context)) {
      return widget.compact
          ? _webPanel(s, purchases, l10n)
          : _web(s, purchases, months, locale, l10n);
    }
    if (!widget.compact && MediaQuery.sizeOf(context).width < 840) {
      return _phone(s, purchases, rate, l10n);
    }

    final sections = <Widget>[
      Row(
        children: [
          AppAvatar(s.name, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: widget.compact ? 32 : 0),
                  child: Text(
                    s.name,
                    maxLines: 2,
                    style: AppTheme.heading(size: 18),
                  ),
                ),
                if ((s.contactPerson ?? '').isNotEmpty)
                  Text(s.contactPerson!, style: AppTheme.label),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            onPressed: () => _edit(s),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(l10n.edit),
          ),
          if ((s.phone ?? '').isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => _launch(Uri(scheme: 'tel', path: s.phone)),
              icon: const Icon(Icons.call_outlined, size: 18),
              label: Text(l10n.phone),
            ),
          if ((s.email ?? '').isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => _launch(Uri(scheme: 'mailto', path: s.email)),
              icon: const Icon(Icons.mail_outline, size: 18),
              label: Text(l10n.email),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: AppStatTile(
              label: l10n.amountOwed,
              value: formatDT(s.balance > 0 ? s.balance : 0),
              color: s.owesMoney ? AppColors.warningText : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppStatTile(label: l10n.orders, value: '${s.orderCount}'),
          ),
        ],
      ),
      AppPanelSection(
        title: l10n.deliveryReliability,
        trailing: rate == null
            ? null
            : Text(
                '${(rate * 100).toStringAsFixed(0)}% · ${l10n.onTimeDeliveries(s.onTimeDeliveries, s.trackedDeliveries)}',
                style: AppTheme.font(
                  size: 12,
                  weight: FontWeight.w600,
                  tabularFigures: true,
                  color: AppColors.textOn(_reliabilityColor(rate)),
                ),
              ),
        child: rate == null
            ? Text(l10n.noDeliveryData, style: AppTheme.label)
            : AppMeter(value: rate, color: _reliabilityColor(rate), height: 8),
      ),
      AppPanelSection(
        title: l10n.purchases,
        child: AppMonthBars(
          values: months.values,
          labels: [
            for (final m in months.months) DateFormat.MMM(locale).format(m),
          ],
          semanticLabel: l10n.purchases,
        ),
      ),
      AppPanelSection(
        title: l10n.purchaseHistory,
        child: purchases.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l10n.noPurchaseHistory, style: AppTheme.label),
              )
            : Column(
                children: [
                  for (final p in purchases)
                    InkWell(
                      onTap: () => _openPurchase(p, s, l10n),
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
                                    formatDT(p.total),
                                    style: AppTheme.money,
                                  ),
                                  Text(
                                    [
                                      if ((p.displayNumber ?? '').isNotEmpty)
                                        p.displayNumber!,
                                      formatDate(p.createdAt),
                                    ].join(' · '),
                                    style: AppTheme.label,
                                  ),
                                ],
                              ),
                            ),
                            _badge(p, l10n),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
      if (!widget.compact)
        AppPanelSection(
          title: l10n.commercialInfo,
          child: Column(
            children: [
              if (s.taxId != null && s.taxId!.isNotEmpty)
                AppInfoRow(
                  icon: Icons.badge_outlined,
                  label: l10n.taxId,
                  value: s.taxId!,
                ),
              AppInfoRow(
                icon: Icons.schedule,
                label: l10n.leadTime,
                value: '${s.leadTimeDays} ${l10n.days}',
              ),
              AppInfoRow(
                icon: Icons.payments_outlined,
                label: l10n.paymentTerms,
                value: s.paymentTermsDays <= 0
                    ? l10n.paymentTermsCash
                    : l10n.paymentTermsDays(s.paymentTermsDays),
              ),
              if (s.bankAccount != null && s.bankAccount!.isNotEmpty)
                AppInfoRow(
                  icon: Icons.account_balance_outlined,
                  label: l10n.bankAccount,
                  value: s.bankAccount!,
                ),
              if ((s.address ?? '').isNotEmpty)
                AppInfoRow(
                  icon: Icons.place_outlined,
                  label: l10n.address,
                  value: s.address!,
                ),
              if (s.notes != null && s.notes!.isNotEmpty)
                AppInfoRow(
                  icon: Icons.notes,
                  label: l10n.notes,
                  value: s.notes!,
                ),
            ],
          ),
        ),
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
