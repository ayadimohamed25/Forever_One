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
import '../../../../shared/widgets/app_documents.dart';
import '../../../../shared/widgets/app_notes_dialog.dart';
import '../../../../core/di/locale_provider.dart';
import '../../../../core/utils/file_saver.dart';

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
        documents: _documents(row, l10n),
        // A cancelled sale's credit note is in the Documents card.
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
        // A confirmed invoice has no Edit: admin and finance Correct it.
        secondary: row.isEditable && ref.can('manage_sales')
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
      builder: (d) => Consumer(
        builder: (context, ref, _) {
          // The notes change in place: show the list's latest copy.
          final live = ref
              .watch(saleListProvider)
              .sales
              .where((s) => s.id == row.id)
              .firstOrNull;
          return _invoicePanel(live ?? row, d, l10n, phone: phone);
        },
      ),
    );
  }

  Widget _invoicePanel(
    SaleEntity row,
    SaleDetail d,
    AppLocalizations l10n, {
    required bool phone,
  }) {
    return AppInvoicePanel(
      party: row.customerName,
      reference: row.displayNumber,
      status: AppStatusPill(_status(row)),
      cancelled: row.isCancelled,
      notice: row.isCancelled
          ? [
              if ((row.creditNoteNumber ?? '').isNotEmpty)
                l10n.labelValue(l10n.creditNote, '${row.creditNoteNumber}'),
              if ((row.cancelReason ?? '').isNotEmpty)
                l10n.labelValue(l10n.cancelReason, '${row.cancelReason}'),
            ].join('\n')
          : null,
      dates: [
        l10n.issuedOn(formatDate(row.createdAt)),
        if (row.dueDate != null) l10n.dueOn(formatDate(row.dueDate!)),
        // The optional reference typed in by the user, if any.
        if ((row.number ?? '').isNotEmpty && (row.reference ?? '').isNotEmpty)
          l10n.labelValue(l10n.reference, '${row.reference}'),
      ].join(' · '),
      subtotal: row.subtotalHt,
      vat: row.totalVat,
      stampDuty: row.stampDuty,
      total: row.total,
      paid: row.paid,
      phone: phone,
      documents: _documents(row, l10n),
      onOpen: phone ? null : () => _openInvoice(row, l10n),
      notes: row.notes,
      onEditNotes: !row.isCancelled && ref.can('manage_sales')
          ? () => _editNotes(row, l10n)
          : null,
      lines: [
        for (final l in d.lines)
          AppInvoiceLine(l.productName, l.quantity, l.quantity * l.unitPrice),
      ],
      // Phones keep them in the page's bottom area instead.
      actions: phone && !isDesktopLayout(context)
          ? const []
          // A cancelled sale's credit note is in the Documents section.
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
              if (row.isEditable && ref.can('manage_sales'))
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

  /// Correct: admin and finance, on a confirmed invoice with no payment
  /// (one with payments can't be cancelled).
  bool _canCorrect(SaleEntity s) =>
      s.isConfirmed && s.paid <= 0.009 && ref.can('cancel_sales');

  /// Cancels the invoice (reason required, credit note, stock back), then
  /// opens New sale with the same customer, warehouse and lines, to fix and
  /// confirm under the next FAC number.
  Future<void> _correct(SaleEntity s, AppLocalizations l10n) async {
    final number = s.displayNumber ?? s.customerName;
    final reason = await showCancelDialog(
      context,
      title: l10n.correctSaleTitle(number),
      message: l10n.correctSaleMessage,
      confirmLabel: l10n.correctAction,
      keepLabel: l10n.keepSale,
    );
    if (reason == null || !mounted) return;

    // The lines first: if they can't be read, nothing is cancelled.
    final detail = await ref.read(saleRepositoryProvider).getSaleDetail(s.id);
    if (!mounted) return;
    final d = detail.fold((f) {
      _showSnack(errorText(f.message, l10n), isError: true);
      return null;
    }, (d) => d);
    if (d == null) return;

    final (error, creditNote) = await ref
        .read(saleListProvider.notifier)
        .cancel(s.id, reason);
    if (!mounted) return;
    if (error != null) {
      _showSnack(errorText(error, l10n), isError: true);
      return;
    }
    _showSnack(l10n.saleCancelled(creditNote ?? ''));

    final oldNotes = (d.sale.notes ?? '').trim();
    await openScreen(
      context,
      '/sales/new',
      (_) => CreateSalePage(
        prefill: SalePrefill(
          customerId: d.sale.customerId ?? s.customerId,
          warehouseId: d.sale.warehouseId ?? s.warehouseId,
          lines: d.lines,
          correcting: number,
          creditNote: creditNote ?? '',
          stampDuty: d.sale.stampDuty > 0.0005,
          notes: [
            l10n.correctsNote(number),
            if (oldNotes.isNotEmpty) oldNotes,
          ].join('\n'),
        ),
      ),
      fullscreen: true,
    );
    if (mounted) ref.read(saleListProvider.notifier).load();
  }

  /// The notes are the one thing a confirmed invoice still lets you change.
  Future<void> _editNotes(SaleEntity s, AppLocalizations l10n) async {
    final text = await showNotesDialog(context, initial: s.notes);
    if (text == null || !mounted) return;
    final result = await ref
        .read(saleRepositoryProvider)
        .updateSaleNotes(s.id, text.isEmpty ? null : text);
    if (!mounted) return;
    result.fold((f) => _showSnack(errorText(f.message, l10n), isError: true), (
      _,
    ) {
      _showSnack(l10n.notesSaved);
      ref.read(saleListProvider.notifier).load();
    });
  }

  /// The credit note (AV-…) of a cancelled sale, opened as a PDF.
  Future<void> _downloadCreditNote(SaleEntity s, AppLocalizations l10n) =>
      _document(s, l10n, creditNote: true, action: _DocAction.open);

  /// The PDFs of an issued invoice: the invoice, then its credit note once
  /// cancelled. A draft has no number yet, so no document.
  List<AppDocument> _documents(SaleEntity s, AppLocalizations l10n) => [
    if ((s.number ?? '').isNotEmpty && !s.isEditable)
      for (final credit in [false, if ((s.creditNoteNumber ?? '').isNotEmpty) true])
        AppDocument(
          label: credit ? l10n.creditNote : l10n.invoiceDocument,
          number: credit ? s.creditNoteNumber! : s.number!,
          onOpen: () =>
              _document(s, l10n, creditNote: credit, action: _DocAction.open),
          onDownload: () => _document(
            s,
            l10n,
            creditNote: credit,
            action: _DocAction.download,
          ),
          onShare: () =>
              _document(s, l10n, creditNote: credit, action: _DocAction.share),
        ),
  ];

  /// Fetches the invoice or credit note PDF in the app's language, then
  /// opens, downloads or shares it.
  Future<void> _document(
    SaleEntity s,
    AppLocalizations l10n, {
    required bool creditNote,
    required _DocAction action,
  }) async {
    final number = creditNote ? s.creditNoteNumber : s.number;
    final filename = '${number ?? (creditNote ? 'credit-note' : 'invoice')}.pdf';
    AppSnack.show(
      context,
      creditNote ? l10n.creditNotePreparing : l10n.invoicePreparing,
    );
    try {
      final remote = ref.read(saleRepositoryProvider).remote;
      final lang = ref.read(localeProvider).languageCode;
      final bytes = creditNote
          ? await remote.downloadCreditNote(s.id, lang: lang)
          : await remote.downloadInvoice(s.id, lang: lang);
      if (bytes.isEmpty) throw StateError('empty $filename');
      const pdf = 'application/pdf';
      switch (action) {
        case _DocAction.open:
          await openFile(bytes, filename, pdf);
          if (mounted) {
            AppSnack.success(
              context,
              creditNote ? l10n.creditNoteReady : l10n.invoiceReady,
            );
          }
        case _DocAction.download:
          final saved = await downloadFile(bytes, filename, pdf);
          if (saved && mounted) {
            AppSnack.success(context, l10n.documentSaved(filename));
          }
        case _DocAction.share:
          final title = creditNote
              ? l10n.shareCreditNoteText(number ?? '', s.number ?? '')
              : l10n.shareInvoiceText(number ?? '');
          await shareFile(bytes, filename, pdf, subject: title, text: title);
      }
    } catch (e) {
      debugPrint('[$filename] failed: $e');
      if (mounted) {
        AppSnack.error(
          context,
          creditNote ? l10n.creditNoteFailed : l10n.invoiceFailed,
        );
      }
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

    final (error, creditNote) = await ref
        .read(saleListProvider.notifier)
        .cancel(s.id, reason);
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
      if (s.isEditable && ref.can('manage_sales'))
        AppMenuAction(
          label: l10n.edit,
          icon: Icons.edit_outlined,
          onTap: () => _edit(s, l10n),
        ),
      if (_canCorrect(s))
        AppMenuAction(
          label: l10n.correctAction,
          icon: Icons.edit_document,
          onTap: () => _correct(s, l10n),
        ),
      if (!s.isCancelled && ref.can('manage_sales'))
        AppMenuAction(
          label: l10n.editNotes,
          icon: Icons.edit_note_outlined,
          onTap: () => _editNotes(s, l10n),
        ),
      if ((s.number ?? '').isNotEmpty && !s.isEditable)
        AppMenuAction(
          label: l10n.invoicePdf,
          icon: Icons.description_outlined,
          onTap: () =>
              _document(s, l10n, creditNote: false, action: _DocAction.open),
        ),
      if (s.isCancelled)
        AppMenuAction(
          label: l10n.creditNotePdf,
          icon: Icons.picture_as_pdf_outlined,
          onTap: () => _downloadCreditNote(s, l10n),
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
                // Every role that sees sales can download a credit note.
                rowMenu: (s) => _rowMenu(s, l10n),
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
                    AppFilterOption(l10n.cancelled, (s) => s.isCancelled),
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

/// What the user does with an invoice or credit note PDF.
enum _DocAction { open, download, share }
