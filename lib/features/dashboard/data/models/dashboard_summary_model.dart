import '../../domain/entities/dashboard_summary_entity.dart';

class DashboardSummaryModel {
  static double _d(dynamic v) => double.tryParse((v ?? 0).toString()) ?? 0;
  static int _i(dynamic v) => int.tryParse((v ?? 0).toString()) ?? 0;

  /// PHP's json_encode turns an empty array into `[]` but a non-sequential
  /// array into `{}`, so we accept both shapes here.
  static List<Map<String, dynamic>> _asList(dynamic raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (raw is Map) {
      return raw.values
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  static List<SalesTrendPoint> _trend(dynamic raw) => _asList(raw)
      .map((t) => SalesTrendPoint(
            day: DateTime.tryParse('${t['day']}') ?? DateTime.now(),
            revenue: _d(t['revenue']),
          ))
      .toList();

  static DashboardSummaryEntity fromJson(Map<String, dynamic> json) {
    final k = json['kpis'] is Map
        ? Map<String, dynamic>.from(json['kpis'])
        : <String, dynamic>{};

    return DashboardSummaryEntity(
      kpis: DashboardKpis(
        revenueTotal: _d(k['revenue_total']),
        revenueLast30Days: _d(k['revenue_last_30_days']),
        revenuePrevious30Days: _d(k['revenue_previous_30_days']),
        revenueGrowthPercent: k['revenue_growth_percent'] != null
            ? _d(k['revenue_growth_percent'])
            : null,
        receivables: _d(k['receivables']),
        payables: _d(k['payables']),
        stockValue: _d(k['stock_value']),
        salesCountLast30Days: _i(k['sales_count_last_30_days']),
        lowStockCount: _i(k['low_stock_count']),
      ),
      salesTrend: _trend(json['sales_trend']),
      salesTrendPrevious: _trend(json['sales_trend_previous']),
      trendDays: json['trend_days'] == null ? 30 : _i(json['trend_days']),
      topProducts: _asList(json['top_products'])
          .map((p) => TopProduct(
        name: '${p['name'] ?? ''}',
        quantitySold: _i(p['quantity_sold']),
        revenue: _d(p['revenue']),
      ))
          .toList(),
      alerts: _asList(json['alerts']).map((a) {
        final rawType = '${a['type'] ?? ''}';
        final type = switch (rawType) {
          'low_stock' => AlertType.lowStock,
          'credit_exceeded' => AlertType.creditExceeded,
          'overdue_payment' => AlertType.overduePayment,
          _ => AlertType.unknown,
        };
        return DashboardAlert(
          type: type,
          severity: '${a['severity'] ?? 'warning'}',
          entityId: '${a['entity_id'] ?? ''}',
          title: '${a['title'] ?? ''}',
          value: _d(a['value']),
          days: a['days'] != null ? _i(a['days']) : null,
          route: '${a['route'] ?? '/dashboard'}',
        );
      }).toList(),
      recentActivity: _asList(json['recent_activity'])
          .map((r) => ActivityItem(
        kind: '${r['kind'] ?? ''}',
        id: '${r['id'] ?? ''}',
        label: '${r['label'] ?? ''}',
        amount: _d(r['amount']),
        createdAt:
        DateTime.tryParse('${r['created_at']}') ?? DateTime.now(),
        paymentStatus: r['payment_status'] == null
            ? null
            : '${r['payment_status']}',
        purchaseStatus: r['status'] == null ? null : '${r['status']}',
        paid: _d(r['paid']),
        expectedDate: r['expected_date'] == null
            ? null
            : DateTime.tryParse('${r['expected_date']}'),
      ))
          .toList(),
    );
  }
}