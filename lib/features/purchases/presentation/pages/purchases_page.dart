import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../widgets/purchase_status.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../finance/presentation/pages/payment_page.dart';
import '../../domain/entities/purchase_entity.dart';
import '../providers/purchase_provider.dart';
import 'create_purchase_page.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../shared/widgets/app_data_table.dart';
import '../../../../shared/widgets/app_invoice_panel.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_side_panel.dart';
import '../../domain/repositories/purchase_repository.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/router/screen_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../shared/widgets/app_cancel_dialog.dart';
import '../../../../shared/widgets/app_notes_dialog.dart';

class PurchasesPage extends ConsumerStatefulWidget {
  const PurchasesPage({super.key, this.initialSelectedId});

  /// The row whose panel is open from the start.
  final String? initialSelectedId;

  @override
  ConsumerState<PurchasesPage> createState() => _PurchasesPageState();
}

class _PurchasesPageState extends ConsumerState<PurchasesPage> {
  final _fabCompact = ValueNotifier<bool>(false);
  final searchController = TextEditingController();
  bool searchVisible = false;

  /// The purchase open in the side panel (wide screens only).
  late String? selectedId = widget.initialSelectedId;

  /// Wide: open the purchase panel. Phone: the purchase on its own screen,
  /// with its main action (receive, else pay) and Edit at the bottom.
  void _open(PurchaseEntity p, AppLocalizations l10n) {
    if (AppBreakpoints.isDesktopWindow(context)) {
      setState(() => selectedId = p.id);
    } else {
      _openInvoice(p, l10n);
    }
  }

  Future<void> _openInvoice(PurchaseEntity row, AppLocalizations l10n) async {
    final nav = screenNavigator(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final canPay =
        !row.isFullyPaid &&
        row.status != 'cancelled' &&
        ref.can('manage_payments');
    final cancelled = row.status == 'cancelled';
    final canManage = ref.can('manage_purchases') && !cancelled;
    await openScreen(
      context,
      '/purchases/${row.id}',
      (_) => AppInvoicePage(
        title: row.displayNumber ?? l10n.purchase,
        body: _invoice(row, l10n, phone: true),
        primary: (row.isPending && canManage) || canPay
            ? FilledButton(
                style: FilledButton.styleFrom(shape: shape),
                onPressed: () {
                  nav.pop();
                  row.isPending && canManage
                      ? _receive(row, l10n)
                      : _openPayment(row, l10n);
                },
                child: Text(
                  row.isPending && canManage
                      ? l10n.markAsReceived
                      : l10n.recordThePayment,
                ),
              )
            : null,
        // A received purchase has no Edit: admin and finance Correct it.
        secondary: canManage && row.isEditable
            ? OutlinedButton.icon(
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
              )
            : _canCorrect(row)
            ? OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  shape: shape,
                ),
                onPressed: () {
                  nav.pop();
                  _correct(row, l10n);
                },
                icon: const Icon(Icons.edit_document, size: 18),
                label: Text(l10n.correctAction),
              )
            : null,
        tertiary: cancelled || !ref.can('cancel_purchases')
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
                label: Text(l10n.cancelPurchase),
              ),
      ),
    );
    if (mounted) ref.read(purchaseListProvider.notifier).load();
  }

  Widget _panel(PurchaseEntity row, AppLocalizations l10n) => AppSidePanel(
    closeLabel: l10n.close,
    onClose: () => setState(() => selectedId = null),
    child: _invoice(row, l10n),
  );

  Widget _invoice(
    PurchaseEntity row,
    AppLocalizations l10n, {
    bool phone = false,
  }) {
    return AppDetailLoader<PurchaseDetail>(
      key: ValueKey('${row.id}-${row.paid}-${row.total}-${row.status}'),
      id: row.id,
      load: (id) => ref.read(purchaseRepositoryProvider).getPurchaseDetail(id),
      errorMessage: (code) => errorText(code, l10n),
      retryLabel: l10n.retry,
      builder: (d) => Consumer(
        builder: (context, ref, _) {
          // The notes change in place: show the list's latest copy.
          final live = ref
              .watch(purchaseListProvider)
              .purchases
              .where((p) => p.id == row.id)
              .firstOrNull;
          return _invoicePanel(live ?? row, d, l10n, phone: phone);
        },
      ),
    );
  }

  Widget _invoicePanel(
    PurchaseEntity row,
    PurchaseDetail d,
    AppLocalizations l10n, {
    required bool phone,
  }) {
    return AppInvoicePanel(
      party: row.supplierName,
      reference: row.displayNumber,
      status: PurchaseStatusPill(_status(row)),
      dates: [
        l10n.issuedOn(formatDate(row.createdAt)),
        if (row.isPending && row.expectedDate != null)
          l10n.expectedOn(formatDate(row.expectedDate!)),
        // The optional reference typed in by the user, if any.
        if ((row.number ?? '').isNotEmpty && (row.reference ?? '').isNotEmpty)
          l10n.labelValue(l10n.reference, '${row.reference}'),
      ].join(' · '),
      subtotal: row.subtotalHt,
      vat: row.totalVat,
      total: row.total,
      paid: row.paid,
      phone: phone,
      lines: [
        for (final l in d.lines)
          AppInvoiceLine(l.productName, l.quantity, l.quantity * l.unitCost),
      ],
      onOpen: phone ? null : () => _openInvoice(row, l10n),
      notes: row.notes,
      onEditNotes: !row.isCancelled && ref.can('manage_purchases')
          ? () => _editNotes(row, l10n)
          : null,
      // Phones keep them in the page's bottom area instead.
      actions: phone && !isDesktopLayout(context)
          ? const []
          : row.status == 'cancelled'
          ? const []
          : [
              if (row.isPending && ref.can('manage_purchases'))
                FilledButton.icon(
                  onPressed: () {
                    if (phone) screenNavigator(context).pop();
                    _receive(row, l10n);
                  },
                  icon: const Icon(Icons.inventory_outlined, size: 18),
                  label: Text(l10n.markAsReceived),
                ),
              if (!row.isFullyPaid &&
                  row.status != 'cancelled' &&
                  ref.can('manage_payments'))
                (row.isPending ? OutlinedButton.icon : FilledButton.icon)(
                  onPressed: () {
                    if (phone) screenNavigator(context).pop();
                    _openPayment(row, l10n);
                  },
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: Text(l10n.recordThePayment),
                ),
              if (row.isEditable && ref.can('manage_purchases'))
                OutlinedButton.icon(
                  onPressed: () {
                    if (phone) screenNavigator(context).pop();
                    _edit(row, l10n);
                  },
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.edit),
                ),
              if (_canCorrect(row))
                OutlinedButton.icon(
                  onPressed: () {
                    if (phone) screenNavigator(context).pop();
                    _correct(row, l10n);
                  },
                  icon: const Icon(Icons.edit_document, size: 18),
                  label: Text(l10n.correctAction),
                ),
              if (ref.can('cancel_purchases'))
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
                  label: Text(l10n.cancelPurchase),
                ),
            ],
    );
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(purchaseListProvider.notifier).load());
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    AppSnack.show(context, message, error: isError);
  }

  Future<void> _openPayment(PurchaseEntity p, AppLocalizations l10n) async {
    await openScreen(
      context,
      '/purchases/${p.id}/payment',
      (_) => PaymentPage(
        purchaseId: p.id,
        party: p.supplierName,
        reference: p.displayNumber,
      ),
    );
    if (mounted) ref.read(purchaseListProvider.notifier).load();
  }

  Future<void> _create() async {
    await openScreen(
      context,
      '/purchases/new',
      (_) => const CreatePurchasePage(),
      fullscreen: true,
    );
    if (mounted) ref.read(purchaseListProvider.notifier).load();
  }

  Future<void> _edit(PurchaseEntity p, AppLocalizations l10n) async {
    final changed = await openScreen<bool>(
      context,
      '/purchases/${p.id}/edit',
      (_) => CreatePurchasePage(existingPurchaseId: p.id),
    );
    if (changed == true && mounted) {
      _showSnack(l10n.purchaseUpdated);
      ref.read(purchaseListProvider.notifier).load();
    }
  }

  Future<void> _receive(PurchaseEntity p, AppLocalizations l10n) async {
    final error = await ref.read(purchaseListProvider.notifier).receive(p.id);
    if (!mounted) return;

    if (error == null) {
      _showSnack(l10n.purchaseReceived);
    } else if (error == 'PURCHASE_ALREADY_RECEIVED') {
      _showSnack(l10n.alreadyReceived, isError: true);
    } else {
      _showSnack(errorText(error, l10n), isError: true);
    }
  }

  /// Correct: admin and finance, on a received purchase with no payment.
  bool _canCorrect(PurchaseEntity p) =>
      p.isReceived && p.paid <= 0.009 && ref.can('cancel_purchases');

  /// Cancels the purchase (reason required, its stock leaves again), then
  /// opens New purchase with the same supplier, warehouse and lines.
  Future<void> _correct(PurchaseEntity p, AppLocalizations l10n) async {
    final number = p.displayNumber ?? p.supplierName;
    final reason = await showCancelDialog(
      context,
      title: l10n.correctPurchaseTitle(number),
      message: l10n.correctPurchaseMessage,
      confirmLabel: l10n.correctAction,
      keepLabel: l10n.keepPurchase,
    );
    if (reason == null || !mounted) return;

    final detail = await ref
        .read(purchaseRepositoryProvider)
        .getPurchaseDetail(p.id);
    if (!mounted) return;
    final d = detail.fold((f) {
      _showSnack(errorText(f.message, l10n), isError: true);
      return null;
    }, (d) => d);
    if (d == null) return;

    final error = await ref
        .read(purchaseListProvider.notifier)
        .cancel(p.id, reason);
    if (!mounted) return;
    if (error != null) {
      _showSnack(errorText(error, l10n), isError: true);
      return;
    }
    _showSnack(l10n.purchaseCancelled);

    final oldNotes = (d.purchase.notes ?? '').trim();
    await openScreen(
      context,
      '/purchases/new',
      (_) => CreatePurchasePage(
        prefill: PurchasePrefill(
          supplierId: d.purchase.supplierId ?? p.supplierId,
          warehouseId: d.purchase.warehouseId ?? p.warehouseId,
          lines: d.lines,
          correcting: number,
          notes: [
            l10n.correctsNote(number),
            if (oldNotes.isNotEmpty) oldNotes,
          ].join('\n'),
        ),
      ),
      fullscreen: true,
    );
    if (mounted) ref.read(purchaseListProvider.notifier).load();
  }

  /// The notes are the one thing a received purchase still lets you change.
  Future<void> _editNotes(PurchaseEntity p, AppLocalizations l10n) async {
    final text = await showNotesDialog(context, initial: p.notes);
    if (text == null || !mounted) return;
    final result = await ref
        .read(purchaseRepositoryProvider)
        .updatePurchaseNotes(p.id, text.isEmpty ? null : text);
    if (!mounted) return;
    result.fold((f) => _showSnack(errorText(f.message, l10n), isError: true), (
      _,
    ) {
      _showSnack(l10n.notesSaved);
      ref.read(purchaseListProvider.notifier).load();
    });
  }

  /// Asks for the reason, then cancels the purchase (admin and finance only).
  Future<bool> _cancel(PurchaseEntity p, AppLocalizations l10n) async {
    final reason = await showCancelDialog(
      context,
      title: l10n.cancelPurchaseTitle(p.displayNumber ?? p.supplierName),
      message: l10n.cancelPurchaseMessage,
      confirmLabel: l10n.cancelPurchase,
      keepLabel: l10n.keepPurchase,
    );
    if (reason == null || !mounted) return false;

    final error = await ref
        .read(purchaseListProvider.notifier)
        .cancel(p.id, reason);
    if (!mounted) return false;
    if (error == null) {
      _showSnack(l10n.purchaseCancelled);
      return true;
    }
    _showSnack(errorText(error, l10n), isError: true);
    return false;
  }

  /// Every order not received yet (not cancelled), late ones included:
  /// "2", or "2 · 1 late" in red when some are past their expected date.
  /// Tapping it shows them: the Late delivery chip when all are late,
  /// else Pending delivery.
  AppTableStat _awaitingStat(
    List<PurchaseEntity> purchases,
    AppLocalizations l10n,
  ) {
    final awaiting = purchases.where((p) => p.isPending).toList();
    final late = awaiting
        .where((p) => _status(p) == AppStatus.lateDelivery)
        .length;
    return AppTableStat(
      label: l10n.awaitingDelivery,
      value: late == 0
          ? '${awaiting.length}'
          : l10n.awaitingDeliveryLate(awaiting.length, late),
      tone: late == 0 ? AppStatusTone.info : AppStatusTone.danger,
      color: late == 0 ? null : AppColors.dangerText,
      tab: late > 0 && late == awaiting.length ? 4 : 1,
    );
  }

  AppStatus? _status(PurchaseEntity p) => purchaseStatusOf(
    status: p.status,
    total: p.total,
    paid: p.paid,
    expectedDate: p.expectedDate,
  );

  // Order: (web: Order), name, information, amounts, Status, ⋮.
  List<AppTableColumn<PurchaseEntity>> _columns(
    AppLocalizations l10n, {
    bool web = false,
  }) => [
    if (web)
      AppTableColumn(
        label: l10n.colOrder,
        maxWidth: 150,
        // Narrower, the number goes under the name instead.
        showFrom: 640,
        measure: (p) => p.displayNumber ?? '—',
        sortValue: (p) => p.displayNumber ?? '',
        cell: (p) => AppCellText(
          p.displayNumber ?? '—',
          color: AppColors.textSecondary,
          numeric: true,
        ),
      ),
    AppTableColumn(
      label: l10n.supplier,
      nameWidth: web ? 340 : null,
      sortValue: (p) => p.supplierName.toLowerCase(),
      // The date sits under the name only when the Date column is hidden.
      cell: (p) => Builder(
        builder: (context) {
          final width = AppTableWidth.of(context);
          // What has no column of its own goes under the name.
          final under = [
            if (web && width < 640) p.displayNumber ?? '—',
            if (width < (web ? 860 : 760))
              formatDateShort(
                p.createdAt,
                Localizations.localeOf(context).toString(),
              ),
          ].join(' · ');
          final name = AppCellText(
            p.supplierName,
            strong: true,
            maxLines: 2,
            sub: under.isEmpty ? null : under,
            wrap: web,
          );
          if (!web) return name;
          return Row(
            children: [
              AppAvatar(p.supplierName, size: 38, square: true),
              const SizedBox(width: 10),
              Expanded(child: name),
            ],
          );
        },
      ),
    ),
    AppTableColumn(
      label: l10n.date,
      showFrom: web ? 860 : 760,
      measure: (p) => formatDate(p.createdAt),
      sortValue: (p) => p.createdAt,
      cell: (p) =>
          AppCellText(formatDate(p.createdAt), color: AppColors.textSecondary),
    ),
    AppTableColumn(
      label: l10n.colBalance,
      numeric: true,
      showFrom: web ? 680 : 600,
      measure: (p) => p.isFullyPaid ? '—' : formatDT(p.balance),
      sortValue: (p) => p.balance,
      cell: (p) => AppCellText(
        p.isFullyPaid ? '—' : formatDT(p.balance),
        numeric: true,
        color: AppColors.textSecondary,
      ),
    ),
    AppTableColumn(
      label: l10n.total,
      numeric: true,
      measure: (p) => formatDT(p.total),
      sortValue: (p) => p.total,
      cell: (p) => AppCellText(formatDT(p.total), numeric: true),
    ),
    AppTableColumn(
      label: l10n.status,
      chip: true,
      measure: (p) => purchaseStatusLabel(_status(p), l10n),
      sortValue: (p) => purchaseStatusRank(_status(p)),
      cell: (p) => PurchaseStatusPill(_status(p)),
    ),
  ];

  Widget _rowMenu(PurchaseEntity p, AppLocalizations l10n) => AppRowMenu(
    actions: [
      if (p.status != 'cancelled' && p.isPending && ref.can('manage_purchases'))
        AppMenuAction(
          label: l10n.markAsReceived,
          icon: Icons.inventory_outlined,
          onTap: () => _receive(p, l10n),
        ),
      if (p.status != 'cancelled' && ref.can('manage_payments'))
        AppMenuAction(
          label: l10n.payment,
          icon: Icons.payments_outlined,
          onTap: () => _openPayment(p, l10n),
        ),
      if (p.isEditable && ref.can('manage_purchases'))
        AppMenuAction(
          label: l10n.edit,
          icon: Icons.edit_outlined,
          onTap: () => _edit(p, l10n),
        ),
      if (_canCorrect(p))
        AppMenuAction(
          label: l10n.correctAction,
          icon: Icons.edit_document,
          onTap: () => _correct(p, l10n),
        ),
      if (!p.isCancelled && ref.can('manage_purchases'))
        AppMenuAction(
          label: l10n.editNotes,
          icon: Icons.edit_note_outlined,
          onTap: () => _editNotes(p, l10n),
        ),
      if (p.status != 'cancelled' && ref.can('cancel_purchases'))
        AppMenuAction(
          label: l10n.cancelPurchase,
          icon: Icons.block_outlined,
          destructive: true,
          onTap: () => _cancel(p, l10n),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(purchaseListProvider);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(purchaseListProvider, (previous, next) {
      if (next.error != null) {
        _showSnack(errorText(next.error, l10n), isError: true);
      }
    });

    final subtitle = state.purchases.isEmpty
        ? null
        : '${state.purchases.length} ${l10n.purchases.toLowerCase()}';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: !isDesktopLayout(context)
          ? AppDetailTopBar(title: l10n.purchases, subtitle: subtitle)
          : searchVisible
          ? AppSearchHeader(
              controller: searchController,
              hint: l10n.searchPurchases,
              onChanged: (v) =>
                  ref.read(purchaseListProvider.notifier).search(v),
              onClose: () {
                setState(() => searchVisible = false);
                searchController.clear();
                ref.read(purchaseListProvider.notifier).clearSearch();
              },
            )
          : AppPageHeader(
              title: l10n.purchases,
              subtitle: subtitle,
              icon: Icons.shopping_cart_outlined,
              color: AppColors.purchases,
              actions: [
                if (isDesktopLayout(context) && ref.can('manage_purchases'))
                  AppHeaderAddButton(
                    onPressed: _create,
                    label: l10n.newPurchase,
                  ),
              ],
            ),
      body: state.isLoading && state.purchases.isEmpty
          ? AppSkeletonList(semanticLabel: l10n.loading)
          : state.error != null && state.purchases.isEmpty
          ? AppErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.serverUnreachable,
              retryLabel: l10n.retry,
              onRetry: () => ref.read(purchaseListProvider.notifier).load(),
            )
          : state.purchases.isEmpty
          ? AppEmptyState(
              icon: state.hasSearched
                  ? Icons.search_off
                  : Icons.shopping_cart_outlined,
              title: state.hasSearched ? l10n.noResults : l10n.noPurchases,
              subtitle: state.hasSearched
                  ? l10n.tryDifferentSearch
                  : l10n.tapPlusToRecord,
            )
          : RefreshIndicator(
              onRefresh: () => ref.read(purchaseListProvider.notifier).load(),
              child: AppDataTable<PurchaseEntity>(
                fabCompact: _fabCompact,
                // The web has one more column, so the positions differ.
                key: ValueKey(isDesktopLayout(context)),
                columns: _columns(l10n, web: isDesktopLayout(context)),
                rows: state.purchases,
                initialSortColumn: isDesktopLayout(context) ? 2 : 1,
                initialAscending: false,
                phoneGroup: (p) => phoneDayGroup(
                  l10n,
                  Localizations.localeOf(context).toString(),
                  p.createdAt,
                ),
                phoneLeading: (p) =>
                    AppAvatar(p.supplierName, size: 38, square: true),
                onRowTap: (p) => _open(p, l10n),
                rowMenu:
                    ref.can('manage_purchases') ||
                        ref.can('manage_payments') ||
                        ref.can('cancel_purchases')
                    ? (p) => _rowMenu(p, l10n)
                    : null,
                searchText: (p) => '${p.supplierName} ${p.displayNumber ?? ''}',
                searchHint: l10n.searchPurchases,
                tabs: AppTableFilter(
                  label: l10n.status,
                  options: [
                    AppFilterOption(l10n.filterAll),
                    AppFilterOption(
                      l10n.statusPendingDelivery,
                      (p) => _status(p) == AppStatus.pendingDelivery,
                    ),
                    AppFilterOption(
                      l10n.statusToPay,
                      (p) =>
                          _status(p) == AppStatus.toPay ||
                          _status(p) == AppStatus.partiallyPaid,
                    ),
                    AppFilterOption(
                      l10n.paid,
                      (p) => _status(p) == AppStatus.paid,
                    ),
                    AppFilterOption(
                      l10n.statusLateDelivery,
                      (p) => _status(p) == AppStatus.lateDelivery,
                    ),
                    if (state.purchases.any((p) => p.status == 'cancelled'))
                      AppFilterOption(
                        l10n.cancelled,
                        (p) => p.status == 'cancelled',
                      ),
                  ],
                ),
                summary: [
                  AppTableStat(
                    label: l10n.statPurchased,
                    value: formatDT(
                      state.purchases
                          .where((p) => p.status != 'cancelled')
                          .fold<double>(0, (t, p) => t + p.total),
                    ),
                    tab: 0,
                  ),
                  AppTableStat(
                    label: l10n.amountOwed,
                    tone: AppStatusTone.warning,
                    value: formatDT(
                      state.purchases
                          .where((p) => p.status != 'cancelled')
                          .fold<double>(
                            0,
                            (t, p) => t + (p.balance > 0 ? p.balance : 0),
                          ),
                    ),
                    tab: 2,
                  ),
                  _awaitingStat(state.purchases, l10n),
                ],
                isSelected: (p) => p.id == selectedId,
                onSelectionHidden: () => setState(() => selectedId = null),
                detailPanel:
                    selectedId == null ||
                        !state.purchases.any((p) => p.id == selectedId)
                    ? null
                    : _panel(
                        state.purchases.firstWhere((p) => p.id == selectedId),
                        l10n,
                      ),
                filters: [
                  AppTableFilter(
                    label: l10n.date,
                    options: [
                      AppFilterOption(l10n.periodAll),
                      AppFilterOption(l10n.periodThisMonth, (p) {
                        final now = DateTime.now();
                        return p.createdAt.year == now.year &&
                            p.createdAt.month == now.month;
                      }),
                      AppFilterOption(
                        l10n.periodLast30Days,
                        (p) => p.createdAt.isAfter(
                          DateTime.now().subtract(const Duration(days: 30)),
                        ),
                      ),
                    ],
                  ),
                ],
                onAdd: isDesktopLayout(context) || !ref.can('manage_purchases')
                    ? null
                    : _create,
                addLabel: l10n.newPurchase,
              ),
            ),
      floatingActionButton: ref.can('manage_purchases')
          ? AppAddFab(
              compact: _fabCompact,
              onPressed: _create,
              label: l10n.newPurchase,
            )
          : null,
    );
  }
}
