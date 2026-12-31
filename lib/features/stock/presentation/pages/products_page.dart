import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_data_table.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_side_panel.dart';
import '../widgets/product_detail_body.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../domain/entities/product_entity.dart';
import '../providers/product_provider.dart';
import '../widgets/product_form_route.dart';
import 'categories_page.dart';
import 'barcode_scan_page.dart';
import 'product_detail_page.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/router/screen_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final _fabCompact = ValueNotifier<bool>(false);
  final searchController = TextEditingController();
  bool searchVisible = false;

  /// The product open in the side panel (wide screens only).
  String? selectedId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(productListProvider.notifier).load();
      ref.read(categoryListProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    AppSnack.show(context, message, error: isError);
  }

  Future<void> _create() async {
    final input = await openProductForm(context, ref);
    if (input == null) return;
    final saved = await ref.read(productListProvider.notifier).add(input);
    if (mounted && (saved?.sku ?? '').isNotEmpty) {
      _showSnack(
        AppLocalizations.of(context)!.productSavedWithCode(saved!.sku!),
      );
    }
  }

  Future<void> _edit(ProductEntity product, AppLocalizations l10n) async {
    final input = await openProductForm(context, ref, existing: product);
    if (input == null) return;
    await ref.read(productListProvider.notifier).update(product.id, input);
    if (mounted) _showSnack(l10n.productUpdated);
  }

  Future<void> _delete(ProductEntity product, AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle(product.name)),
        content: Text(l10n.deleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final error = await ref
        .read(productListProvider.notifier)
        .remove(product.id);
    if (!mounted) return;

    if (error == null) {
      _showSnack(l10n.productDeleted);
    } else if (error == 'PRODUCT_IN_USE') {
      _showSnack(l10n.productInUse, isError: true);
    } else {
      _showSnack(errorText(error, l10n), isError: true);
    }
  }

  /// Wide: open the side panel. Phone: open the detail page.
  Future<void> _openDetail(ProductEntity product) async {
    if (AppBreakpoints.isDesktopWindow(context)) {
      setState(() => selectedId = product.id);
      return;
    }
    await openScreen(
      context,
      '/products/${product.id}',
      (_) => ProductDetailPage(productId: product.id),
    );
    if (mounted) ref.read(productListProvider.notifier).load();
  }

  /// Barcode button (Stitch "Stock"): scan with the camera, then open the
  /// product whose barcode or SKU is the code (all products, whatever the
  /// category filter).
  Future<void> _scan(AppLocalizations l10n) async {
    final code = await openScreen<String>(
      context,
      '/products/barcode',
      (_) => const BarcodeScanPage(),
    );
    if (code == null || !mounted) return;
    final result = await ref
        .read(productRepositoryProvider)
        .getProducts(search: code, activeOnly: false);
    if (!mounted) return;
    final found = result.fold<ProductEntity?>((_) => null, (list) {
      for (final p in list) {
        if (p.barcode?.trim() == code || p.sku?.trim() == code) return p;
      }
      return null;
    });
    if (found == null) {
      _showSnack(l10n.noProductForCode(code), isError: true);
      return;
    }
    await _openDetail(found);
  }

  Future<void> _openCategories() async {
    await openScreen(context, '/categories', (_) => const CategoriesPage());
    if (mounted) {
      ref.read(categoryListProvider.notifier).load();
      ref.read(productListProvider.notifier).load();
    }
  }

  double _priceTtc(ProductEntity p) => p.price * (1 + p.vatRate / 100);

  /// Stock figure: red when out, amber when at or below the minimum.
  Color _stockColor(ProductEntity p) => p.currentStock <= 0
      ? AppColors.dangerText
      : p.isLowStock
      ? AppColors.warningText
      : AppColors.textPrimary;

  Color? _categoryColor(ProductEntity p) => productCategoryColor(p);

  AppStatus _status(ProductEntity p) => p.currentStock <= 0
      ? AppStatus.outOfStock
      : p.isLowStock
      ? AppStatus.lowStock
      : AppStatus.inStock;

  String _stockText(ProductEntity p, AppLocalizations l10n) =>
      p.currentStock <= 0
      ? l10n.statusOutOfStock
      : l10n.stockLeft('${p.currentStock}');

  String _margin(ProductEntity p) => p.price > 0
      ? '${((p.price - p.cost) / p.price * 100).toStringAsFixed(0)}%'
      : '—';

  // Order: name, information, amounts (there is no status column here; the
  // stock figure carries its own colour).
  List<AppTableColumn<ProductEntity>> _columns(
    AppLocalizations l10n, {
    bool web = false,
  }) => [
    AppTableColumn(
      label: l10n.product,
      sortValue: (p) => p.name.toLowerCase(),
      cell: (p) {
        final dot = _categoryColor(p);
        return Opacity(
          opacity: p.isActive ? 1 : 0.55,
          // Phones hide the price column (no titles there to tell 7 from
          // 12.60): the price joins the category under the name.
          child: Builder(
            builder: (context) {
              // The web table keeps its own cells, however narrow.
              if (AppTableWidth.of(context) >= 600 ||
                  isDesktopLayout(context)) {
                return AppCellText(
                  p.name,
                  strong: true,
                  maxLines: 2,
                  sub: p.categoryName ?? l10n.noCategory,
                  subLeading: dot == null ? null : AppColorDot(dot),
                );
              }
              // Phones (Stitch "Stock"): the name, then the category and the
              // price incl. VAT in bold.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    keepUnitsTogether(p.name),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.font(size: 17, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${p.categoryName ?? l10n.noCategory}  •  ',
                          style: AppTheme.font(
                            size: 15,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TextSpan(
                          text: formatDT(_priceTtc(p)),
                          style: AppTheme.font(
                            size: 17,
                            weight: FontWeight.w700,
                            tabularFigures: true,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            },
          ),
        );
      },
    ),
    // The default supplier is for the roles that see suppliers.
    if (ref.can('view_suppliers'))
      AppTableColumn(
        label: l10n.supplier,
        // Beside the detail panel it gives way, so product names are not cut
        // (the panel shows the supplier).
        showFrom: web ? 800 : 760,
        maxWidth: 200,
        measure: (p) => p.supplierName ?? '—',
        sortValue: (p) => (p.supplierName ?? '').toLowerCase(),
        cell: (p) => AppCellText(p.supplierName ?? '—'),
      ),
    AppTableColumn(
      label: l10n.stock,
      numeric: true,
      measure: (p) => '${p.currentStock}',
      phoneMeasure: (p) =>
          '${_status(p).label(l10n)}\n'
          '${l10n.stockLeft('${p.currentStock < 0 ? 0 : p.currentStock}')}',
      sortValue: (p) => p.currentStock,
      cell: (p) => Builder(
        builder: (context) {
          final phone =
              AppTableWidth.of(context) < 600 && !isDesktopLayout(context);
          final text = Text(
            phone ? _stockText(p, l10n) : '${p.currentStock}',
            maxLines: 1,
            style: AppTheme.font(
              size: 14,
              weight: p.isLowStock || p.currentStock <= 0
                  ? FontWeight.w600
                  : FontWeight.w400,
              color: _stockColor(p),
              tabularFigures: true,
            ),
          );
          if (!phone) return text;
          // Phones (Stitch "Stock"): the status pill over "7 left".
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppStatusPill(_status(p)),
              const SizedBox(height: 6),
              Text(
                l10n.stockLeft('${p.currentStock < 0 ? 0 : p.currentStock}'),
                maxLines: 1,
                style: AppTheme.font(
                  size: 15,
                  weight: FontWeight.w500,
                  tabularFigures: true,
                  color: p.currentStock <= 0 || p.isLowStock
                      ? _stockColor(p)
                      : AppColors.textSecondary,
                ),
              ),
            ],
          );
        },
      ),
    ),
    AppTableColumn(
      label: l10n.colVat,
      numeric: true,
      showFrom: web && AppBreakpoints.isNarrowWeb(context) ? 760 : 600,
      measure: (p) => '${p.vatRate.toStringAsFixed(0)}%',
      sortValue: (p) => p.vatRate,
      cell: (p) =>
          AppCellText('${p.vatRate.toStringAsFixed(0)}%', numeric: true),
    ),
    if (ref.can('manage_products'))
      AppTableColumn(
        label: l10n.colMargin,
        numeric: true,
        showFrom: 900,
        measure: _margin,
        sortValue: (p) => p.price > 0 ? (p.price - p.cost) / p.price : 0,
        cell: (p) => AppCellText(_margin(p), numeric: true),
      ),
    AppTableColumn(
      label: l10n.colPriceInclVat,
      shortLabel: l10n.price,
      numeric: true,
      showFrom: 600,
      measure: (p) => formatDT(_priceTtc(p)),
      sortValue: (p) => _priceTtc(p),
      cell: (p) => AppCellText(formatDT(_priceTtc(p)), numeric: true),
    ),
    if (web)
      AppTableColumn(
        label: l10n.status,
        chip: true,
        measure: (p) => _status(p).label(l10n),
        sortValue: (p) => _status(p).index,
        cell: (p) => AppStatusPill(_status(p)),
      ),
  ];

  Widget _rowMenu(ProductEntity p, AppLocalizations l10n) => AppRowMenu(
    actions: [
      AppMenuAction(
        label: l10n.edit,
        icon: Icons.edit_outlined,
        onTap: () => _edit(p, l10n),
      ),
      AppMenuAction(
        label: l10n.delete,
        icon: Icons.delete_outline,
        destructive: true,
        onTap: () => _delete(p, l10n),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productListProvider);
    final categories = ref.watch(categoryListProvider).categories;
    final l10n = AppLocalizations.of(context)!;

    ref.listen(productListProvider, (previous, next) {
      if (next.error != null) {
        _showSnack(errorText(next.error, l10n), isError: true);
      }
    });

    // Just the count: the strip and tabs split low stock and out of stock,
    // so a combined "4 low stock alerts" here contradicted them.
    final subtitle = state.products.isEmpty
        ? null
        : l10n.productCount(state.products.length);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: !isDesktopLayout(context)
          ? const AppMainTopBar()
          : searchVisible
          ? AppSearchHeader(
              controller: searchController,
              hint: l10n.searchProducts,
              onChanged: (v) =>
                  ref.read(productListProvider.notifier).search(v),
              onClose: () {
                setState(() => searchVisible = false);
                searchController.clear();
                ref.read(productListProvider.notifier).clearSearch();
              },
            )
          : AppPageHeader(
              title: isDesktopLayout(context) ? l10n.stock : l10n.products,
              subtitle: subtitle,
              icon: Icons.inventory_2_outlined,
              color: AppColors.stock,
              // The web sidebar has Categories; the page's action is New.
              actions: [
                if (isDesktopLayout(context) && ref.can('manage_products'))
                  AppHeaderAddButton(onPressed: _create, label: l10n.newProduct)
                else if (isDesktopLayout(context))
                  const SizedBox.shrink()
                else
                  AppHeaderAction(
                    icon: Icons.category_outlined,
                    tooltip: l10n.categories,
                    onTap: _openCategories,
                  ),
              ],
            ),
      body: Column(
        children: [
          Expanded(
            child: state.isLoading && state.products.isEmpty
                ? AppSkeletonList(semanticLabel: l10n.loading)
                : state.error != null && state.products.isEmpty
                ? AppErrorState(
                    title: l10n.loadFailedTitle,
                    message: l10n.serverUnreachable,
                    retryLabel: l10n.retry,
                    onRetry: () =>
                        ref.read(productListProvider.notifier).load(),
                  )
                : state.products.isEmpty
                ? AppEmptyState(
                    icon: state.hasSearched
                        ? Icons.search_off
                        : Icons.inventory_2_outlined,
                    title: state.hasSearched ? l10n.noResults : l10n.noProducts,
                    subtitle: state.hasSearched ? l10n.tryDifferentSearch : '',
                    actionLabel:
                        state.hasSearched || !ref.can('manage_products')
                        ? null
                        : l10n.product,
                    onAction: _create,
                  )
                : RefreshIndicator(
                    onRefresh: () =>
                        ref.read(productListProvider.notifier).load(),
                    child: AppDataTable<ProductEntity>(
                      fabCompact: _fabCompact,
                      // Category chips scroll with the list, under the
                      // search field (phones) and above the figures.
                      header: [
                        if (categories.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: AppFilterChips<String>(
                              padding: EdgeInsets.zero,
                              options: [
                                AppChipOption(
                                  value: '',
                                  label: l10n.allCategories,
                                ),
                                for (final c in categories)
                                  AppChipOption(value: c.id, label: c.name),
                              ],
                              selected: state.categoryFilter ?? '',
                              onSelected: (id) => ref
                                  .read(productListProvider.notifier)
                                  .filterByCategory(id.isEmpty ? null : id),
                            ),
                          ),
                      ],
                      columns: _columns(l10n, web: isDesktopLayout(context)),
                      rows: state.products,
                      phoneTitle: l10n.stock,
                      phoneCount: l10n.productsCount(state.products.length),
                      phoneTabChips: false,
                      // Most urgent first (Stitch): out of stock, low, then
                      // the rest by quantity.
                      initialSortColumn: ref.can('view_suppliers') ? 2 : 1,
                      onRowTap: _openDetail,
                      rowMenu: ref.can('manage_products')
                          ? (p) => _rowMenu(p, l10n)
                          : null,
                      searchText: (p) =>
                          '${p.name} ${p.sku ?? ''} ${p.barcode ?? ''} ${p.supplierName ?? ''}',
                      searchHint: l10n.searchByNameOrCode,
                      onScan: () => _scan(l10n),
                      tabs: AppTableFilter(
                        label: l10n.stock,
                        options: [
                          AppFilterOption(l10n.filterAll),
                          AppFilterOption(
                            l10n.statusLowStock,
                            (p) => p.currentStock > 0 && p.isLowStock,
                          ),
                          AppFilterOption(
                            l10n.statusOutOfStock,
                            (p) => p.currentStock <= 0,
                          ),
                          AppFilterOption(l10n.inactive, (p) => !p.isActive),
                        ],
                      ),
                      summary: [
                        AppTableStat(
                          label: l10n.products,
                          value: '${state.products.length}',
                          tab: 0,
                        ),
                        if (ref.can('manage_products'))
                          AppTableStat(
                            label: l10n.stockValue,
                            value: formatDT(
                              state.products.fold<double>(
                                0,
                                (t, p) =>
                                    t +
                                    (p.currentStock > 0
                                        ? p.currentStock * p.cost
                                        : 0),
                              ),
                            ),
                          ),
                        AppTableStat(
                          label: l10n.statusLowStock,
                          value:
                              '${state.products.where((p) => p.currentStock > 0 && p.isLowStock).length}',
                          tone: AppStatusTone.warning,
                          tab: 1,
                        ),
                        AppTableStat(
                          label: l10n.statusOutOfStock,
                          value:
                              '${state.products.where((p) => p.currentStock <= 0).length}',
                          tone: AppStatusTone.danger,
                          tab: 2,
                        ),
                      ],
                      isSelected: (p) => p.id == selectedId,
                      onSelectionHidden: () =>
                          setState(() => selectedId = null),
                      detailPanel: selectedId == null
                          ? null
                          : AppSidePanel(
                              closeLabel: l10n.close,
                              onClose: () => setState(() => selectedId = null),
                              child: ProductDetailBody(
                                productId: selectedId!,
                                compact: true,
                                onChanged: () => ref
                                    .read(productListProvider.notifier)
                                    .load(),
                              ),
                            ),
                      onAdd:
                          isDesktopLayout(context) ||
                              !ref.can('manage_products')
                          ? null
                          : _create,
                      addLabel: l10n.product,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: ref.can('manage_products')
          ? AppAddFab(
              compact: _fabCompact,
              onPressed: _create,
              label: l10n.newProduct,
            )
          : null,
    );
  }
}
