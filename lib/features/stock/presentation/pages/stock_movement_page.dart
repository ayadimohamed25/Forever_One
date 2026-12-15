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

typedef _MovementType = ({String label, IconData icon, Color color});

class StockMovementPage extends ConsumerStatefulWidget {
  const StockMovementPage({super.key, this.initialProductId});

  /// Preselected product (opened from a product's page).
  final String? initialProductId;

  @override
  ConsumerState<StockMovementPage> createState() => _StockMovementPageState();
}

class _StockMovementPageState extends ConsumerState<StockMovementPage> {
  late String? productId = widget.initialProductId;
  String? warehouseId;
  String type = 'in';
  final quantityController = TextEditingController();
  final noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(productListProvider.notifier).load();
      ref.read(warehouseListProvider.notifier).load();
    });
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
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        t.label,
                        maxLines: 1,
                        style: AppTheme.font(
                          size: 16,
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
    final incoming = m['type'] == 'in';
    final qty = int.tryParse('${m['quantity']}') ?? 0;
    final note = movementNote(
      (m['note'] ?? '').toString(),
      sale: l10n.movementFromSale,
      purchase: l10n.movementFromPurchase,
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

  @override
  Widget build(BuildContext context) {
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
        setState(() {});
      }
      if (next.error != null) {
        AppSnack.error(context, errorText(next.error, l10n));
      }
    });

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(title: l10n.stockMovement),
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
                AppSectionLabel(l10n.movementType, first: true),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                  child: Row(
                    children: [
                      for (final e in types.entries) _typeCard(e.key, e.value),
                    ],
                  ),
                ),
                AppSectionLabel(l10n.details),
                AppFormCard(
                  children: [
                    AppFieldLabel(l10n.product),
                    AppFilledDropdown<String>(
                      key: ValueKey('products-${products.length}'),
                      hint: l10n.selectProduct,
                      value: products.any((p) => p.id == productId)
                          ? productId
                          : null,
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
                      selectedLabel: (id) =>
                        products.firstWhere((p) => p.id == id).name,
                    onChanged: (v) => setState(() => productId = v),
                    ),
                    const SizedBox(height: 16),
                    AppFieldLabel(l10n.warehouse),
                    AppFilledDropdown<String>(
                      key: ValueKey('warehouses-${warehouses.length}'),
                      hint: l10n.selectWarehouse2,
                      value: warehouses.any((w) => w.id == warehouseId)
                          ? warehouseId
                          : null,
                      items: [
                        for (final w in warehouses)
                          DropdownMenuItem<String>(
                            value: w.id,
                            child: Text(w.name, maxLines: 1),
                          ),
                      ],
                      onChanged: (v) => setState(() => warehouseId = v),
                    ),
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
                  ],
                ),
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
