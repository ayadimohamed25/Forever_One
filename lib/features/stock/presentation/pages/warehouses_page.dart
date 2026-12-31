import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../domain/entities/warehouse_entity.dart';
import '../../domain/repositories/warehouse_repository.dart';
import '../providers/warehouse_provider.dart';
import 'warehouse_form_page.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../shared/widgets/app_data_table.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/router/screen_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class WarehousesPage extends ConsumerStatefulWidget {
  const WarehousesPage({super.key});

  @override
  ConsumerState<WarehousesPage> createState() => _WarehousesPageState();
}

class _WarehousesPageState extends ConsumerState<WarehousesPage> {
  final _fabCompact = ValueNotifier<bool>(false);
  final searchController = TextEditingController();
  bool searchVisible = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(warehouseListProvider.notifier).load());
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    AppSnack.show(context, message, error: isError);
  }

  Future<void> _openForm(
    AppLocalizations l10n, {
    WarehouseEntity? existing,
  }) async {
    final input = await openScreen<WarehouseInput>(
      context,
      existing == null ? '/warehouses/new' : '/warehouses/${existing.id}/edit',
      (_) => WarehouseFormPage(existing: existing),
    );
    if (input == null) return;

    if (existing == null) {
      await ref.read(warehouseListProvider.notifier).add(input);
    } else {
      await ref.read(warehouseListProvider.notifier).update(existing.id, input);
      if (mounted) _showSnack(l10n.warehouseUpdated);
    }
  }

  Future<void> _delete(WarehouseEntity w, AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle(w.name)),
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

    final error = await ref.read(warehouseListProvider.notifier).remove(w.id);
    if (!mounted) return;

    if (error == null) {
      _showSnack(l10n.warehouseDeleted);
    } else if (error == 'WAREHOUSE_IN_USE') {
      _showSnack(l10n.warehouseInUse, isError: true);
    } else {
      _showSnack(errorText(error, l10n), isError: true);
    }
  }

  // Order: name, information, amounts, Status, ⋮.
  List<AppTableColumn<WarehouseEntity>> _columns(
    AppLocalizations l10n, {
    bool web = false,
  }) => [
    AppTableColumn(
      label: l10n.warehouse,
      sortValue: (w) => w.name.toLowerCase(),
      cell: (w) => Builder(
        builder: (context) {
          if (!AppTableWidth.isPhone(context)) {
            return AppCellText(
              w.name,
              strong: true,
              maxLines: 2,
              sub: web ? null : w.location,
            );
          }
          // Phones (Stitch "Warehouses"): name, place, then the manager.
          final grey = AppTheme.font(size: 15, color: AppColors.textSecondary);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                w.name,
                maxLines: 2,
                style: AppTheme.font(size: 17, weight: FontWeight.w600),
              ),
              if ((w.location ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(w.location!, maxLines: 1, style: grey),
              ],
              if ((w.managerName ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  '${l10n.manager} · ${w.managerName}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: grey,
                ),
              ],
            ],
          );
        },
      ),
    ),
    if (web)
      AppTableColumn(
        label: l10n.location,
        showFrom: web ? 640 : 0,
        measure: (w) => w.location ?? '—',
        sortValue: (w) => (w.location ?? '').toLowerCase(),
        cell: (w) =>
            AppCellText(w.location ?? '—', color: AppColors.textSecondary),
      ),
    AppTableColumn(
      label: l10n.manager,
      showFrom: 760,
      measure: (w) => w.managerName ?? '—',
      sortValue: (w) => (w.managerName ?? '').toLowerCase(),
      cell: (w) =>
          AppCellText(w.managerName ?? '—', color: AppColors.textSecondary),
    ),
    AppTableColumn(
      label: l10n.colProducts,
      numeric: true,
      showFrom: 480,
      measure: (w) => '${w.productCount}',
      sortValue: (w) => w.productCount,
      cell: (w) => AppCellText('${w.productCount}', numeric: true),
    ),
    AppTableColumn(
      label: l10n.stockValue,
      numeric: true,
      measure: (w) => formatDT(w.stockValue),
      sortValue: (w) => w.stockValue,
      // Phones: the value, then "17 products" under it (the status pill
      // stacks below).
      cell: (w) => Builder(
        builder: (context) => !AppTableWidth.isPhone(context)
            ? AppCellText(formatDT(w.stockValue), numeric: true)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppCellText(formatDT(w.stockValue), numeric: true),
                  const SizedBox(height: 2),
                  Text(
                    l10n.productsCount(w.productCount),
                    maxLines: 1,
                    style: AppTheme.font(
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
    ),
    AppTableColumn(
      label: l10n.status,
      chip: true,
      measure: (w) => w.isActive ? l10n.active : l10n.inactive,
      sortValue: (w) => w.isActive ? 0 : 1,
      cell: (w) =>
          AppStatusPill(w.isActive ? AppStatus.active : AppStatus.inactive),
    ),
  ];

  Widget _rowMenu(WarehouseEntity w, AppLocalizations l10n) => AppRowMenu(
    actions: [
      AppMenuAction(
        label: l10n.edit,
        icon: Icons.edit_outlined,
        onTap: () => _openForm(l10n, existing: w),
      ),
      AppMenuAction(
        label: l10n.delete,
        icon: Icons.delete_outline,
        destructive: true,
        onTap: () => _delete(w, l10n),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(warehouseListProvider);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(warehouseListProvider, (previous, next) {
      if (next.error != null) {
        _showSnack(errorText(next.error, l10n), isError: true);
      }
    });

    final subtitle = state.warehouses.isEmpty
        ? null
        // A count, like every other list header (the value is in the table).
        : '${state.warehouses.length} ${l10n.warehouses.toLowerCase()}';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: !isDesktopLayout(context)
          ? AppDetailTopBar(
              backRoute: '/products',
              title: l10n.warehouses,
              subtitle: state.warehouses.isEmpty
                  ? null
                  : l10n.warehousesCount(state.warehouses.length),
            )
          : searchVisible
          ? AppSearchHeader(
              controller: searchController,
              hint: l10n.searchWarehouses,
              onChanged: (v) =>
                  ref.read(warehouseListProvider.notifier).search(v),
              onClose: () {
                setState(() => searchVisible = false);
                searchController.clear();
                ref.read(warehouseListProvider.notifier).clearSearch();
              },
            )
          : AppPageHeader(
              title: l10n.warehouses,
              subtitle: subtitle,
              icon: Icons.warehouse_outlined,
              color: AppColors.stock,
              actions: [
                if (isDesktopLayout(context) && ref.can('manage_warehouses'))
                  AppHeaderAddButton(
                    onPressed: () => _openForm(l10n),
                    label: l10n.newWarehouse,
                  ),
              ],
            ),
      body: state.isLoading && state.warehouses.isEmpty
          ? AppSkeletonList(semanticLabel: l10n.loading)
          : state.error != null && state.warehouses.isEmpty
          ? AppErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.serverUnreachable,
              retryLabel: l10n.retry,
              onRetry: () => ref.read(warehouseListProvider.notifier).load(),
            )
          : state.warehouses.isEmpty
          ? AppEmptyState(
              icon: state.hasSearched
                  ? Icons.search_off
                  : Icons.warehouse_outlined,
              title: state.hasSearched ? l10n.noResults : l10n.noWarehouses,
              subtitle: state.hasSearched ? l10n.tryDifferentSearch : '',
              actionLabel: state.hasSearched || !ref.can('manage_warehouses')
                  ? null
                  : l10n.warehouse,
              onAction: () => _openForm(l10n),
            )
          : RefreshIndicator(
              onRefresh: () => ref.read(warehouseListProvider.notifier).load(),
              child: AppDataTable<WarehouseEntity>(
                fabCompact: _fabCompact,
                columns: _columns(l10n, web: isDesktopLayout(context)),
                rows: state.warehouses,
                initialSortColumn: 0,
                phoneLeading: (_) => Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  child: const Icon(
                    Icons.warehouse_outlined,
                    color: AppColors.primary,
                    size: 26,
                  ),
                ),
                onRowTap: (w) => _openForm(l10n, existing: w),
                rowMenu: ref.can('manage_warehouses')
                    ? (w) => _rowMenu(w, l10n)
                    : null,
                searchText: (w) =>
                    '${w.name} ${w.code ?? ''} ${w.location ?? ''} ${w.managerName ?? ''}',
                searchHint: l10n.searchWarehouses,
                tabs: AppTableFilter(
                  label: l10n.status,
                  options: [
                    AppFilterOption(l10n.filterAll),
                    AppFilterOption(l10n.active, (w) => w.isActive),
                    AppFilterOption(l10n.inactive, (w) => !w.isActive),
                  ],
                ),
                onAdd: isDesktopLayout(context) || !ref.can('manage_warehouses')
                    ? null
                    : () => _openForm(l10n),
                addLabel: l10n.warehouse,
              ),
            ),
      floatingActionButton: ref.can('manage_warehouses')
          ? AppAddFab(
              compact: _fabCompact,
              onPressed: () => _openForm(l10n),
              label: l10n.newWarehouse,
            )
          : null,
    );
  }
}
