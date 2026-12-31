import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_form_kit.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../stock/presentation/providers/product_provider.dart';
import '../../../stock/presentation/providers/warehouse_provider.dart';
import '../../../suppliers/presentation/providers/supplier_provider.dart';
import '../../domain/entities/purchase_line_entity.dart';
import '../providers/purchase_provider.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../shared/widgets/unsaved_changes.dart';
import '../../../../shared/widgets/app_notes_dialog.dart';

/// What Correct hands to New purchase: the cancelled purchase's supplier,
/// warehouse and lines, to fix and confirm as a new order.
class PurchasePrefill {
  final String? supplierId;
  final String? warehouseId;
  final String? notes;
  final List<PurchaseLineEntity> lines;

  /// The cancelled order (BC-…).
  final String correcting;

  const PurchasePrefill({
    required this.supplierId,
    required this.warehouseId,
    required this.lines,
    required this.correcting,
    this.notes,
  });
}

class CreatePurchasePage extends ConsumerStatefulWidget {
  /// When set, the page edits that purchase instead of creating a new one
  /// (only while it waits for delivery: a received one is locked).
  final String? existingPurchaseId;

  /// Set by Correct: a new purchase that starts as a copy of the cancelled one.
  final PurchasePrefill? prefill;

  const CreatePurchasePage({super.key, this.existingPurchaseId, this.prefill});

  @override
  ConsumerState<CreatePurchasePage> createState() => _CreatePurchasePageState();
}

class _CreatePurchasePageState extends ConsumerState<CreatePurchasePage>
    with UnsavedChanges<CreatePurchasePage> {
  String? supplierId;
  String? warehouseId;
  String status = 'received';

  /// Bumped after each added line so the product picker resets to empty.
  int lineFormVersion = 0;

  final referenceController = TextEditingController();
  final notesController = TextEditingController();
  final List<PurchaseLineEntity> lines = [];

  bool get isEditing => widget.existingPurchaseId != null;

  @override
  List<Object?> get formValues => [
    supplierId,
    warehouseId,
    status,
    referenceController.text,
    notesController.text,
    for (final l in lines) (l.productId, l.quantity, l.unitCost),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      ref.read(supplierListProvider.notifier).load();
      ref.read(warehouseListProvider.notifier).load();
      ref.read(productListProvider.notifier).load();

      if (isEditing) {
        final result = await ref
            .read(purchaseRepositoryProvider)
            .getPurchaseDetail(widget.existingPurchaseId!);
        if (!mounted) return;
        result.fold((_) {}, (detail) {
          setState(() {
            supplierId = detail.purchase.supplierId;
            warehouseId = detail.purchase.warehouseId;
            referenceController.text = detail.purchase.reference ?? '';
            notesController.text = detail.purchase.notes ?? '';
            status = detail.purchase.status;
            lines.addAll(detail.lines);
          });
          markClean();
        });
      }
    });
    markClean();
    // After markClean: leaving a correction unconfirmed asks first.
    final p = widget.prefill;
    if (p != null) {
      supplierId = p.supplierId;
      warehouseId = p.warehouseId;
      notesController.text = p.notes ?? '';
      lines.addAll(p.lines);
    }
  }

  @override
  void dispose() {
    referenceController.dispose();
    notesController.dispose();
    super.dispose();
  }

  double get subtotalHt => lines.fold(0, (sum, l) => sum + l.lineTotal);
  double get totalVat => lines.fold(0, (sum, l) => sum + l.vatAmount);
  double get totalTtc => subtotalHt + totalVat;

  bool get _canSubmit =>
      supplierId != null && warehouseId != null && lines.isNotEmpty;

  String? _orNull(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  void _showSnack(String message, {bool isError = false}) {
    AppSnack.show(context, message, error: isError);
  }

  /// "Add a product": pick one, it arrives with quantity 1 and its usual
  /// cost; both stay editable on the line.
  Future<void> _addProduct(AppLocalizations l10n) async {
    final products = ref
        .read(productListProvider)
        .products
        .where((p) => p.isActive)
        .toList();
    final id = await showAppPicker<String>(
      context: context,
      title: l10n.selectProduct,
      selected: null,
      items: [
        for (final p in products)
          (
            p.id,
            p.name,
            l10n.labelValue(l10n.unitCost, '${formatDT(p.cost)} ${l10n.exclVatShort}'),
          ),
      ],
    );
    final product = products.where((p) => p.id == id).firstOrNull;
    if (product == null || !mounted) return;
    setState(() {
      lines.add(
        PurchaseLineEntity(
          productId: product.id,
          productName: product.name,
          quantity: 1,
          unitCost: product.cost,
          vatRate: product.vatRate,
        ),
      );
      lineFormVersion++;
    });
  }

  void _setLine(int i, {int? quantity, double? unitCost}) {
    final l = lines[i];
    setState(
      () => lines[i] = PurchaseLineEntity(
        productId: l.productId,
        productName: l.productName,
        quantity: quantity ?? l.quantity,
        unitCost: unitCost ?? l.unitCost,
        vatRate: l.vatRate,
      ),
    );
  }

  Future<void> _submit(AppLocalizations l10n) async {
    if (!_canSubmit) return;

    if (isEditing) {
      final error = await ref
          .read(purchaseListProvider.notifier)
          .edit(
            id: widget.existingPurchaseId!,
            supplierId: supplierId!,
            warehouseId: warehouseId!,
            reference: _orNull(referenceController),
            notes: _orNull(notesController),
            lines: lines,
          );
      if (!mounted) return;
      if (error == null) {
        Navigator.of(context).pop(true);
      } else if (error == 'PURCHASE_HAS_PAYMENTS') {
        _showSnack(l10n.purchaseHasPayments, isError: true);
      } else {
        _showSnack(errorText(error, l10n), isError: true);
      }
      return;
    }

    await ref
        .read(purchaseListProvider.notifier)
        .submit(
          supplierId: supplierId!,
          warehouseId: warehouseId!,
          reference: _orNull(referenceController),
          notes: _orNull(notesController),
          status: status,
          lines: lines,
        );
  }

  @override
  String leaveTitle(AppLocalizations l10n) => l10n.discardPurchaseTitle;

  @override
  Widget build(BuildContext context) =>
      guardLeave(context, _buildForm(context));

  Widget _buildForm(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final suppliers = ref.watch(supplierListProvider).suppliers;
    final warehouses = ref.watch(warehouseListProvider).warehouses;
    ref.watch(productListProvider);
    final purchaseState = ref.watch(purchaseListProvider);

    ref.listen(purchaseListProvider, (previous, next) {
      if (!isEditing &&
          next.lastTotal != null &&
          previous?.lastTotal != next.lastTotal) {
        final total = formatAmount(next.lastTotal!);
        _showSnack(
          next.lastNumber != null
              ? l10n.purchaseRecordedNumber(next.lastNumber!, total)
              : l10n.purchaseRecorded(total),
        );
        Navigator.of(context).pop();
      }
      if (next.error != null) {
        _showSnack(errorText(next.error, l10n), isError: true);
      }
    });

    final supplier = suppliers.where((x) => x.id == supplierId).firstOrNull;
    final warehouse = warehouses.where((w) => w.id == warehouseId).firstOrNull;
    final activeWarehouses = warehouses.where((w) => w.isActive).toList();
    // One warehouse: it is the one (as on New sale).
    if (warehouseId == null && activeWarehouses.length == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && warehouseId == null) {
          final untouched = !isDirty;
          setState(() => warehouseId = activeWarehouses.first.id);
          if (untouched) markClean();
        }
      });
    }

    Future<void> pickSupplier() async {
      final v = await showAppPicker<String>(
        context: context,
        title: l10n.selectSupplier,
        selected: supplierId,
        items: [for (final x in suppliers) (x.id, x.name, x.contactPerson)],
      );
      if (v != null) setState(() => supplierId = v);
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
    final banner = widget.prefill == null
        ? null
        : AppCorrectionBanner(
            l10n.correctingPurchaseBanner(widget.prefill!.correcting),
          );
    final topBar = AppDetailTopBar(
      title: isEditing
          ? l10n.editPurchase
          : widget.prefill != null
          ? l10n.correctPurchaseTopTitle
          : l10n.newPurchase,
      close: !isEditing,
    );
    final supplierRow = AppValueRow(
      label: l10n.supplier,
      value: supplier?.name ?? l10n.selectSupplier,
      placeholder: supplier == null,
      action: supplier == null ? l10n.chooseAction : l10n.change,
      onTap: pickSupplier,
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
    // Delivery is chosen when creating; editing keeps it.
    final delivery = isEditing
        ? Align(
            alignment: Alignment.centerLeft,
            child: AppStatusPill(
              status == 'received'
                  ? AppStatus.received
                  : AppStatus.pendingDelivery,
            ),
          )
        : AppSegmentedControl<String>(
            options: [
              (value: 'received', label: l10n.received, icon: null),
              (value: 'draft', label: l10n.pendingDelivery, icon: null),
            ],
            selected: status,
            onChanged: (v) => setState(() => status = v),
          );
    final notesField = AppFilledField(
      controller: notesController,
      hint: '${l10n.notes} (${l10n.optional})',
      maxLines: 3,
    );

    if (desktop) {
      Widget box(Widget child) => Expanded(
        child: WebCard(padding: const EdgeInsets.all(16), child: child),
      );
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: topBar,
        body: WebPage(
          main: [
            ?banner,
            WebCard(
              title: l10n.purchaseDetails,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        box(supplierRow),
                        const SizedBox(width: 16),
                        box(warehouseRow),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppFieldLabel(
                              '${l10n.reference} (${l10n.optional})',
                            ),
                            AppFilledField(controller: referenceController),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 340,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [AppFieldLabel(l10n.delivery), delivery],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            WebCard(
              title: lines.isEmpty
                  ? l10n.products
                  : '${l10n.products} · ${l10n.linesCount(lines.length)}',
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (lines.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                      child: Text(
                        l10n.addAtLeastOneProduct,
                        style: AppTheme.label,
                      ),
                    )
                  else
                    WebLineTable(
                      headers: [
                        l10n.product,
                        l10n.qtyShort,
                        '${l10n.unitCost} (${l10n.exclVatShort})',
                        '${l10n.total} ${l10n.exclVatShort}',
                        '',
                      ],
                      widths: AppBreakpoints.isNarrowWeb(context)
                          ? const [90, 130, 90, 48]
                          : const [110, 170, 130, 48],
                      rows: [
                        for (var i = 0; i < lines.length; i++)
                          [
                            Text(
                              keepUnit(lines[i].productName),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.font(
                                size: 14,
                                weight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: _NumberCell(
                                key: ValueKey(
                                  'q-${lines[i].productId}-$i-$lineFormVersion',
                                ),
                                text: '${lines[i].quantity}',
                                onChanged: (v) {
                                  final q = int.tryParse(v.trim());
                                  if (q != null && q > 0) {
                                    _setLine(i, quantity: q);
                                  }
                                },
                              ),
                            ),
                            SizedBox(
                              width: 140,
                              child: _NumberCell(
                                key: ValueKey(
                                  'c-${lines[i].productId}-$i-$lineFormVersion',
                                ),
                                text: lines[i].unitCost.toStringAsFixed(2),
                                decimal: true,
                                onChanged: (v) {
                                  final c = double.tryParse(
                                    v.trim().replaceAll(',', '.'),
                                  );
                                  if (c != null && c >= 0) {
                                    _setLine(i, unitCost: c);
                                  }
                                },
                              ),
                            ),
                            Text(
                              formatDT(lines[i].lineTotal),
                              style: AppTheme.font(
                                size: 14,
                                weight: FontWeight.w600,
                                tabularFigures: true,
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.removeLine,
                              onPressed: () => setState(() {
                                lines.removeAt(i);
                                lineFormVersion++;
                              }),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.iconMuted,
                              ),
                            ),
                          ],
                      ],
                    ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => _addProduct(l10n),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.addProductLine),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            WebCard(title: l10n.notes, child: notesField),
          ],
          side: [
            WebTotalsCard(
              subtotal: subtotalHt,
              vat: totalVat,
              total: totalTtc,
              buttonLabel: l10n.confirmPurchase,
              loading: purchaseState.isLoading,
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
                    supplierRow,
                    const Divider(height: 24),
                    warehouseRow,
                    const Divider(height: 32),
                    AppFieldLabel(l10n.reference),
                    AppFilledField(
                      controller: referenceController,
                      hint: '${l10n.reference} (${l10n.optional})',
                    ),
                    const Divider(height: 32),
                    AppFieldLabel(l10n.delivery),
                    delivery,
                  ],
                ),
                AppSectionLabel(
                  lines.isEmpty
                      ? l10n.products
                      : '${l10n.products} · ${l10n.linesCount(lines.length)}',
                ),
                if (lines.isEmpty)
                  AppFormCard(
                    children: [
                      Text(
                        l10n.addAtLeastOneProduct,
                        textAlign: TextAlign.center,
                        style: AppTheme.font(
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  )
                else
                  for (var i = 0; i < lines.length; i++)
                    _PurchaseLineCard(
                      key: ValueKey(
                        '${lines[i].productId}-$i-$lineFormVersion',
                      ),
                      line: lines[i],
                      onQuantity: (q) => _setLine(i, quantity: q),
                      onCost: (c) => _setLine(i, unitCost: c),
                      onRemove: () => setState(() {
                        lines.removeAt(i);
                        lineFormVersion++;
                      }),
                    ),
                const SizedBox(height: 2),
                SizedBox(
                  height: 56,
                  child: TextButton.icon(
                    onPressed: () => _addProduct(l10n),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sheet),
                      ),
                      textStyle: AppTheme.font(
                        size: 16,
                        weight: FontWeight.w600,
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addProductLine),
                  ),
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
        total: totalTtc,
        buttonLabel: l10n.confirmPurchase,
        loading: purchaseState.isLoading,
        onPressed: _canSubmit ? () => _submit(l10n) : null,
      ),
    );
  }
}

/// One purchase line (Stitch): name and line total, then quantity and unit
/// cost side by side, both editable.
class _PurchaseLineCard extends StatefulWidget {
  const _PurchaseLineCard({
    super.key,
    required this.line,
    required this.onQuantity,
    required this.onCost,
    required this.onRemove,
  });

  final PurchaseLineEntity line;
  final ValueChanged<int> onQuantity;
  final ValueChanged<double> onCost;
  final VoidCallback onRemove;

  @override
  State<_PurchaseLineCard> createState() => _PurchaseLineCardState();
}

class _PurchaseLineCardState extends State<_PurchaseLineCard> {
  late final qty = TextEditingController(text: '${widget.line.quantity}');
  late final cost = TextEditingController(
    text: widget.line.unitCost.toStringAsFixed(2),
  );

  @override
  void dispose() {
    qty.dispose();
    cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  keepUnit(widget.line.productName),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(size: 17, weight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatDT(widget.line.lineTotal),
                    style: AppTheme.font(
                      size: 17,
                      weight: FontWeight.w700,
                      tabularFigures: true,
                    ),
                  ),
                  // Purchase lines are before VAT; say so.
                  Text(l10n.exclVatShort, style: AppTheme.label),
                ],
              ),
              IconButton(
                tooltip: l10n.removeLine,
                onPressed: widget.onRemove,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, color: AppColors.iconMuted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppFieldLabel(l10n.quantity),
                    AppFilledField(
                      controller: qty,
                      digitsOnly: true,
                      onChanged: (v) {
                        final q = int.tryParse(v.trim());
                        if (q != null && q > 0) widget.onQuantity(q);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppFieldLabel('${l10n.unitCost} (${l10n.exclVatShort})'),
                    AppFilledField(
                      controller: cost,
                      decimal: true,
                      suffix: 'DT',
                      onChanged: (v) {
                        // Accepts "8.2" and "8,2": French keyboards use a comma.
                        final c = double.tryParse(
                          v.trim().replaceAll(',', '.'),
                        );
                        if (c != null && c >= 0) widget.onCost(c);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A number typed straight into a web lines table.
class _NumberCell extends StatefulWidget {
  const _NumberCell({
    super.key,
    required this.text,
    required this.onChanged,
    this.decimal = false,
  });

  final String text;
  final bool decimal;
  final ValueChanged<String> onChanged;

  @override
  State<_NumberCell> createState() => _NumberCellState();
}

class _NumberCellState extends State<_NumberCell> {
  late final controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppFilledField(
    controller: controller,
    digitsOnly: !widget.decimal,
    decimal: widget.decimal,
    textAlign: TextAlign.right,
    suffix: widget.decimal ? 'DT' : null,
    onChanged: widget.onChanged,
  );
}
