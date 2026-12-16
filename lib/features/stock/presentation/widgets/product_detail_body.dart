import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_data_table.dart';
import '../../../../shared/widgets/app_motion.dart';
import '../../../../shared/widgets/app_side_panel.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/stock_movement_history_entity.dart';
import '../providers/product_provider.dart';
import 'product_form_route.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../pages/product_detail_page.dart';
import '../pages/stock_movement_page.dart';

/// The category colour of a product, or null without a valid one.
Color? productCategoryColor(ProductEntity p) {
  final hex = p.categoryColorHex?.replaceAll('#', '');
  if (hex == null || hex.length != 6) return null;
  final v = int.tryParse(hex, radix: 16);
  return v == null ? null : Color(0xFF000000 | v);
}

/// In, Out, Transfer or Correction as a pill (web tables).
Widget movementBadge(String type, AppLocalizations l10n) => switch (type) {
  'in' => AppBadge(label: l10n.stockIn, tone: BadgeTone.success),
  'out' => AppBadge(label: l10n.stockOut, tone: BadgeTone.danger),
  'transfer' => AppBadge(label: l10n.transfer, tone: BadgeTone.info),
  _ => AppBadge(label: l10n.correction, tone: BadgeTone.warning),
};

/// Everything about one product, shared by the side panel (wide list) and
/// the full detail page (phones). [compact] = panel.
class ProductDetailBody extends ConsumerStatefulWidget {
  final String productId;
  final bool compact;
  final VoidCallback? onChanged;

  const ProductDetailBody({
    super.key,
    required this.productId,
    this.compact = false,
    this.onChanged,
  });

  @override
  ConsumerState<ProductDetailBody> createState() => _ProductDetailBodyState();
}

class _ProductDetailBodyState extends ConsumerState<ProductDetailBody> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void didUpdateWidget(ProductDetailBody old) {
    super.didUpdateWidget(old);
    if (old.productId != widget.productId) Future.microtask(_load);
  }

  Future<void> _load() =>
      ref.read(productDetailProvider.notifier).load(widget.productId);

  Future<void> _edit(ProductEntity p) async {
    final input = await openProductForm(context, ref, existing: p);
    if (input == null) return;
    await ref.read(productListProvider.notifier).update(p.id, input);
    if (!mounted) return;
    widget.onChanged?.call();
    _load();
  }

  Future<void> _movement(ProductEntity p) async {
    await screenNavigator(context).push(
      MaterialPageRoute(
        builder: (_) => StockMovementPage(initialProductId: p.id),
      ),
    );
    if (!mounted) return;
    widget.onChanged?.call();
    _load();
  }

  AppStatus _pill(ProductEntity p) => !p.isActive
      ? AppStatus.inactive
      : p.currentStock <= 0
      ? AppStatus.outOfStock
      : p.isLowStock
      ? AppStatus.lowStock
      : AppStatus.inStock;

  /// "7 left · Minimum 20" over the bar (full = the max threshold, else three
  /// times the minimum).
  Widget _meterBlock(ProductEntity p, AppLocalizations l10n, double size) {
    final full = (p.maxThreshold ?? p.minThreshold * 3).clamp(1, 1 << 30);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.stockLeft('${p.currentStock < 0 ? 0 : p.currentStock}'),
                style: AppTheme.heading(size: size, tabularFigures: true),
              ),
            ),
            Text(l10n.minimumN(p.minThreshold), style: AppTheme.label),
          ],
        ),
        const SizedBox(height: 10),
        AppMeter(
          value: (p.currentStock / full).clamp(0.0, 1.0).toDouble(),
          color: p.currentStock <= 0
              ? AppColors.danger
              : p.isLowStock
              ? AppColors.warning
              : AppColors.success,
          height: 8,
        ),
      ],
    );
  }

  Widget _infoRows(List<(String, String)> rows) => Column(
    children: [
      for (var i = 0; i < rows.length; i++)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            border: i == rows.length - 1
                ? null
                : const Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Text(
                rows[i].$1,
                style: AppTheme.font(size: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  rows[i].$2,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(size: 14, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _buttons(ProductEntity p, AppLocalizations l10n, {bool fill = false}) {
    final edit = OutlinedButton(
      onPressed: () => _edit(p),
      child: Text(l10n.edit),
    );
    final move = FilledButton(
      onPressed: () => _movement(p),
      child: Text(l10n.recordMovement, maxLines: 1),
    );
    return Row(
      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
      children: [
        fill ? Expanded(child: edit) : edit,
        const SizedBox(width: 12),
        fill ? Expanded(child: move) : move,
      ],
    );
  }

  /// Web side panel (Stitch "Stock"): status, level, price, supplier, the two
  /// actions. The rest is on the product's page.
  Widget _webPanel(ProductEntity p, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(right: 32),
        child: Text(p.name, maxLines: 2, style: AppTheme.heading(size: 18)),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          AppStatusPill(_pill(p)),
          const Spacer(),
          IconButton(
            tooltip: l10n.openProduct,
            visualDensity: VisualDensity.compact,
            onPressed: () => screenNavigator(context).push(
              MaterialPageRoute(
                builder: (_) => ProductDetailPage(productId: p.id),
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
      const Divider(height: 28),
      _meterBlock(p, l10n, 17),
      const Divider(height: 28),
      _infoRows([
        (l10n.priceTtc, formatDT(p.priceTtc)),
        (l10n.defaultSupplier, p.supplierName ?? l10n.noSupplier),
      ]),
      const SizedBox(height: 20),
      _buttons(p, l10n, fill: true),
    ],
  );

  /// Web page (Stitch "Product details").
  Widget _web(
    ProductEntity p,
    List<StockMovementHistoryEntity> history,
    AppLocalizations l10n,
  ) {
    String? clean(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
    Widget pair(Widget a, Widget b, {double? second}) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 24),
          second == null
              ? Expanded(child: b)
              : SizedBox(width: second, child: b),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pair(
          WebCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(p.name, style: AppTheme.heading(size: 20)),
                          AppStatusPill(_pill(p)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.categoryName ?? l10n.noCategory,
                        style: AppTheme.label,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _buttons(p, l10n),
              ],
            ),
          ),
          WebCard(child: Center(child: _meterBlock(p, l10n, 20))),
          second: 380,
        ),
        const SizedBox(height: 20),
        pair(
          WebCard(
            title: l10n.generalInfo,
            child: _infoRows([
              if (clean(p.sku) != null) (l10n.productCode, p.sku!.trim()),
              if (clean(p.barcode) != null) (l10n.barcode, p.barcode!.trim()),
              (l10n.category, p.categoryName ?? l10n.noCategory),
              if (clean(p.supplierName) != null)
                (l10n.defaultSupplier, p.supplierName!),
              (l10n.unit, p.unit),
              if (clean(p.purchaseUnit) != null)
                (
                  l10n.purchaseUnit,
                  p.unitsPerPurchase > 1
                      ? l10n.unitsOf(p.purchaseUnit!.trim(), p.unitsPerPurchase)
                      : p.purchaseUnit!.trim(),
                ),
              if (clean(p.shelfLocation) != null)
                (l10n.shelfLocation, p.shelfLocation!.trim()),
              if (clean(p.description) != null)
                (l10n.description, p.description!.trim()),
            ]),
          ),
          WebCard(
            title: l10n.pricingAndVat,
            child: _infoRows([
              (l10n.priceHt, formatDT(p.price)),
              (l10n.cost, formatDT(p.cost)),
              (l10n.vatRate, '${p.vatRate.toStringAsFixed(0)}%'),
              (l10n.priceTtc, formatDT(p.priceTtc)),
              (
                l10n.marginAmount,
                '${formatDT(p.margin)} · ${p.marginPercent.toStringAsFixed(0)}%',
              ),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        WebCard(
          title: l10n.stockHistory,
          padding: EdgeInsets.zero,
          child: history.isEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Text(l10n.noStockHistory, style: AppTheme.label),
                )
              : WebLineTable(
                  headers: [
                    l10n.colType,
                    l10n.quantity,
                    l10n.warehouse,
                    l10n.colSource,
                    l10n.date,
                  ],
                  widths: const [100, null, null, 120],
                  left: const {2, 3},
                  rows: [
                    for (final h in history)
                      [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: movementBadge(h.type, l10n),
                        ),
                        Text(
                          '${h.quantity}',
                          style: AppTheme.font(
                            size: 14,
                            weight: FontWeight.w600,
                            tabularFigures: true,
                          ),
                        ),
                        Text(
                          h.warehouseName ?? '—',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body,
                        ),
                        Text(
                          h.note == null || h.note!.trim().isEmpty
                              ? '—'
                              : movementNote(
                                  h.note!,
                                  sale: l10n.movementFromSale,
                                  purchase: l10n.movementFromPurchase,
                                ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.label,
                        ),
                        Text(formatDate(h.createdAt), style: AppTheme.label),
                      ],
                  ],
                ),
        ),
      ],
    );
  }

  ({String label, BadgeTone tone}) _stockStatus(
    ProductEntity p,
    AppLocalizations l10n,
  ) {
    if (!p.isActive) return (label: l10n.inactive, tone: BadgeTone.neutral);
    if (p.currentStock <= 0) {
      return (label: l10n.statusOutOfStock, tone: BadgeTone.danger);
    }
    if (p.isLowStock) {
      return (label: l10n.statusLowStock, tone: BadgeTone.warning);
    }
    return (label: l10n.ok, tone: BadgeTone.success);
  }

  static BoxDecoration get _card => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.sheet),
    border: Border.all(color: AppColors.border),
    boxShadow: AppColors.cardShadow,
  );

  /// The full page (Stitch "Product details"): name + status, stock vs
  /// minimum, general information (the only place with the product code
  /// and barcode), pricing & VAT, then the stock history.
  Widget _phone(
    ProductEntity p,
    List<StockMovementHistoryEntity> history,
    AppLocalizations l10n,
  ) {
    final status = !p.isActive
        ? AppStatus.inactive
        : p.currentStock <= 0
        ? AppStatus.outOfStock
        : p.isLowStock
        ? AppStatus.lowStock
        : AppStatus.inStock;
    final barColor = p.currentStock <= 0
        ? AppColors.danger
        : p.isLowStock
        ? AppColors.warning
        : AppColors.success;
    // Full bar = the max threshold, else three times the minimum.
    final full = (p.maxThreshold ?? p.minThreshold * 3).clamp(1, 1 << 30);

    Widget card(List<Widget> children, {EdgeInsets? padding}) => Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.gap),
      padding: padding ?? const EdgeInsets.fromLTRB(20, 18, 20, 8),
      decoration: _card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text.toUpperCase(),
        style: AppTheme.labelSm.copyWith(fontSize: 13),
      ),
    );
    List<Widget> rows(List<(String, String, bool)> items) => [
      for (var i = 0; i < items.length; i++)
        Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: i == items.length - 1
                ? null
                : const Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Text(
                items[i].$1,
                style: AppTheme.font(size: 16, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  items[i].$2,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: items[i].$3
                      ? AppTheme.heading(size: 22, tabularFigures: true)
                      : AppTheme.font(
                          size: 16,
                          weight: FontWeight.w600,
                          // Only figures: a code's hyphen ("PRD-017") turns
                          // wide with tabular figures.
                          tabularFigures: !RegExp(
                            r'[A-Za-z-]',
                          ).hasMatch(items[i].$2.replaceAll('DT', '')),
                        ),
                ),
              ),
            ],
          ),
        ),
    ];
    String? clean(String? v) => v == null || v.trim().isEmpty ? null : v.trim();

    final sections = <Widget>[
      card(padding: const EdgeInsets.all(20), [
        Text(p.name, style: AppTheme.heading(size: 22)),
        const SizedBox(height: 4),
        Text(
          p.categoryName ?? l10n.noCategory,
          style: AppTheme.font(size: 16, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Align(alignment: Alignment.centerLeft, child: AppStatusPill(status)),
      ]),
      card(padding: const EdgeInsets.all(20), [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                l10n.stockLeft('${p.currentStock < 0 ? 0 : p.currentStock}'),
                style: AppTheme.heading(size: 30, tabularFigures: true),
              ),
            ),
            Text(
              l10n.minimumN(p.minThreshold),
              style: AppTheme.font(
                size: 16,
                tabularFigures: true,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AppMeter(
          value: (p.currentStock / full).clamp(0.0, 1.0).toDouble(),
          color: barColor,
          height: 10,
        ),
      ]),
      card([
        label(l10n.generalInfo),
        ...rows([
          if (clean(p.sku) != null) (l10n.productCode, p.sku!.trim(), false),
          if (clean(p.barcode) != null)
            (l10n.barcode, p.barcode!.trim(), false),
          (l10n.category, p.categoryName ?? l10n.noCategory, false),
          if (clean(p.supplierName) != null)
            (l10n.defaultSupplier, p.supplierName!, false),
          (l10n.unit, p.unit, false),
          if (clean(p.purchaseUnit) != null)
            (
              l10n.purchaseUnit,
              p.unitsPerPurchase > 1
                  ? l10n.unitsOf(p.purchaseUnit!.trim(), p.unitsPerPurchase)
                  : p.purchaseUnit!.trim(),
              false,
            ),
          if (clean(p.shelfLocation) != null)
            (l10n.shelfLocation, p.shelfLocation!.trim(), false),
        ]),
      ]),
      card([
        label(l10n.pricingAndVat),
        ...rows([
          (l10n.priceHt, formatDT(p.price), false),
          (l10n.vatRate, '${p.vatRate.toStringAsFixed(0)}%', false),
          (l10n.priceTtc, formatDT(p.priceTtc), true),
          (l10n.cost, formatDT(p.cost), false),
          (
            l10n.marginAmount,
            '${formatDT(p.margin)} · ${p.marginPercent.toStringAsFixed(0)}%',
            false,
          ),
        ]),
      ]),
      card([
        label(l10n.stockHistory),
        if (history.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.noStockHistory,
              style: AppTheme.font(size: 15, color: AppColors.textSecondary),
            ),
          )
        else
          for (var i = 0; i < history.length; i++)
            _historyRow(history[i], l10n, last: i == history.length - 1),
      ]),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++)
          AppEntrance(index: i, stagger: AppMotion.stagger, child: sections[i]),
      ],
    );
  }

  /// "↗ Out · Dépôt Principal · 12/11/2026 · −3" (In: green ↓ and +36).
  Widget _historyRow(
    StockMovementHistoryEntity h,
    AppLocalizations l10n, {
    required bool last,
  }) {
    final (String name, IconData icon) = switch (h.type) {
      'in' => (l10n.stockIn, Icons.south_west),
      'out' => (l10n.stockOut, Icons.north_east),
      'transfer' => (l10n.transfer, Icons.swap_horiz),
      _ => (l10n.correction, Icons.tune),
    };
    final incoming = h.isIncoming;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: incoming ? AppColors.successSoft : AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Icon(
              icon,
              size: 22,
              color: incoming ? AppColors.successText : AppColors.iconMuted,
              semanticLabel: name,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTheme.font(size: 16, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (h.warehouseName != null) h.warehouseName!,
                    formatDate(h.createdAt),
                  ].join(' · '),
                  style: AppTheme.font(
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                // The reason typed with the movement.
                if (h.note != null && h.note!.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    movementNote(
                      h.note!,
                      sale: l10n.movementFromSale,
                      purchase: l10n.movementFromPurchase,
                    ),
                    style: AppTheme.font(
                      size: 14,
                      color: AppColors.textSecondary,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '${incoming ? '+' : '−'}${h.quantity}',
            style: AppTheme.font(
              size: 18,
              weight: FontWeight.w600,
              tabularFigures: true,
              color: incoming ? AppColors.successText : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(productDetailProvider);
    final p = state.product;

    if (state.isLoading || (p == null && state.error == null)) {
      return const AppPanelSkeleton();
    }
    if (p == null || p.id != widget.productId) {
      return AppPanelError(
        message: errorText(state.error, l10n),
        retryLabel: l10n.retry,
        onRetry: _load,
      );
    }

    if (isDesktopLayout(context)) {
      return widget.compact ? _webPanel(p, l10n) : _web(p, state.history, l10n);
    }
    if (!widget.compact) return _phone(p, state.history, l10n);
    final status = _stockStatus(p, l10n);
    final cat = productCategoryColor(p) ?? AppColors.primary;
    // The bar's full width is the max threshold, else four times the minimum.
    final capacity = (p.maxThreshold ?? (p.minThreshold * 4)).clamp(1, 1 << 30);
    final stockColor = p.currentStock <= 0
        ? AppColors.danger
        : p.isLowStock
        ? AppColors.warning
        : AppColors.success;
    final history = widget.compact
        ? state.history.take(5).toList()
        : state.history;

    final sections = <Widget>[
      Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cat.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Text(
              AppAvatar.initialsOf(p.name),
              style: AppTheme.font(
                size: 15,
                weight: FontWeight.w700,
                color: cat,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: widget.compact ? 32 : 0),
                  child: Text(
                    p.name,
                    maxLines: 2,
                    style: AppTheme.heading(size: 18),
                  ),
                ),
                Text(
                  [
                    if ((p.sku ?? '').trim().isNotEmpty) p.sku!,
                    p.categoryName ?? l10n.noCategory,
                  ].join(' · '),
                  style: AppTheme.label,
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          AppBadge(label: status.label, tone: status.tone),
          OutlinedButton.icon(
            onPressed: () => _edit(p),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(l10n.edit),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: AppStatTile(
              label: l10n.stock,
              value: '${p.currentStock} ${p.unit}',
              color: AppColors.textOn(stockColor),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppStatTile(
              label: l10n.priceTtc,
              value: formatDT(p.priceTtc),
            ),
          ),
        ],
      ),
      AppPanelSection(
        title: '${l10n.minThreshold}: ${p.minThreshold}',
        child: AppMeter(
          value: p.currentStock / capacity,
          color: stockColor,
          height: 8,
        ),
      ),
      AppPanelSection(
        title: l10n.pricingAndVat,
        child: Column(
          children: [
            AppInfoRow(
              icon: Icons.sell_outlined,
              label: l10n.priceHt,
              value: formatDT(p.price),
            ),
            AppInfoRow(
              icon: Icons.shopping_bag_outlined,
              label: l10n.cost,
              value: formatDT(p.cost),
            ),
            AppInfoRow(
              icon: Icons.trending_up,
              label: l10n.marginAmount,
              value:
                  '${formatDT(p.margin)} · ${p.marginPercent.toStringAsFixed(0)}%',
            ),
            AppInfoRow(
              icon: Icons.percent,
              label: l10n.vatRate,
              value: '${p.vatRate.toStringAsFixed(0)} %',
            ),
          ],
        ),
      ),
      if (!widget.compact)
        AppPanelSection(
          title: l10n.generalInfo,
          child: Column(
            children: [
              if (p.barcode != null && p.barcode!.trim().isNotEmpty)
                AppInfoRow(
                  icon: Icons.qr_code,
                  label: l10n.barcode,
                  value: p.barcode!,
                ),
              if (p.supplierName != null)
                AppInfoRow(
                  icon: Icons.local_shipping_outlined,
                  label: l10n.defaultSupplier,
                  value: p.supplierName!,
                ),
              if (p.shelfLocation != null && p.shelfLocation!.trim().isNotEmpty)
                AppInfoRow(
                  icon: Icons.place_outlined,
                  label: l10n.shelfLocation,
                  value: p.shelfLocation!,
                ),
              if (p.description != null && p.description!.trim().isNotEmpty)
                AppInfoRow(
                  icon: Icons.notes_outlined,
                  label: l10n.description,
                  value: p.description!,
                ),
            ],
          ),
        ),
      AppPanelSection(
        title: l10n.stockHistory,
        child: history.isEmpty
            ? Text(l10n.noStockHistory, style: AppTheme.label)
            : Column(
                children: [
                  for (final h in history)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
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
                                  h.warehouseName ?? '—',
                                  style: AppTheme.body,
                                ),
                                Text(
                                  formatDate(h.createdAt),
                                  style: AppTheme.label,
                                ),
                                if (h.note != null && h.note!.trim().isNotEmpty)
                                  Text(
                                    movementNote(
                                      h.note!,
                                      sale: l10n.movementFromSale,
                                      purchase: l10n.movementFromPurchase,
                                    ),
                                    style: AppTheme.label,
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            '${h.isIncoming ? '+' : '−'}${h.quantity}',
                            style: AppTheme.font(
                              size: 14,
                              weight: FontWeight.w700,
                              tabularFigures: true,
                              color: AppColors.textOn(
                                h.isIncoming
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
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
