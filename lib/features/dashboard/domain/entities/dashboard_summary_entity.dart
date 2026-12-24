class DashboardKpis {
  final double revenueTotal;
  final double revenueLast30Days;
  final double revenuePrevious30Days;
  final double? revenueGrowthPercent;
  final double receivables;
  final double payables;
  final double stockValue;
  final int salesCountLast30Days;
  final int lowStockCount;

  const DashboardKpis({
    required this.revenueTotal,
    required this.revenueLast30Days,
    required this.revenuePrevious30Days,
    this.revenueGrowthPercent,
    required this.receivables,
    required this.payables,
    required this.stockValue,
    required this.salesCountLast30Days,
    required this.lowStockCount,
  });
}

class SalesTrendPoint {
  final DateTime day;
  final double revenue;

  const SalesTrendPoint({required this.day, required this.revenue});
}

class TopProduct {
  final String name;
  final int quantitySold;
  final double revenue;

  const TopProduct({
    required this.name,
    required this.quantitySold,
    required this.revenue,
  });
}

enum AlertType { lowStock, creditExceeded, overduePayment, unknown }

class DashboardAlert {
  final AlertType type;
  final String severity;
  final String entityId;
  final String title;
  final double value;
  final int? days;
  final String route;

  const DashboardAlert({
    required this.type,
    required this.severity,
    required this.entityId,
    required this.title,
    required this.value,
    this.days,
    required this.route,
  });

  bool get isCritical => severity == 'critical';
}

class ActivityItem {
  final String kind; // 'sale' or 'purchase'
  final String id;
  final String label;
  final double amount;
  final DateTime createdAt;

  /// Sales only: 'paid', 'partially_paid', 'unpaid' or 'overdue' (the rule
  /// of the Sales list, computed by the API). Null for purchases.
  final String? paymentStatus;

  /// Purchases only: 'draft', 'received' or 'cancelled', what was paid and
  /// the expected delivery, for the Purchases list's status rule.
  final String? purchaseStatus;
  final double paid;
  final DateTime? expectedDate;

  const ActivityItem({
    required this.kind,
    required this.id,
    required this.label,
    required this.amount,
    required this.createdAt,
    this.paymentStatus,
    this.purchaseStatus,
    this.paid = 0,
    this.expectedDate,
  });
}

class DashboardSummaryEntity {
  final DashboardKpis kpis;
  final List<SalesTrendPoint> salesTrend;

  /// The window of the same length just before [salesTrend] (dashed line).
  final List<SalesTrendPoint> salesTrendPrevious;

  /// Revenue over the selected period (last 7, 30, 90 days or 12 months).
  double get periodRevenue =>
      salesTrend.fold(0.0, (sum, p) => sum + p.revenue);

  /// Revenue over the period of the same length just before it.
  double get previousPeriodRevenue =>
      salesTrendPrevious.fold(0.0, (sum, p) => sum + p.revenue);

  /// Change against the previous period, in %; null when it had no sales.
  double? get periodGrowthPercent {
    final prev = previousPeriodRevenue;
    if (prev <= 0) return null;
    return (periodRevenue - prev) / prev * 100;
  }

  /// 7, 30 or 90 (daily points) or 365 (monthly points).
  final int trendDays;
  final List<TopProduct> topProducts;
  final List<DashboardAlert> alerts;
  final List<ActivityItem> recentActivity;

  const DashboardSummaryEntity({
    required this.kpis,
    required this.salesTrend,
    this.salesTrendPrevious = const [],
    this.trendDays = 30,
    required this.topProducts,
    required this.alerts,
    required this.recentActivity,
  });
}