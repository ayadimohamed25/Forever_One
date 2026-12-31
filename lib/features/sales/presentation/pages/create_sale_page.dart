import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_form_kit.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../shared/widgets/app_status_pill.dart';
import '../../../stock/domain/entities/product_entity.dart';
import '../../../customers/domain/entities/customer_entity.dart';
import '../../../customers/presentation/providers/customer_provider.dart';
import '../../../stock/presentation/providers/product_provider.dart';
import '../../../stock/presentation/providers/stock_movement_provider.dart';
import '../../../stock/presentation/providers/warehouse_provider.dart';
import '../../domain/entities/sale_entity.dart' show saleStampDuty;
import '../../domain/entities/sale_line_entity.dart';
import '../providers/sale_provider.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../shared/widgets/unsaved_changes.dart';
import '../../../../shared/widgets/app_notes_dialog.dart';

/// What Correct hands to New sale: the cancelled invoice's customer,
/// warehouse and lines, to fix and confirm as a new invoice.
class SalePrefill {
  final String? customerId;
  final String? warehouseId;
  final String? notes;
  final List<SaleLineEntity> lines;

  /// Whether the cancelled invoice carried the timbre fiscal.
  final bool? stampDuty;

  /// The cancelled invoice (FAC-…) and its credit note (AV-…).
  final String correcting;
  final String creditNote;

  const SalePrefill({
    required this.customerId,
    required this.warehouseId,
    required this.lines,
    required this.correcting,
    required this.creditNote,
    this.notes,
    this.stampDuty,
  });
}

class CreateSalePage extends ConsumerStatefulWidget {
  /// When set, the page edits that sale instead of creating a new one
  /// (drafts only: a confirmed invoice is locked).
  final String? existingSaleId;

  /// Set by Correct: a new sale that starts as a copy of the cancelled one.
  final SalePrefill? prefill;

  const CreateSalePage({super.key, this.existingSaleId, this.prefill});

  @override
  ConsumerState<CreateSalePage> createState() => _CreateSalePageState();
}

class _CreateSalePageState extends ConsumerState<CreateSalePage>
    with UnsavedChanges<CreateSalePage> {
  String? customerId;
  String? warehouseId;
  String? lineProductId;

  /// Bumped after each added line so the product picker resets to empty.
  int lineFormVersion = 0;

  final referenceController = TextEditingController();
  final notesController = TextEditingController();
  final qtyController = TextEditingController(text: '1');
  final List<SaleLineEntity> lines = [];

  /// The user's timbre fiscal choice; null follows the customer (on for a
  /// company, off for an individual).
  bool? stampOverride;

  bool get isEditing => widget.existingSaleId != null;

  @override
  List<Object?> get formValues => [
    customerId,
    warehouseId,
    lineProductId,
    referenceController.text,
    notesController.text,
    qtyController.text,
    stampOverride,
    for (final l in lines) (l.productId, l.quantity, l.unitPrice),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      ref.read(customerListProvider.notifier).load();
      ref.read(warehouseListProvider.notifier).load();
      ref.read(productListProvider.notifier).load();

      if (isEditing) {
        final result = await ref
            .read(saleRepositoryProvider)
            .getSaleDetail(widget.existingSaleId!);
        if (!mounted) return;
        result.fold((_) {}, (detail) {
          setState(() {
            customerId = detail.sale.customerId;
            warehouseId = detail.sale.warehouseId;
            referenceController.text = detail.sale.reference ?? '';
            notesController.text = detail.sale.notes ?? '';
            lines.addAll(detail.lines);
          });
          markClean();
        });
      }
    });
    markClean();
    // After markClean: leaving a correction unconfirmed asks first, since
    // the cancelled invoice then has no replacement.
    final p = widget.prefill;
    if (p != null) {
      customerId = p.customerId;
      warehouseId = p.warehouseId;
      notesController.text = p.notes ?? '';
      lines.addAll(p.lines);
      stampOverride = p.stampDuty;
    }
  }

  @override
  void dispose() {
    referenceController.dispose();
    notesController.dispose();
    qtyController.dispose();
    super.dispose();
  }

  double get subtotalHt => lines.fold(0, (sum, l) => sum + l.lineTotal);
  double get totalVat => lines.fold(0, (sum, l) => sum + l.vatAmount);
  CustomerEntity? get _customer => ref
      .read(customerListProvider)
      .customers
      .where((c) => c.id == customerId)
      .firstOrNull;

  /// Whether the invoice carries the timbre fiscal: the user's choice, else
  /// on for a company and off for an individual (a walk-in customer).
  bool get withStamp =>
      stampOverride ?? _customer?.customerType != CustomerType.individual;

  /// The timbre fiscal the invoice will carry (none until there is a line).
  double get stampDuty => lines.isEmpty || !withStamp ? 0 : saleStampDuty;
  double get totalTtc => subtotalHt + totalVat + stampDuty;

  int get _qty => int.tryParse(qtyController.text.trim()) ?? 0;

  bool get _canAddLine => lineProductId != null && _qty > 0;

  bool get _canSubmit =>
      customerId != null && warehouseId != null && lines.isNotEmpty;

  String? _orNull(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  void _showSnack(String message, {bool isError = false}) {
    AppSnack.show(context, message, error: isError);
  }

  void _addLine() {
    if (!_canAddLine) return;
    final product = ref
        .read(productListProvider)
        .products
        .where((p) => p.id == lineProductId)
        .firstOrNull;
    if (product == null) return;

    setState(() {
      lines.add(
        SaleLineEntity(
          productId: product.id,
          productName: product.name,
          quantity: _qty,
          unitPrice: product.price,
          vatRate: product.vatRate,
        ),
      );
      lineProductId = null;
      lineFormVersion++;
      qtyController.text = '1';
    });
  }

  Future<void> _submit(AppLocalizations l10n) async {
    if (!_canSubmit) return;

    if (isEditing) {
      final error = await ref
          .read(saleListProvider.notifier)
          .edit(
            id: widget.existingSaleId!,
            customerId: customerId!,
            warehouseId: warehouseId!,
            reference: _orNull(referenceController),
            notes: _orNull(notesController),
            lines: lines,
          );
      if (!mounted) return;
      if (error == null) {
        Navigator.of(context).pop(true);
      } else if (error == 'SALE_HAS_PAYMENTS') {
        _showSnack(l10n.saleHasPayments, isError: true);
      } else {
        _showSnack(errorText(error, l10n), isError: true);
      }
      return;
    }

    await ref
        .read(saleListProvider.notifier)
        .submit(
          customerId: customerId!,
          warehouseId: warehouseId!,
          reference: _orNull(referenceController),
          notes: _orNull(notesController),
          lines: lines,
          stampDuty: withStamp,
        );
  }

  /// Changes a line's quantity (the stepper).
  void _setQty(int i, int qty) {
    final l = lines[i];
    setState(
      () => lines[i] = SaleLineEntity(
        productId: l.productId,
        productName: l.productName,
        quantity: qty,
        unitPrice: l.unitPrice,
        vatRate: l.vatRate,
      ),
    );
  }

  /// What the chosen warehouse holds of [p] (the sale takes it from there);
  /// every warehouse together until one is chosen. Null while it loads.
  int? _stockOf(ProductEntity p) {
    if (warehouseId == null) return p.currentStock;
    final held = ref.read(warehouseStockProvider(warehouseId!)).valueOrNull;
    return held == null ? null : held[p.id] ?? 0;
  }

  /// "22 in stock" in green, or "Only 7 in stock" on amber when the product
  /// is at or under its minimum, on red when the line takes more than there
  /// is in the chosen warehouse.
  Widget? _stockNote(ProductEntity? p, int qty, AppLocalizations l10n) {
    if (p == null) return null;
    final left = _stockOf(p);
    if (left == null) return null;
    if (qty > left || p.currentStock <= p.minThreshold) {
      return AppPillBox(
        label: l10n.onlyNInStock(left < 0 ? 0 : left),
        tone: left <= 0 || qty > left
            ? AppStatusTone.danger
            : AppStatusTone.warning,
      );
    }
    return Text(
      l10n.inStockN(left),
      style: AppTheme.font(
        size: 15,
        weight: FontWeight.w500,
        tabularFigures: true,
        color: AppColors.successText,
      ),
    );
  }

  @override
  String leaveTitle(AppLocalizations l10n) => l10n.discardSaleTitle;

  @override
  String leaveBody(AppLocalizations l10n) =>
      widget.prefill != null ? l10n.discardCorrectionBody : l10n.discardBody;

  @override
  Widget build(BuildContext context) =>
      guardLeave(context, _buildForm(context));

  Widget _buildForm(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final customers = ref.watch(customerListProvider).customers;
    final warehouses = ref.watch(warehouseListProvider).warehouses;
    final products = ref
        .watch(productListProvider)
        .products
        .where((p) => p.isActive)
        .toList();
    final saleState = ref.watch(saleListProvider);
    if (warehouseId != null) ref.watch(warehouseStockProvider(warehouseId!));

    ref.listen(saleListProvider, (previous, next) {
      if (!isEditing &&
          next.lastTotal != null &&
          previous?.lastTotal != next.lastTotal) {
        final total = formatAmount(next.lastTotal!);
        _showSnack(
          next.lastNumber != null
              ? l10n.saleCreatedNumber(next.lastNumber!, total)
              : l10n.saleCreated(total),
        );
        Navigator.of(context).pop();
      }
      if (next.error != null) {
        _showSnack(errorText(next.error, l10n), isError: true);
        // Someone else may have sold it meanwhile: show today's figures.
        ref.invalidate(warehouseStockProvider);
      }
    });

    final customer = customers.where((c) => c.id == customerId).firstOrNull;
    final warehouse = warehouses.where((w) => w.id == warehouseId).firstOrNull;
    // One warehouse: it is the one (Stitch shows it set).
    final activeWarehouses = warehouses.where((w) => w.isActive).toList();
    if (warehouseId == null && activeWarehouses.length == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && warehouseId == null) {
          final untouched = !isDirty;
          setState(() => warehouseId = activeWarehouses.first.id);
          if (untouched) markClean();
        }
      });
    }
    final byId = {
      for (final p in ref.watch(productListProvider).products) p.id: p,
    };

    String customerLine(CustomerEntity c) {
      final owes = c.owesMoney
          ? l10n.customerOwes(formatDT(c.balance))
          : l10n.nothingOwed;
      return c.creditLimit > 0
          ? '$owes · ${l10n.customerLimit(formatDT(c.creditLimit))}'
          : owes;
    }

    Future<void> pickCustomer() async {
      final v = await showAppPicker<String>(
        context: context,
        title: l10n.selectCustomer,
        selected: customerId,
        items: [for (final c in customers) (c.id, c.name, customerLine(c))],
      );
      if (v != null && v != customerId) {
        // A new customer brings its own default.
        setState(() {
          customerId = v;
          stampOverride = null;
        });
      }
    }

    Future<void> pickWarehouse() async {
      final v = await showAppPicker<String>(
        context: context,
        title: l10n.selectWarehouse,
        selected: warehouseId,
        items: [for (final w in activeWarehouses) (w.id, w.name, w.location)],
      );
      if (v != null) setState(() => warehouseId = v);
    }

    final desktop = isDesktopLayout(context);
    final customerRow = customer == null
        ? AppValueRow(
            label: l10n.customer,
            value: l10n.selectCustomer,
            placeholder: true,
            action: l10n.chooseAction,
            onTap: pickCustomer,
          )
        : AppValueRow(
            label: l10n.customer,
            value: customer.name,
            sub: customerLine(customer),
            action: l10n.change,
            onTap: pickCustomer,
          );
    final warehouseRow = AppValueRow(
      label: l10n.warehouse,
      value: warehouse?.name ?? l10n.selectWarehouse,
      placeholder: warehouse == null,
      action: activeWarehouses.length <= 1
          ? null
          : warehouse == null
          ? l10n.chooseAction
          : l10n.change,
      onTap: activeWarehouses.length > 1 ? pickWarehouse : null,
    );
    final productDropdown = AppFilledDropdown<String>(
      key: ValueKey('line-product-$lineFormVersion-${products.length}'),
      hint: l10n.selectProduct,
      value: lineProductId,
      items: [
        for (final p in products)
          DropdownMenuItem<String>(
            value: p.id,
            // Nothing left: shown, marked, not selectable.
            enabled: _stockOf(p) != 0,
            child: Text(
              _stockOf(p) != 0
                  ? '${p.name} · ${formatDT(p.priceTtc)} ${l10n.inclVatShort}'
                  : '${p.name} · ${l10n.statusOutOfStock}',
              maxLines: desktop ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: _stockOf(p) != 0
                  ? null
                  : const TextStyle(color: AppColors.dangerText),
            ),
          ),
      ],
      onChanged: (v) => setState(() => lineProductId = v),
    );
    // The picked product's stock, before it is added.
    final pickedNote = _stockNote(byId[lineProductId], _qty, l10n);
    final qtyField = AppFilledField(
      controller: qtyController,
      digitsOnly: true,
      textAlign: TextAlign.center,
      hint: l10n.quantity,
      onChanged: (_) => setState(() {}),
    );
    final addButton = SizedBox(
      height: desktop ? 48 : 56,
      width: 110,
      child: FilledButton(
        onPressed: _canAddLine ? _addLine : null,
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
        ),
        child: Text(l10n.addAction),
      ),
    );
    final noLines = Text(
      l10n.addAtLeastOneProduct,
      textAlign: TextAlign.center,
      style: AppTheme.font(size: 15, color: AppColors.textSecondary),
    );
    final linesTitle = lines.isEmpty
        ? l10n.lines
        : '${l10n.lines} · ${lines.length}';
    final stampRow = AppSwitchRow(
      key: const ValueKey('stamp-duty-row'),
      switchKey: const ValueKey('stamp-duty-switch'),
      label: l10n.stampDuty,
      sub: l10n.stampDutySwitchHint(formatDT(saleStampDuty)),
      value: withStamp,
      onChanged: (v) => setState(() => stampOverride = v),
    );
    final notesField = AppFilledField(
      controller: notesController,
      hint: '${l10n.notes} (${l10n.optional})',
      maxLines: 3,
    );
    final banner = widget.prefill == null
        ? null
        : AppCorrectionBanner(
            l10n.correctingSaleBanner(
              widget.prefill!.correcting,
              widget.prefill!.creditNote,
            ),
          );
    final topBar = AppDetailTopBar(
      title: isEditing
          ? l10n.editSale
          : widget.prefill != null
          ? l10n.correctSaleTopTitle
          : l10n.newSale,
      close: !isEditing,
    );

    if (desktop) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: topBar,
        body: WebPage(
          main: [
            ?banner,
            WebCard(
              title: l10n.invoiceDetails,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: WebCard(
                            padding: const EdgeInsets.all(16),
                            child: customerRow,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: WebCard(
                            padding: const EdgeInsets.all(16),
                            child: warehouseRow,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppFieldLabel('${l10n.reference} (${l10n.optional})'),
                  AppFilledField(controller: referenceController),
                  if (!isEditing) ...[const Divider(height: 32), stampRow],
                ],
              ),
            ),
            WebCard(
              title: l10n.addProductLine,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: productDropdown),
                      const SizedBox(width: 12),
                      SizedBox(width: 140, child: qtyField),
                      const SizedBox(width: 12),
                      addButton,
                    ],
                  ),
                  if (pickedNote != null) ...[
                    const SizedBox(height: 8),
                    pickedNote,
                  ],
                ],
              ),
            ),
            WebCard(
              title: linesTitle,
              padding: EdgeInsets.zero,
              child: lines.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: noLines,
                    )
                  : WebLineTable(
                      headers: [
                        l10n.product,
                        l10n.qtyShort,
                        '${l10n.price} ${l10n.inclVatShort}',
                        l10n.total,
                        '',
                      ],
                      widths: AppBreakpoints.isNarrowWeb(context)
                          ? const [140, 80, 80, 48]
                          : const [160, 130, 120, 48],
                      rows: [
                        for (var i = 0; i < lines.length; i++)
                          [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  keepUnit(lines[i].productName),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.font(
                                    size: 14,
                                    weight: FontWeight.w500,
                                  ),
                                ),
                                ?_stockNote(
                                  byId[lines[i].productId],
                                  lines[i].quantity,
                                  l10n,
                                ),
                              ],
                            ),
                            AppQtyStepper(
                              key: ValueKey('${lines[i].productId}-$i'),
                              value: lines[i].quantity,
                              onChanged: (q) => _setQty(i, q),
                            ),
                            Text(
                              formatAmount(
                                lines[i].unitPrice *
                                    (1 + lines[i].vatRate / 100),
                              ),
                              style: AppTheme.font(
                                size: 14,
                                tabularFigures: true,
                              ),
                            ),
                            Text(
                              formatAmount(lines[i].lineTotalTtc),
                              style: AppTheme.font(
                                size: 14,
                                weight: FontWeight.w600,
                                tabularFigures: true,
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.removeLine,
                              onPressed: () =>
                                  setState(() => lines.removeAt(i)),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.iconMuted,
                              ),
                            ),
                          ],
                      ],
                    ),
            ),
            WebCard(title: l10n.notes, child: notesField),
          ],
          side: [
            WebTotalsCard(
              subtotal: subtotalHt,
              vat: totalVat,
              stampDuty: stampDuty,
              total: totalTtc,
              buttonLabel: l10n.confirmSale,
              loading: saleState.isLoading,
              onPressed: _canSubmit ? () => _submit(l10n) : null,
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: topBar,
      body: GestureDetector(
        // A tap outside a field closes the keyboard.
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                8,
                AppSpacing.page,
                24,
              ),
              children: [
                if (banner != null) ...[
                  const SizedBox(height: 8),
                  banner,
                  const SizedBox(height: 4),
                ],
                AppSectionLabel(l10n.invoiceDetails, first: banner == null),
                AppFormCard(
                  children: [
                    customerRow,
                    const Divider(height: 24),
                    warehouseRow,
                    const SizedBox(height: 12),
                    AppFieldLabel(l10n.reference),
                    AppFilledField(
                      controller: referenceController,
                      hint: '${l10n.reference} (${l10n.optional})',
                    ),
                    if (!isEditing) ...[const Divider(height: 24), stampRow],
                  ],
                ),

                AppSectionLabel(l10n.addProductLine),
                AppFormCard(
                  children: [
                    productDropdown,
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: qtyField),
                        const SizedBox(width: 12),
                        addButton,
                      ],
                    ),
                    if (pickedNote != null) ...[
                      const SizedBox(height: 10),
                      Align(alignment: Alignment.centerLeft, child: pickedNote),
                    ],
                  ],
                ),

                AppSectionLabel(linesTitle),
                if (lines.isEmpty)
                  AppFormCard(children: [noLines])
                else
                  for (var i = 0; i < lines.length; i++)
                    AppFormLineCard(
                      key: ValueKey('${lines[i].productId}-$i'),
                      name: keepUnit(lines[i].productName),
                      detail:
                          '${formatDT(lines[i].unitPrice * (1 + lines[i].vatRate / 100))} ${l10n.inclVatShort}',
                      note: _stockNote(
                        byId[lines[i].productId],
                        lines[i].quantity,
                        l10n,
                      ),
                      quantity: lines[i].quantity,
                      onQuantity: (q) => _setQty(i, q),
                      total: lines[i].lineTotalTtc,
                      onRemove: () => setState(() => lines.removeAt(i)),
                    ),

                AppSectionLabel(l10n.notes),
                notesField,
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppTotalsBar(
        subtotal: subtotalHt,
        vat: totalVat,
        stampDuty: stampDuty,
        total: totalTtc,
        buttonLabel: l10n.confirmSale,
        loading: saleState.isLoading,
        onPressed: _canSubmit ? () => _submit(l10n) : null,
      ),
    );
  }
}
