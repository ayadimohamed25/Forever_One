import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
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
import '../../../../core/router/screen_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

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
  'return' => AppBadge(label: l10n.movementReturn, tone: BadgeTone.success),
  'out' => AppBadge(label: l10n.stockOut, tone: BadgeTone.danger),
  'transfer' => AppBadge(label: l10n.transfer, tone: BadgeTone.info),
  _ => AppBadge(label: l10n.correction, tone: BadgeTone.warning),
};

/// Where a movement comes from, in words: a sale, a purchase, "Transfer to
/// Sakiet Ezzit", "Correction · Stock count", or the note as typed.
String movementOrigin(
  AppLocalizations l10n, {
  required String type,
  String? note,
  String? kind,
  String? otherWarehouse,
}) {
  final text = (note ?? '').trim();
  final reason = [if (text.isNotEmpty) text];
  return switch (kind) {
    'transfer' => [
      type == 'out'
          ? l10n.transferTo(otherWarehouse ?? '—')
          : l10n.transferFrom(otherWarehouse ?? '—'),
      ...reason,
    ].join(' · '),
    'correction' => [l10n.correction, ...reason].join(' · '),
    _ => movementNote(
      text,
      sale: l10n.movementFromSale,
      purchase: l10n.movementFromPurchase,
      returned: l10n.movementReturnNote,
    ),
  };
}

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
    await openScreen(
      context,
      '/products/${p.id}/movement',
      (_) => StockMovementPage(initialProductId: p.id),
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

  Widget _buttons(ProductEntity p, AppLocalizations l10n, {bool fill = false}) {
    final edit = OutlinedButton(
      onPressed: () => _edit(p),
      child: Text(l10n.edit),
    );
    final move = FilledButton(
      onPressed: () => _movement(p),
      child: Text(
        l10n.recordMovement,
        maxLines: isDesktopLayout(context) ? 2 : 1,
        textAlign: TextAlign.center,
      ),
    );
    // Each button only for the role that may use it (edit: products;
    // movement: stock). A role that may do neither sees no buttons.
    final buttons = [
      if (ref.can('manage_products')) edit,
      if (ref.can('manage_stock')) move,
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          fill ? Expanded(child: buttons[i]) : buttons[i],
        ],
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
            onPressed: () => openScreen(
              context,
              '/products/${p.id}',
              (_) => ProductDetailPage(productId: p.id),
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
      WebInfoRows([
        (l10n.priceTtc, formatDT(p.priceTtc)),
        if (ref.can('view_suppliers'))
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
    Widget pair(Widget a, Widget b, {double? second}) =>
        WebPair(a, b, rightWidth: second);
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
            child: WebInfoRows([
              if (clean(p.sku) != null) (l10n.productCode, p.sku!.trim()),
              if (clean(p.barcode) != null) (l10n.barcode, p.barcode!.trim()),
              (l10n.category, p.categoryName ?? l10n.noCategory),
              if (clean(p.supplierName) != null && ref.can('view_suppliers'))
                (l10n.defaultSupplier, p.supplierName!),
              (l10n.unit, p.unit),
              if (clean(p.purchaseUnit) != null && ref.can('manage_products'))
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
            child: WebInfoRows([
              (l10n.priceHt, formatDT(p.price)),
              // Cost and margin: for the roles that manage products.
              if (ref.can('manage_products')) (l10n.cost, formatDT(p.cost)),
              (l10n.vatRate, '${p.vatRate.toStringAsFixed(0)}%'),
              (l10n.priceTtc, formatDT(p.priceTtc)),
              if (ref.can('manage_products'))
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
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body,
                        ),
                        Text(
                          switch (movementOrigin(
                            l10n,
                            type: h.type,
                            note: h.note,
                            kind: h.kind,
                            otherWarehouse: h.otherWarehouse,
                          )) {
                            '' => '—',
                            final o => o,
                          },
                          maxLines: 2,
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
          if (clean(p.supplierName) != null && ref.can('view_suppliers'))
            (l10n.defaultSupplier, p.supplierName!, false),
          (l10n.unit, p.unit, false),
          if (clean(p.purchaseUnit) != null && ref.can('manage_products'))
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
          if (ref.can('manage_products')) ...[
            (l10n.cost, formatDT(p.cost), false),
            (
              l10n.marginAmount,
              '${formatDT(p.margin)} · ${p.marginPercent.toStringAsFixed(0)}%',
              false,
            ),
          ],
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
      'return' => (l10n.movementReturn, Icons.undo),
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
                if (h.kind != null || (h.note ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    movementOrigin(
                      l10n,
                      type: h.type,
                      note: h.note,
                      kind: h.kind,
                      otherWarehouse: h.otherWarehouse,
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
    return _phone(p, state.history, l10n);
  }
}
