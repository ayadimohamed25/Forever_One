import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_form_kit.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../providers/product_provider.dart';
import '../providers/stock_movement_provider.dart';
import '../providers/warehouse_provider.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/unsaved_changes.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../widgets/product_detail_body.dart';

typedef _MovementType = ({String label, IconData icon, Color color});

class StockMovementPage extends ConsumerStatefulWidget {
  const StockMovementPage({super.key, this.initialProductId});

  /// Preselected product (opened from a product's page).
  final String? initialProductId;

  @override
  ConsumerState<StockMovementPage> createState() => _StockMovementPageState();
}

class _StockMovementPageState extends ConsumerState<StockMovementPage>
    with UnsavedChanges<StockMovementPage> {
  late String? productId = widget.initialProductId;
  String? warehouseId;
  String type = 'in';
  final quantityController = TextEditingController();
  final noteController = TextEditingController();

  @override
  List<Object?> get formValues => [
    productId,
    warehouseId,
    type,
    quantityController.text,
    noteController.text,
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(productListProvider.notifier).load();
      ref.read(warehouseListProvider.notifier).load();
    });
    markClean();
  }

  @override
  void dispose() {
    quantityController.dispose();
    noteController.dispose();
    super.dispose();
  }

  /// Each movement type carries its own meaning colour.
  Map<String, _MovementType> _types(AppLocalizations l10n) => {
    'in': (
      label: l10n.stockIn,
      icon: Icons.south_west,
      color: AppColors.success,
    ),
    'out': (
      label: l10n.stockOut,
      icon: Icons.north_east,
      color: AppColors.danger,
    ),
    'transfer': (
      label: l10n.transfer,
      icon: Icons.swap_horiz,
      color: AppColors.accent,
    ),
    'correction': (
      label: l10n.correction,
      icon: Icons.tune,
      color: AppColors.warning,
    ),
  };

  bool get _canSubmit =>
      productId != null &&
      warehouseId != null &&
      (int.tryParse(quantityController.text.trim()) ?? 0) > 0;

  void _submit() {
    if (!_canSubmit) return;
    FocusScope.of(context).unfocus();
    ref
        .read(stockMovementProvider.notifier)
        .record(
          productId: productId!,
          warehouseId: warehouseId!,
          type: type,
          quantity: int.parse(quantityController.text.trim()),
          note: noteController.text.trim().isEmpty
              ? null
              : noteController.text.trim(),
        );
  }

  /// Stitch: four equal tiles; the selected one takes its type's soft
  /// colour and coloured text.
  Widget _typeCard(String key, _MovementType t) {
    final selected = type == key;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: selected ? AppColors.soft(t.color) : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            side: BorderSide(
              color: selected ? t.color : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => setState(() => type = key),
            child: Semantics(
              selected: selected,
              button: true,
              child: SizedBox(
                height: 60,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktopLayout(context) ? 2 : 6,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        t.label,
                        maxLines: 1,
                        style: AppTheme.font(
                          size: isDesktopLayout(context) ? 14 : 16,
                          weight: FontWeight.w600,
                          color: selected
                              ? AppColors.textOn(t.color)
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The latest movements of the whole shop, under the form.
  List<Widget> _recent(AppLocalizations l10n) {
    final rows = ref.watch(recentMovementsProvider).valueOrNull ?? const [];
    if (rows.isEmpty) return const [];
    return [
      AppSectionLabel(l10n.recentMovements),
      AppFormCard(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            _recentRow(rows[i], l10n),
          ],
        ],
      ),
    ];
  }

  Widget _recentRow(Map<String, dynamic> m, AppLocalizations l10n) {
    final incoming = m['type'] == 'in' || m['type'] == 'return';
    final qty = int.tryParse('${m['quantity']}') ?? 0;
    final note = movementNote(
      (m['note'] ?? '').toString(),
      sale: l10n.movementFromSale,
      purchase: l10n.movementFromPurchase,
                          returned: (n) => l10n.movementReturnNote(n),
    );
    final date = DateTime.tryParse('${m['created_at']}');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${m['product_name']}',
                style: AppTheme.font(size: 15, weight: FontWeight.w600),
              ),
              Text(
                [
                  if (m['warehouse_name'] != null) '${m['warehouse_name']}',
                  if (date != null) formatDate(date),
                ].join(' · '),
                style: AppTheme.label,
              ),
              if (note.isNotEmpty) Text(note, style: AppTheme.label),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${incoming ? '+' : '−'}$qty',
          style: AppTheme.font(
            size: 16,
            weight: FontWeight.w600,
            tabularFigures: true,
            color: incoming ? AppColors.successText : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  /// Web: the whole shop's latest movements as a table beside the form.
  Widget _recentTable(
    AppLocalizations l10n, {
    required bool source,
    required bool warehouse,
  }) {
    final rows = ref.watch(recentMovementsProvider).valueOrNull ?? const [];
    Widget text(Object? v, {bool strong = false}) => Text(
      '${v ?? '—'}',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: strong
          ? AppTheme.font(size: 14, weight: FontWeight.w600)
          : AppTheme.label,
    );
    return WebCard(
      title: l10n.recentMovements,
      padding: EdgeInsets.zero,
      child: rows.isEmpty
          ? Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Text(l10n.noStockHistory, style: AppTheme.label),
            )
          : WebLineTable(
              headers: [
                l10n.product,
                l10n.colType,
                l10n.qtyShort,
                if (warehouse) l10n.warehouse,
                if (source) l10n.colSource,
                l10n.date,
              ],
              widths: [84, 52, if (warehouse) 140, if (source) 96, 92],
              left: source
                  ? const {1, 3, 4}
                  : warehouse
                  ? const {1, 3}
                  : const {1},
              rows: [
                for (final m in rows)
                  [
                    text(m['product_name'], strong: true),
                    movementBadge('${m['type']}', l10n),
                    Text(
                      '${m['quantity']}',
                      style: AppTheme.font(
                        size: 14,
                        weight: FontWeight.w600,
                        tabularFigures: true,
                      ),
                    ),
                    if (warehouse) text(m['warehouse_name']),
                    if (source)
                      text(
                        movementNote(
                          (m['note'] ?? '').toString(),
                          sale: l10n.movementFromSale,
                          purchase: l10n.movementFromPurchase,
                          returned: (n) => l10n.movementReturnNote(n),
                        ),
                      ),
                    text(switch (DateTime.tryParse('${m['created_at']}')) {
                      final DateTime d => formatDate(d),
                      null => null,
                    }),
                  ],
              ],
            ),
    );
  }

  @override
  String leaveTitle(AppLocalizations l10n) => l10n.discardMovementTitle;

  /// As a bottom-bar tab (a stock manager's) or a menu page there is nothing
  /// to pop: the shell asks before leaving instead (bottom bar, menu, Back).
  @override
  bool get guardsLeave => !AppTabRootScope.isActive(context);

  /// The tab keeps this page in memory: after Discard it starts fresh.
  @override
  void discardChanges() => setState(() {
    productId = widget.initialProductId;
    warehouseId = null;
    type = 'in';
    quantityController.clear();
    noteController.clear();
    markClean();
  });

  @override
  Widget build(BuildContext context) =>
      guardLeave(context, _buildForm(context));

  Widget _buildForm(BuildContext context) {
    final desktop = isDesktopLayout(context);
    final tabRoot = AppTabRootScope.isActive(context);
    final l10n = AppLocalizations.of(context)!;
    final products = ref
        .watch(productListProvider)
        .products
        .where((p) => p.isActive)
        .toList();
    final warehouses = ref.watch(warehouseListProvider).warehouses;
    final state = ref.watch(stockMovementProvider);
    final types = _types(l10n);

    ref.listen(stockMovementProvider, (previous, next) {
      if (next.lastCurrentStock != null &&
          previous?.lastCurrentStock != next.lastCurrentStock) {
        AppSnack.success(
          context,
          l10n.movementRecorded(next.lastCurrentStock!),
        );
        quantityController.clear();
        noteController.clear();
        // Refresh so the stock shown in the product list is current.
        ref.read(productListProvider.notifier).load();
        ref.invalidate(recentMovementsProvider);
        // Recorded: nothing left to lose until the next change.
        setState(markClean);
      }
      if (next.error != null) {
        AppSnack.error(context, errorText(next.error, l10n));
      }
    });

    final productField = AppFilledDropdown<String>(
      key: ValueKey('products-${products.length}'),
      hint: l10n.selectProduct,
      value: products.any((p) => p.id == productId) ? productId : null,
      items: [
        for (final p in products)
          DropdownMenuItem<String>(
            value: p.id,
            child: Text(
              '${p.name} · ${p.currentStock} ${p.unit}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      selectedLabel: (id) => products.firstWhere((p) => p.id == id).name,
      onChanged: (v) => setState(() => productId = v),
    );
    final warehouseField = AppFilledDropdown<String>(
      key: ValueKey('warehouses-${warehouses.length}'),
      hint: l10n.selectWarehouse2,
      value: warehouses.any((w) => w.id == warehouseId) ? warehouseId : null,
      items: [
        for (final w in warehouses)
          DropdownMenuItem<String>(
            value: w.id,
            child: Text(w.name, maxLines: 1),
          ),
      ],
      onChanged: (v) => setState(() => warehouseId = v),
    );
    final typeTiles = Row(
      children: [for (final e in types.entries) _typeCard(e.key, e.value)],
    );
    final fields = <Widget>[
      AppFieldLabel(l10n.product),
      productField,
      const SizedBox(height: 16),
      AppFieldLabel(l10n.warehouse),
      warehouseField,
      const SizedBox(height: 16),
      AppFieldLabel(l10n.quantity),
      AppFilledField(
        controller: quantityController,
        hint: l10n.enterQuantity,
        digitsOnly: true,
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 16),
      AppFieldLabel('${l10n.reasonNotes} (${l10n.optional})'),
      AppFilledField(
        controller: noteController,
        hint: l10n.reasonHint,
        maxLines: 3,
      ),
    ];

    if (desktop) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppDetailTopBar(title: l10n.movements),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            AppContentFrame(
              maxWidth: 1232,
              child: WebFormAndList(
                form: WebCard(
                  title: l10n.movementType,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      typeTiles,
                      const SizedBox(height: 16),
                      ...fields,
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 44,
                        child: FilledButton(
                          onPressed: _canSubmit && !state.isLoading
                              ? _submit
                              : null,
                          child: Text(l10n.recordMovement),
                        ),
                      ),
                    ],
                  ),
                ),
                list: LayoutBuilder(
                  builder: (context, box) => _recentTable(
                    l10n,
                    source: box.maxWidth >= 640,
                    warehouse: box.maxWidth >= 600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      // As a bottom-bar tab (a stock manager's) it is a main screen, with the
      // menu button and the title in the page; pushed from elsewhere it has Back.
      appBar: tabRoot
          ? const AppMainTopBar()
          : AppDetailTopBar(title: l10n.stockMovement),
      body: GestureDetector(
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
                if (tabRoot)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                    child: Semantics(
                      header: true,
                      child: Text(l10n.stockMovement,
                          style: AppTheme.heading(size: 30, height: 1.2)),
                    ),
                  ),
                AppSectionLabel(l10n.movementType, first: tabRoot ? false : true),
                typeTiles,
                AppSectionLabel(l10n.details),
                AppFormCard(children: fields),
                if (state.lastCurrentStock != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.successSoft,
                      border: Border.all(color: AppColors.successBorder),
                      borderRadius: BorderRadius.circular(AppRadius.sheet),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          size: 22,
                          color: AppColors.successText,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.currentStockAfter(state.lastCurrentStock!),
                            style: AppTheme.font(
                              size: 15,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                ..._recent(l10n),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppFixedActionButton(
        label: l10n.recordMovement,
        loading: state.isLoading,
        onPressed: _canSubmit ? _submit : null,
      ),
    );
  }
}
