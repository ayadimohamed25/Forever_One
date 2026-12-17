import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../finance/presentation/pages/payment_page.dart';
import '../../domain/entities/sale_entity.dart';
import '../providers/sale_provider.dart';
import 'create_sale_page.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../shared/widgets/app_data_table.dart';
import '../../../../shared/widgets/app_invoice_panel.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_side_panel.dart';
import '../../domain/repositories/sale_repository.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/router/screen_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../shared/widgets/app_cancel_dialog.dart';

class SalesPage extends ConsumerStatefulWidget {
  const SalesPage({super.key, this.initialSelectedId});

  /// The row whose panel is open from the start.
  final String? initialSelectedId;

  @override
  ConsumerState<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends ConsumerState<SalesPage> {
  final _fabCompact = ValueNotifier<bool>(false);
  final searchController = TextEditingController();
  bool searchVisible = false;

  /// The sale open in the side panel (wide screens only).
  late String? selectedId = widget.initialSelectedId;

  /// Wide: open the invoice panel. Phone: the invoice on its own screen,
  /// with Record payment and Edit in a bar at the bottom.
  void _open(SaleEntity s, AppLocalizations l10n) {
    if (AppBreakpoints.isDesktopWindow(context)) {
      setState(() => selectedId = s.id);
    } else {
      _openInvoice(s, l10n);
    }
  }

  Future<void> _openInvoice(SaleEntity row, AppLocalizations l10n) async {
    final nav = screenNavigator(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
    );
    await openScreen(
      context,
      '/sales/${row.id}',
      (_) => AppInvoicePage(
        title: row.displayNumber ?? l10n.sale,
        body: _invoice(row, l10n, phone: true),
        primary: row.isCancelled || row.isFullyPaid || !ref.can('manage_payments')
            ? null
            : FilledButton(
                style: FilledButton.styleFrom(shape: shape),
                onPressed: () {
                  nav.pop();
                  _openPayment(row, l10n);
                },
                child: Text(l10n.recordThePayment),
              ),
        // Same outlined button with a pencil as the purchase page.
        secondary: row.isCancelled || !ref.can('manage_sales')
            ? null
            : OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  shape: shape,
                ),
                onPressed: () {
                  nav.pop();
                  _edit(row, l10n);
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(l10n.edit),
              ),
        tertiary: row.isCancelled || !ref.can('cancel_sales')
            ? null
            : TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  foregroundColor: AppColors.danger,
                ),
                onPressed: () async {
                  final done = await _cancel(row, l10n);
                  if (done && mounted) nav.pop();
                },
                icon: const Icon(Icons.block_outlined, size: 18),
                label: Text(l10n.cancelSale),
              ),
      ),
    );
    if (mounted) ref.read(saleListProvider.notifier).load();
  }

  Widget _panel(SaleEntity row, AppLocalizations l10n) => AppSidePanel(
    closeLabel: l10n.close,
    onClose: () => setState(() => selectedId = null),
    child: _invoice(row, l10n),
  );

  Widget _invoice(SaleEntity row, AppLocalizations l10n, {bool phone = false}) {
    return AppDetailLoader<SaleDetail>(
      // A payment or edit changes the row; reload the panel with it.
      key: ValueKey('${row.id}-${row.paid}-${row.total}'),
      id: row.id,
      load: (id) => ref.read(saleRepositoryProvider).getSaleDetail(id),
      errorMessage: (code) => errorText(code, l10n),
      retryLabel: l10n.retry,
      builder: (d) => AppInvoicePanel(
        party: row.customerName,
        reference: row.displayNumber,
        status: AppStatusPill(_status(row)),
        cancelled: row.isCancelled,
        notice: row.isCancelled
            ? [
                if ((row.creditNoteNumber ?? '').isNotEmpty)
                  '${l10n.creditNote}: ${row.creditNoteNumber}',
                if ((row.cancelReason ?? '').isNotEmpty)
                  '${l10n.cancelReason}: ${row.cancelReason}',
              ].join('\n')
            : null,
        dates: [
          l10n.issuedOn(formatDate(row.createdAt)),
          if (row.dueDate != null) l10n.dueOn(formatDate(row.dueDate!)),
          // The optional reference typed in by the user, if any.
          if ((row.number ?? '').isNotEmpty && (row.reference ?? '').isNotEmpty)
            '${l10n.reference}: ${row.reference}',
        ].join(' · '),
        subtotal: row.subtotalHt,
        vat: row.totalVat,
        total: row.total,
        paid: row.paid,
        phone: phone,
        onOpen: phone ? null : () => _openInvoice(row, l10n),
        lines: [
          for (final l in d.lines)
            AppInvoiceLine(l.productName, l.quantity, l.quantity * l.unitPrice),
        ],
        // Phones keep them in the page's bottom area instead.
        actions: phone && !isDesktopLayout(context)
            ? const []
            : row.isCancelled
            ? const []
            : [
                if (!row.isFullyPaid && ref.can('manage_payments'))
                  FilledButton.icon(
                    onPressed: () {
                      // The web invoice page closes first, as the phone's does.
                      if (phone) screenNavigator(context).pop();
                      _openPayment(row, l10n);
                    },
                    icon: const Icon(Icons.payments_outlined, size: 18),
                    label: Text(l10n.recordThePayment),
                  ),
                if (ref.can('manage_sales'))
                  OutlinedButton.icon(
                  onPressed: () {
                    if (phone) screenNavigator(context).pop();
                    _edit(row, l10n);
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.edit),
                ),
                if (ref.can('cancel_sales'))
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    onPressed: () async {
                      final done = await _cancel(row, l10n);
                      if (done && phone && mounted) {
                        screenNavigator(context).pop();
                      }
                    },
                    icon: const Icon(Icons.block_outlined, size: 18),
                    label: Text(l10n.cancelSale),
                  ),
              ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(saleListProvider.notifier).load());
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    AppSnack.show(context, message, error: isError);
  }

  Future<void> _openPayment(SaleEntity s, AppLocalizations l10n) async {
    await openScreen(
      context,
      '/sales/${s.id}/payment',
      (_) => PaymentPage(
        saleId: s.id,
        party: s.customerName,
        reference: s.displayNumber,
        dueDate: s.dueDate,
      ),
    );
    if (mounted) ref.read(saleListProvider.notifier).load();
  }

  Future<void> _create() async {
    await openScreen(
      context,
      '/sales/new',
      (_) => const CreateSalePage(),
      fullscreen: true,
    );
    if (mounted) ref.read(saleListProvider.notifier).load();
  }

  Future<void> _edit(SaleEntity s, AppLocalizations l10n) async {
    final changed = await openScreen<bool>(
      context,
      '/sales/${s.id}/edit',
      (_) => CreateSalePage(existingSaleId: s.id),
    );
    if (changed == true && mounted) {
      _showSnack(l10n.saleUpdated);
      ref.read(saleListProvider.notifier).load();
    }
  }

  /// Asks for the reason, then cancels the sale (admin and finance only).
  /// Returns whether the sale was cancelled.
  Future<bool> _cancel(SaleEntity s, AppLocalizations l10n) async {
    final reason = await showCancelDialog(
      context,
      title: l10n.cancelSaleTitle(s.displayNumber ?? s.customerName),
      message: l10n.cancelSaleMessage,
      confirmLabel: l10n.cancelSale,
      keepLabel: l10n.keepSale,
    );
    if (reason == null || !mounted) return false;

    final (error, creditNote) =
        await ref.read(saleListProvider.notifier).cancel(s.id, reason);
    if (!mounted) return false;
    if (error == null) {
      _showSnack(l10n.saleCancelled(creditNote ?? ''));
      return true;
    }
    _showSnack(errorText(error, l10n), isError: true);
    return false;
  }

  /// One status per sale: overdue beats partially paid beats unpaid.
  AppStatus _status(SaleEntity s) => s.isCancelled
      ? AppStatus.cancelled
      : s.isFullyPaid
      ? AppStatus.paid
      : s.isOverdue
      ? AppStatus.overdue
      : s.paid > 0.009
      ? AppStatus.partiallyPaid
      : AppStatus.unpaid;

  int _statusRank(SaleEntity s) => s.isCancelled
      ? -1
      : s.isFullyPaid
      ? 0
      : s.isOverdue
      ? 3
      : s.paid > 0.009
      ? 1
      : 2;

  // Order: (web: Invoice), name, information, amounts, Status, ⋮.
  List<AppTableColumn<SaleEntity>> _columns(
    AppLocalizations l10n, {
    bool web = false,
  }) => [
    if (web)
      AppTableColumn(
        label: l10n.colInvoice,
        maxWidth: 150,
        // Narrower, the number goes under the name instead.
        showFrom: 640,
        measure: (s) => s.displayNumber ?? '—',
        sortValue: (s) => s.displayNumber ?? '',
        cell: (s) => AppCellText(
          s.displayNumber ?? '—',
          color: AppColors.textSecondary,
          numeric: true,
        ),
      ),
    AppTableColumn(
      label: l10n.customer,
      nameWidth: web ? 340 : null,
      sortValue: (s) => s.customerName.toLowerCase(),
      // The date sits under the name only when the Date column is hidden.
      cell: (s) => Builder(
        builder: (context) {
          final width = AppTableWidth.of(context);
          // What has no column of its own goes under the name.
          final under = [
            if (web && width < 640) s.displayNumber ?? '—',
            if (width < (web ? 860 : 680))
              formatDateShort(
                s.createdAt,
                Localizations.localeOf(context).toString(),
              ),
          ].join(' · ');
          final name = AppCellText(
            s.customerName,
            strong: true,
            maxLines: 2,
            sub: under.isEmpty ? null : under,
            wrap: web,
          );
          if (!web) return name;
          return Row(
            children: [
              AppAvatar(s.customerName, size: 38, square: true),
              const SizedBox(width: 10),
              Expanded(child: name),
            ],
          );
        },
      ),
    ),
    AppTableColumn(
      label: l10n.date,
      showFrom: web ? 860 : 680,
      measure: (s) => formatDate(s.createdAt),
      sortValue: (s) => s.createdAt,
      cell: (s) =>
          AppCellText(formatDate(s.createdAt), color: AppColors.textSecondary),
    ),
    AppTableColumn(
      label: l10n.colBalance,
      numeric: true,
      showFrom: web ? 680 : 600,
      measure: (s) => s.isFullyPaid ? '—' : formatDT(s.balance),
      sortValue: (s) => s.balance,
      cell: (s) => AppCellText(
        s.isFullyPaid ? '—' : formatDT(s.balance),
        numeric: true,
        color: AppColors.textSecondary,
      ),
    ),
    AppTableColumn(
      label: l10n.colTotalInclVat,
      shortLabel: l10n.total,
      numeric: true,
      measure: (s) => formatDT(s.total),
      sortValue: (s) => s.total,
      cell: (s) => AppCellText(formatDT(s.total), numeric: true),
    ),
    AppTableColumn(
      label: l10n.status,
      chip: true,
      measure: (s) => _status(s).label(l10n),
      sortValue: _statusRank,
      cell: (s) => AppStatusPill(_status(s)),
    ),
  ];

  Widget _rowMenu(SaleEntity s, AppLocalizations l10n) => AppRowMenu(
    actions: [
      if (!s.isCancelled && ref.can('manage_payments'))
        AppMenuAction(
          label: l10n.payment,
          icon: Icons.payments_outlined,
          onTap: () => _openPayment(s, l10n),
        ),
      if (!s.isCancelled && ref.can('manage_sales'))
        AppMenuAction(
          label: l10n.edit,
          icon: Icons.edit_outlined,
          onTap: () => _edit(s, l10n),
        ),
      if (!s.isCancelled && ref.can('cancel_sales'))
        AppMenuAction(
          label: l10n.cancelSale,
          icon: Icons.block_outlined,
          destructive: true,
          onTap: () => _cancel(s, l10n),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(saleListProvider);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(saleListProvider, (previous, next) {
      if (next.error != null) {
        _showSnack(errorText(next.error, l10n), isError: true);
      }
    });

    // Just the count: the amounts are in the summary strip below.
    final subtitle = state.sales.isEmpty
        ? null
        : '${state.sales.length} ${l10n.sales.toLowerCase()}';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: !isDesktopLayout(context)
          ? const AppMainTopBar()
          : searchVisible
          ? AppSearchHeader(
              controller: searchController,
              hint: l10n.searchSales,
              onChanged: (v) => ref.read(saleListProvider.notifier).search(v),
              onClose: () {
                setState(() => searchVisible = false);
                searchController.clear();
                ref.read(saleListProvider.notifier).clearSearch();
              },
            )
          : AppPageHeader(
              title: l10n.sales,
              subtitle: subtitle,
              icon: Icons.point_of_sale_outlined,
              color: AppColors.sales,
              actions: [
                if (isDesktopLayout(context) && ref.can('manage_sales'))
                  AppHeaderAddButton(onPressed: _create, label: l10n.newSale),
              ],
            ),
      body: state.isLoading && state.sales.isEmpty
          ? AppSkeletonList(semanticLabel: l10n.loading)
          : state.error != null && state.sales.isEmpty
          ? AppErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.serverUnreachable,
              retryLabel: l10n.retry,
              onRetry: () => ref.read(saleListProvider.notifier).load(),
            )
          : state.sales.isEmpty
          ? AppEmptyState(
              icon: state.hasSearched
                  ? Icons.search_off
                  : Icons.point_of_sale_outlined,
              title: state.hasSearched ? l10n.noResults : l10n.noSales,
              subtitle: state.hasSearched
                  ? l10n.tryDifferentSearch
                  : l10n.tapPlusToCreate,
            )
          : RefreshIndicator(
              onRefresh: () => ref.read(saleListProvider.notifier).load(),
              child: AppDataTable<SaleEntity>(
                fabCompact: _fabCompact,
                // The web has one more column, so the positions differ.
                key: ValueKey(isDesktopLayout(context)),
                columns: _columns(l10n, web: isDesktopLayout(context)),
                rows: state.sales,
                // Newest first, like an invoice book.
                initialSortColumn: isDesktopLayout(context) ? 2 : 1,
                initialAscending: false,
                phoneGroup: (s) => phoneDayGroup(
                  l10n,
                  Localizations.localeOf(context).toString(),
                  s.createdAt,
                ),
                phoneTitle: l10n.sales,
                phoneCount: l10n.salesCount(state.sales.length),
                // Filter button beside the title (Stitch "Sales"): sort by
                // date or amount, filter by payment status.
                phoneSorts: [
                  AppSortChoice(
                    '${l10n.date} (${l10n.sortNewestFirst})',
                    1,
                    ascending: false,
                  ),
                  AppSortChoice('${l10n.date} (${l10n.sortOldestFirst})', 1),
                  AppSortChoice(
                    '${l10n.amount} (${l10n.sortHighestFirst})',
                    3,
                    ascending: false,
                  ),
                  AppSortChoice('${l10n.amount} (${l10n.sortLowestFirst})', 3),
                ],
                phoneLeading: (s) =>
                    AppAvatar(s.customerName, size: 48, square: true),
                onRowTap: (s) => _open(s, l10n),
                rowMenu: ref.can('manage_sales') ||
                        ref.can('manage_payments') ||
                        ref.can('cancel_sales')
                    ? (s) => _rowMenu(s, l10n)
                    : null,
                searchText: (s) => '${s.customerName} ${s.displayNumber ?? ''}',
                searchHint: l10n.searchSales,
                tabs: AppTableFilter(
                  label: l10n.status,
                  options: [
                    AppFilterOption(l10n.filterAll),
                    // Exclusive: each sale has exactly one status (the
                    // pill's), so the counts add up to All.
                    AppFilterOption(
                      l10n.unpaid,
                      (s) => _status(s) == AppStatus.unpaid,
                    ),
                    AppFilterOption(
                      l10n.partiallyPaid,
                      (s) => _status(s) == AppStatus.partiallyPaid,
                    ),
                    AppFilterOption(
                      l10n.overdue,
                      (s) => _status(s) == AppStatus.overdue,
                    ),
                    AppFilterOption(
                      l10n.paid,
                      (s) => _status(s) == AppStatus.paid,
                    ),
                    AppFilterOption(
                      l10n.cancelled,
                      (s) => s.isCancelled,
                    ),
                  ],
                ),
                summary: [
                  AppTableStat(
                    label: l10n.statInvoiced,
                    value: formatDT(
                      state.sales.fold<double>(
                        0,
                        (t, s) => t + (s.isCancelled ? 0 : s.total),
                      ),
                    ),
                    icon: Icons.receipt_long_outlined,
                    tab: 0,
                  ),
                  AppTableStat(
                    label: l10n.paid,
                    value: formatDT(
                      state.sales.fold<double>(0, (t, s) => t + s.paid),
                    ),
                    color: AppColors.successText,
                    icon: Icons.check_circle_outline,
                    tab: 4,
                  ),
                  AppTableStat(
                    label: l10n.toCollect,
                    value: formatDT(
                      state.sales.fold<double>(
                        0,
                        (t, s) => t + (s.balance > 0 ? s.balance : 0),
                      ),
                    ),
                    icon: Icons.hourglass_empty,
                  ),
                  AppTableStat(
                    label: l10n.overdue,
                    value: formatDT(
                      state.sales
                          .where((s) => s.isOverdue)
                          .fold<double>(0, (t, s) => t + s.balance),
                    ),
                    color: AppColors.dangerText,
                    icon: Icons.warning_amber_rounded,
                    tab: 3,
                  ),
                ],
                isSelected: (s) => s.id == selectedId,
                onSelectionHidden: () => setState(() => selectedId = null),
                detailPanel:
                    selectedId == null ||
                        !state.sales.any((s) => s.id == selectedId)
                    ? null
                    : _panel(
                        state.sales.firstWhere((s) => s.id == selectedId),
                        l10n,
                      ),
                filters: [
                  AppTableFilter(
                    label: l10n.date,
                    options: [
                      AppFilterOption(l10n.periodAll),
                      AppFilterOption(l10n.periodThisMonth, (s) {
                        final now = DateTime.now();
                        return s.createdAt.year == now.year &&
                            s.createdAt.month == now.month;
                      }),
                      AppFilterOption(
                        l10n.periodLast30Days,
                        (s) => s.createdAt.isAfter(
                          DateTime.now().subtract(const Duration(days: 30)),
                        ),
                      ),
                    ],
                  ),
                ],
                // On the web the button is in the top bar.
                onAdd: isDesktopLayout(context) || !ref.can('manage_sales')
                    ? null
                    : _create,
                addLabel: l10n.newSale,
              ),
            ),
      floatingActionButton: ref.can('manage_sales')
          ? AppAddFab(
              compact: _fabCompact,
              onPressed: _create,
              label: l10n.newSale,
            )
          : null,
    );
  }
}
