import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_data_table.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../customers/domain/entities/customer_score_entity.dart';
import '../../../customers/presentation/pages/customer_detail_page.dart';
import '../../../stock/domain/entities/dormant_product_entity.dart';
import '../../../stock/domain/entities/stock_forecast_entity.dart';
import '../../../stock/presentation/pages/product_detail_page.dart';
import '../providers/prediction_provider.dart';
import '../../../../core/router/screen_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class InsightsPage extends ConsumerStatefulWidget {
  const InsightsPage({super.key});

  @override
  ConsumerState<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends ConsumerState<InsightsPage> {
  /// Phones: the tab chosen with the chips (0 stock, 1 dormant, 2 follow-ups).
  int phoneTab = 0;

  bool get _phone => !isDesktopLayout(context);

  /// The follow-ups list is customer data: only for roles that see customers.
  bool get _followUps => ref.can('view_customers');
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(predictionProvider.notifier).loadAll(customers: _followUps));
  }

  void _openProduct(String id) {
    openScreen(
      context,
      '/products/$id',
      (_) => ProductDetailPage(productId: id),
    );
  }

  void _openCustomer(String id) {
    openScreen(
      context,
      '/customers/$id',
      (_) => CustomerDetailPage(customerId: id),
    );
  }

  /// The follow-up reason, phrased from ARB strings in the app language.
  String _reason(CustomerScoreEntity c, AppLocalizations l10n) {
    final parts = <String>[];
    if (c.balance > 0.009) parts.add(l10n.reasonOwes(formatDT(c.balance)));
    if (c.neverPurchased) {
      parts.add(l10n.reasonNeverPurchased);
    } else if ((c.daysSincePurchase ?? 0) > 30) {
      parts.add(l10n.reasonNoPurchase(c.daysSincePurchase!));
    }
    if (c.overCreditLimit) parts.add(l10n.creditLimitExceeded);
    return parts.isEmpty ? l10n.reasonUpToDate : parts.join(' · ');
  }

  /// The page subtitle ("1 out of stock") is about stock: only the Stock tab
  /// shows it. [build] gets whether the Stock tab is the one open.
  PreferredSizeWidget _byTab(
    Size size,
    PreferredSizeWidget Function(bool onStock) build,
  ) => PreferredSize(
    preferredSize: size,
    child: Builder(
      builder: (context) {
        final tabs = DefaultTabController.of(context);
        return ListenableBuilder(
          listenable: tabs,
          builder: (_, _) => build(tabs.index == 0),
        );
      },
    ),
  );

  PreferredSizeWidget _header(
    PredictionState state,
    AppLocalizations l10n, {
    bool onStock = true,
  }) {
    final outOfStock = state.stockForecast
        .where((f) => f.currentStock <= 0)
        .length;

    return PreferredSize(
      preferredSize: const Size.fromHeight(64 + 48),
      child: Column(
        children: [
          AppPageHeader(
            title: l10n.insightsAndForecasts,
            subtitle: onStock && outOfStock > 0
                ? l10n.alertsOutOfStock(outOfStock)
                : null,
            icon: Icons.insights_outlined,
            color: AppColors.primary,
            actions: [
              AppHeaderAction(
                icon: Icons.refresh,
                tooltip: l10n.refresh,
                onTap: () => ref.read(predictionProvider.notifier).loadAll(customers: _followUps),
              ),
            ],
          ),
          // Plain underline tabs on white, like the rest of the app.
          Container(
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            // Tabs side by side on the left, aligned with the table below.
            child: AppContentFrame(
              maxWidth: 1280,
              child: Padding(
                padding: EdgeInsets.only(
                  left: isDesktopLayout(context)
                      // The label's own 16px makes up the content's 24.
                      ? 8
                      : 0,
                  right: isDesktopLayout(context) ? 24 : 0,
                ),
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  dividerColor: Colors.transparent,
                  tabs: [
                    Tab(text: l10n.stock),
                    Tab(text: l10n.dormant),
                    if (_followUps) Tab(text: l10n.followUps),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(predictionProvider);
    final l10n = AppLocalizations.of(context)!;
    Future<void> reload() => ref.read(predictionProvider.notifier).loadAll(customers: _followUps);

    if (_phone) return _phoneScaffold(state, l10n, reload);

    final desktop = isDesktopLayout(context);
    return DefaultTabController(
      length: _followUps ? 3 : 2,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: desktop
            ? _byTab(
                const Size.fromHeight(92),
                (onStock) => _webHeader(state, l10n, onStock: onStock),
              )
            : _byTab(
                const Size.fromHeight(64 + 48),
                (onStock) => _header(state, l10n, onStock: onStock),
              ),
        body: _withTabs(
          desktop,
          l10n,
          state.isLoading
              ? AppSkeletonList(semanticLabel: l10n.loading)
              : state.error != null &&
                    state.stockForecast.isEmpty &&
                    state.dormantProducts.isEmpty &&
                    state.customerScores.isEmpty
              ? AppErrorState(
                  title: l10n.loadFailedTitle,
                  message: l10n.serverUnreachable,
                  retryLabel: l10n.retry,
                  onRetry: reload,
                )
              : TabBarView(
                  children: [
                    RefreshIndicator(
                      onRefresh: reload,
                      child: _stockTab(state.stockForecast, l10n),
                    ),
                    RefreshIndicator(
                      onRefresh: reload,
                      child: _dormantTab(state.dormantProducts, l10n),
                    ),
                    if (_followUps)
                    RefreshIndicator(
                      onRefresh: reload,
                      child: _followUpTab(state.customerScores, l10n),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  PreferredSizeWidget _webHeader(
    PredictionState state,
    AppLocalizations l10n, {
    bool onStock = true,
  }) {
    final outOfStock = state.stockForecast
        .where((f) => f.currentStock <= 0)
        .length;
    return AppPageHeader(
      title: l10n.insightsAndForecasts,
      subtitle: onStock && outOfStock > 0
          ? l10n.alertsOutOfStock(outOfStock)
          : null,
      icon: Icons.insights_outlined,
      color: AppColors.primary,
      actions: [
        AppHeaderAction(
          icon: Icons.refresh,
          tooltip: l10n.refresh,
          onTap: () => ref.read(predictionProvider.notifier).loadAll(customers: _followUps),
        ),
      ],
    );
  }

  /// Web: the tabs sit on the page, above the table, in the table's own
  /// frame (same width, centred, same left edge).
  Widget _withTabs(bool desktop, AppLocalizations l10n, Widget body) => !desktop
      ? body
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppContentFrame(
              maxWidth: 1280,
              child: Container(
                margin: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                alignment: Alignment.centerLeft,
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  dividerColor: Colors.transparent,
                  // No padding before the first label: it starts on the edge.
                  labelPadding: const EdgeInsets.only(right: 32),
                  tabs: [
                    Tab(text: l10n.stock),
                    Tab(text: l10n.dormant),
                    if (_followUps) Tab(text: l10n.followUps),
                  ],
                ),
              ),
            ),
            Expanded(child: body),
          ],
        );

  Widget _phoneScaffold(
    PredictionState state,
    AppLocalizations l10n,
    Future<void> Function() reload,
  ) {
    final outOfStock = state.stockForecast
        .where((f) => f.currentStock <= 0)
        .length;
    final failed =
        state.error != null &&
        state.stockForecast.isEmpty &&
        state.dormantProducts.isEmpty &&
        state.customerScores.isEmpty;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(
        title: l10n.insightsAndForecasts,
        subtitle: phoneTab == 0 && outOfStock > 0
            ? l10n.alertsOutOfStock(outOfStock)
            : null,
      ),
      body: state.isLoading
          ? AppSkeletonList(semanticLabel: l10n.loading)
          : failed
          ? AppErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.serverUnreachable,
              retryLabel: l10n.retry,
              onRetry: reload,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                AppFilterChips<int>(
                  options: [
                    AppChipOption(value: 0, label: l10n.stock),
                    AppChipOption(value: 1, label: l10n.dormant),
                    if (_followUps)
                      AppChipOption(value: 2, label: l10n.followUps),
                  ],
                  selected: phoneTab,
                  onSelected: (t) => setState(() => phoneTab = t),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: reload,
                    child: switch (phoneTab) {
                      0 => _stockCards(state.stockForecast, l10n),
                      1 => _dormantTab(state.dormantProducts, l10n),
                      _ when _followUps =>
                        _followUpTab(state.customerScores, l10n),
                      _ => _stockCards(state.stockForecast, l10n),
                    },
                  ),
                ),
              ],
            ),
    );
  }

  int _rank(StockForecastEntity f) => f.currentStock <= 0
      ? 2
      : (f.urgency != 'ok' || f.currentStock <= f.minThreshold)
      ? 1
      : 0;

  /// Stitch "Insights": name and status, coverage, then stock / min /
  /// to order as small grey chips. Most urgent first.
  Widget _stockCards(List<StockForecastEntity> items, AppLocalizations l10n) {
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.inventory_2_outlined,
        title: l10n.noStockData,
        subtitle: l10n.addProductsForForecasts,
      );
    }
    final sorted = [...items]
      ..sort((a, b) {
        final r = _rank(b).compareTo(_rank(a));
        if (r != 0) return r;
        return (a.daysOfCoverage ?? 1 << 30).compareTo(
          b.daysOfCoverage ?? 1 << 30,
        );
      });
    Widget chip(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Text(
        text,
        style: AppTheme.font(
          size: 15,
          color: AppColors.textPrimary,
          tabularFigures: true,
        ),
      ),
    );
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        8,
        AppSpacing.page,
        24,
      ),
      itemCount: sorted.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final f = sorted[i];
        final status = switch (_rank(f)) {
          2 => AppStatusPill(AppStatus.outOfStock),
          1 =>
            f.currentStock <= f.minThreshold
                ? const AppStatusPill(AppStatus.lowStock)
                : AppPillBox(
                    label: l10n.statusReorderSoon,
                    tone: AppStatusTone.warning,
                  ),
          _ => const AppStatusPill(AppStatus.inStock),
        };
        return AppPressable(
          onTap: () => _openProduct(f.productId),
          semanticLabel: f.name,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.sheet),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        f.name,
                        style: AppTheme.font(size: 17, weight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    status,
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  f.daysOfCoverage != null
                      ? l10n.daysOfCoverage(
                          f.daysOfCoverage!,
                          f.dailySalesRate.toStringAsFixed(2),
                        )
                      : l10n.noRecentSales,
                  style: AppTheme.font(
                    size: 15,
                    color: AppColors.textSecondary,
                    tabularFigures: true,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    chip(l10n.chipStock(f.currentStock)),
                    chip(l10n.chipMin(f.minThreshold)),
                    if (f.daysOfCoverage != null)
                      chip(
                        l10n.chipToOrder(
                          f.suggestedOrder > 0 ? '+${f.suggestedOrder}' : '—',
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ═════════ Stock ═════════

  Widget _stockTab(List<StockForecastEntity> items, AppLocalizations l10n) {
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.inventory_2_outlined,
        title: l10n.noStockData,
        subtitle: l10n.addProductsForForecasts,
      );
    }
    int rank(StockForecastEntity f) => f.currentStock <= 0
        ? 2
        : (f.urgency != 'ok' || f.currentStock <= f.minThreshold)
        ? 1
        : 0;
    // Rank 1 splits in two so the label never contradicts the numbers:
    // at or below the minimum is "Low stock"; above it, but with short
    // coverage, it is "Reorder soon".
    String stockLabel(StockForecastEntity f) => switch (rank(f)) {
      2 => l10n.statusOutOfStock,
      1 =>
        f.currentStock <= f.minThreshold
            ? l10n.statusLowStock
            : l10n.statusReorderSoon,
      _ => l10n.statusInStock,
    };

    final web = isDesktopLayout(context);
    return AppDataTable<StockForecastEntity>(
      bottomPadding: 24,
      rows: items,
      initialSortColumn: web ? 6 : 4,
      initialAscending: false,
      onRowTap: (f) => _openProduct(f.productId),
      searchText: web ? (f) => f.name : null,
      searchHint: web ? l10n.searchProducts : null,
      columns: [
        AppTableColumn(
          label: l10n.product,
          sortValue: (f) => f.name.toLowerCase(),
          cell: (f) => AppCellText(
            f.name,
            strong: true,
            maxLines: 2,
            sub: web
                ? null
                : f.daysOfCoverage != null
                ? l10n.daysOfCoverage(
                    f.daysOfCoverage!,
                    f.dailySalesRate.toStringAsFixed(2),
                  )
                : l10n.noRecentSales,
          ),
        ),
        // Web (Stitch): coverage and the daily rate in their own columns.
        if (web) ...[
          AppTableColumn(
            label: l10n.colCoverage,
            numeric: true,
            showFrom: 760,
            measure: (f) => '${f.daysOfCoverage ?? '—'}',
            sortValue: (f) => f.daysOfCoverage ?? 1 << 30,
            cell: (f) =>
                AppCellText('${f.daysOfCoverage ?? '—'}', numeric: true),
          ),
          AppTableColumn(
            label: l10n.colDailySales,
            numeric: true,
            showFrom: 820,
            measure: (f) =>
                l10n.perDayRate(f.dailySalesRate.toStringAsFixed(2)),
            sortValue: (f) => f.dailySalesRate,
            cell: (f) => AppCellText(
              l10n.perDayRate(f.dailySalesRate.toStringAsFixed(2)),
              numeric: true,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        AppTableColumn(
          label: l10n.stock,
          numeric: true,
          measure: (f) => '${f.currentStock}',
          sortValue: (f) => f.currentStock,
          cell: (f) => AppCellText(
            '${f.currentStock}',
            numeric: true,
            color: f.currentStock <= 0
                ? AppColors.dangerText
                : f.currentStock <= f.minThreshold
                ? AppColors.warningText
                : AppColors.textPrimary,
          ),
        ),
        AppTableColumn(
          label: l10n.minimum,
          numeric: true,
          measure: (f) => '${f.minThreshold}',
          showFrom: 600,
          sortValue: (f) => f.minThreshold,
          cell: (f) => AppCellText(
            '${f.minThreshold}',
            numeric: true,
            color: AppColors.textSecondary,
          ),
        ),
        AppTableColumn(
          label: l10n.suggestedOrder,
          numeric: true,
          measure: (f) => f.suggestedOrder > 0 ? '+${f.suggestedOrder}' : '—',
          showFrom: 600,
          sortValue: (f) => f.suggestedOrder,
          cell: (f) => AppCellText(
            f.suggestedOrder > 0 ? '+${f.suggestedOrder}' : '—',
            numeric: true,
            color: f.suggestedOrder > 0
                ? AppColors.primary
                : AppColors.textSecondary,
          ),
        ),
        AppTableColumn(
          label: l10n.status,
          chip: true,
          measure: stockLabel,
          sortValue: rank,
          cell: (f) => AppPillBox(
            label: stockLabel(f),
            tone: switch (rank(f)) {
              2 => AppStatusTone.danger,
              1 => AppStatusTone.warning,
              _ => AppStatusTone.success,
            },
          ),
        ),
      ],
    );
  }

  // ═════════ Dormant ═════════

  Widget _dormantTab(List<DormantProductEntity> items, AppLocalizations l10n) {
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.check_circle_outline,
        title: l10n.noDormantProducts,
        subtitle: l10n.allProductsSelling,
      );
    }
    return AppDataTable<DormantProductEntity>(
      bottomPadding: 24,
      rows: items,
      initialSortColumn: 1,
      initialAscending: false,
      onRowTap: (d) => _openProduct(d.id),
      columns: [
        AppTableColumn(
          label: l10n.product,
          sortValue: (d) => d.name.toLowerCase(),
          // Phones: the last sale under the name (it never fits beside it).
          cell: (d) => Builder(
            builder: (context) => AppCellText(
              d.name,
              strong: true,
              maxLines: 2,
              sub: AppTableWidth.of(context) >= 600
                  ? null
                  : d.neverSold
                  ? l10n.neverSold
                  : l10n.lastSaleDaysAgo(d.daysSinceSale ?? 0),
            ),
          ),
        ),
        AppTableColumn(
          label: l10n.lastSale,
          // The value is days since the sale: ascending is the most recent.
          sortNames: (
            asc: l10n.sortNewestSaleFirst,
            desc: l10n.sortOldestSaleFirst,
          ),
          numeric: true,
          showFrom: 600,
          maxWidth: 260,
          measure: (d) => d.neverSold
              ? l10n.neverSold
              : l10n.lastSaleDaysAgo(d.daysSinceSale ?? 0),
          // Never sold sorts as the oldest.
          sortValue: (d) => d.neverSold ? 1 << 30 : (d.daysSinceSale ?? 0),
          cell: (d) => AppCellText(
            d.neverSold
                ? l10n.neverSold
                : l10n.lastSaleDaysAgo(d.daysSinceSale ?? 0),
            numeric: true,
            color: AppColors.textSecondary,
          ),
        ),
        AppTableColumn(
          label: l10n.status,
          chip: true,
          measure: (d) => l10n.dormant,
          cell: (d) =>
              AppPillBox(label: l10n.dormant, tone: AppStatusTone.warning),
        ),
      ],
    );
  }

  // ═════════ Follow-ups ═════════

  AppStatus _customerStatus(CustomerScoreEntity c) => c.overdueCount > 0
      ? AppStatus.overdue
      : c.balance > 0.009
      ? AppStatus.unpaid
      : AppStatus.upToDate;

  Widget _followUpTab(List<CustomerScoreEntity> items, AppLocalizations l10n) {
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.people_outline,
        title: l10n.noCustomersYet,
        subtitle: l10n.addCustomersForScores,
      );
    }
    return AppDataTable<CustomerScoreEntity>(
      bottomPadding: 24,
      rows: items,
      initialSortColumn: 1,
      initialAscending: false,
      onRowTap: (c) => _openCustomer(c.customerId),
      columns: [
        AppTableColumn(
          label: l10n.customer,
          sortValue: (c) => c.name.toLowerCase(),
          cell: (c) => AppCellText(
            c.name,
            strong: true,
            maxLines: 2,
            sub: _reason(c, l10n),
          ),
        ),
        AppTableColumn(
          label: l10n.score,
          numeric: true,
          measure: (c) => '${c.score}',
          sortValue: (c) => c.score,
          cell: (c) => AppCellText(
            '${c.score}',
            numeric: true,
            color: c.score >= 70
                ? AppColors.dangerText
                : c.score >= 40
                ? AppColors.warningText
                : AppColors.textPrimary,
          ),
        ),
        AppTableColumn(
          label: l10n.colBalance,
          numeric: true,
          showFrom: 600,
          measure: (c) => c.balance > 0.009 ? formatDT(c.balance) : '—',
          sortValue: (c) => c.balance,
          cell: (c) => AppCellText(
            c.balance > 0.009 ? formatDT(c.balance) : '—',
            numeric: true,
          ),
        ),
        AppTableColumn(
          label: l10n.status,
          chip: true,
          // Same rule as Customers: Overdue > Unpaid > Up to date.
          measure: (c) => _customerStatus(c).label(l10n),
          sortValue: (c) =>
              c.overdueCount > 0 ? 2 : (c.balance > 0.009 ? 1 : 0),
          cell: (c) => AppStatusPill(_customerStatus(c)),
        ),
      ],
    );
  }
}
