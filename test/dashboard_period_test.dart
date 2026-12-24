import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/utils/formatters.dart';
import 'package:foreverone/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:foreverone/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:foreverone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:foreverone/features/dashboard/presentation/widgets/revenue_trend_chart.dart';
import 'package:foreverone/l10n/app_localizations.dart';
import 'support/roles.dart';

Map<String, dynamic> _summary(int days, double perDay) => {
      'kpis': {
        'revenue_last_30_days': 48320.5,
        'revenue_previous_30_days': 42990,
        'revenue_growth_percent': 12.4,
        'receivables': 9840,
        'payables': 4115.4,
        'stock_value': 61240,
        'sales_count_last_30_days': 23,
        'low_stock_count': 6,
      },
      'trend_days': days,
      'sales_trend': [
        for (var i = 0; i < (days == 365 ? 12 : days); i++)
          {'day': '2026-11-${(i % 28 + 1).toString().padLeft(2, '0')}', 'revenue': perDay + i},
      ],
      'sales_trend_previous': [
        for (var i = 0; i < (days == 365 ? 12 : days); i++)
          {'day': '2026-10-${(i % 28 + 1).toString().padLeft(2, '0')}', 'revenue': perDay / 2},
      ],
      'top_products': [
        {'name': 'Gobelets carton 25 cl', 'quantity_sold': 1200, 'revenue': 2040},
      ],
      'alerts': [
        {'type': 'overdue_payment', 'severity': 'critical', 'entity_id': 's1', 'title': 'Café Sidi Bou', 'value': 980, 'days': 18, 'route': '/sales'},
      ],
      'recent_activity': [
        {'kind': 'sale', 'id': 's2', 'label': 'Restaurant El Medina', 'amount': 1845, 'created_at': '2026-11-12 10:00:00'},
      ],
    };

/// Answers each request when the test says so, by period.
class _ControlledDatasource extends DashboardRemoteDatasource {
  final pending = <int, Completer<Map<String, dynamic>>>{};
  _ControlledDatasource() : super(Dio());

  @override
  Future<Map<String, dynamic>> getSummary({int trendDays = 30}) {
    final c = Completer<Map<String, dynamic>>();
    pending[trendDays] = c;
    return c.future;
  }
}

class _InstantDatasource extends DashboardRemoteDatasource {
  _InstantDatasource() : super(Dio());
  @override
  Future<Map<String, dynamic>> getSummary({int trendDays = 30}) async =>
      _summary(trendDays, 1000);
}

/// The notifier's current state, read through its public listener API.
DashboardState _now(DashboardNotifier n) {
  late DashboardState s;
  n.addListener((v) => s = v)();
  return s;
}

void main() {
  test('period switch: 7D then 90D, 90D answering first → ends on 90D',
      () async {
    final ds = _ControlledDatasource();
    final n = DashboardNotifier(ds);
    final a = n.setPeriod(7);
    final b = n.setPeriod(90);
    ds.pending[90]!.complete(_summary(90, 10));
    await b;
    ds.pending[7]!.complete(_summary(7, 10));
    await a;
    expect(_now(n).trendDays, 90);
    expect(_now(n).summary!.salesTrend.length, 90);
  });

  test('period switch: 7D answering first is ignored, 90D shows when it lands',
      () async {
    final ds = _ControlledDatasource();
    final n = DashboardNotifier(ds);
    final a = n.setPeriod(7);
    final b = n.setPeriod(90);
    ds.pending[7]!.complete(_summary(7, 10));
    await a;
    expect(_now(n).trendLoading, isTrue);
    expect(_now(n).trendDays, 90);
    ds.pending[90]!.complete(_summary(90, 10));
    await b;
    expect(_now(n).summary!.salesTrend.length, 90);
    expect(_now(n).trendLoading, isFalse);
  });

  test('a failed switch keeps the previous chart and flags the error',
      () async {
    final ds = _ControlledDatasource();
    final n = DashboardNotifier(ds);
    final first = n.load();
    ds.pending[30]!.complete(_summary(30, 10));
    await first;
    final sw = n.setPeriod(7);
    ds.pending[7]!.completeError(Exception('offline'));
    await sw;
    expect(_now(n).trendFailed, isTrue);
    expect(_now(n).summary!.salesTrend.length, 30);
  });

  for (final width in [1440.0, 412.0]) {
    testWidgets('dashboard renders the new layout at ${width.toInt()}px',
        (tester) async {
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          signedInAs(userWith('admin', const [
            'view_dashboard', 'view_sales', 'view_customers', 'view_suppliers',
            'view_products', 'manage_products',
          ])),
          dashboardProvider
              .overrideWith((ref) => DashboardNotifier(_InstantDatasource())),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ));
      // Animations are finite (draw-in, 3 pulses): the page settles.
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(RevenueTrendChart), findsOneWidget);
      // The headline follows the period switch (30 days by default).
      // A phone falls back to "Revenue" when the long title does not fit
      // next to the switch; the comparison line always names the period.
      expect(find.textContaining('previous 30 days'), findsWidgets);
      expect(find.text('Net position · incl. VAT'), findsOneWidget);
      // Revenue is without VAT and says so; money to collect is with VAT.
      expect(find.textContaining('Revenue excl. VAT'), findsWidgets);
      expect(find.textContaining('incl. VAT'), findsWidgets);

      await tester.tap(find.text('90D'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('previous 90 days'), findsWidgets);
    });
  }

  // On the 3rd of a month Home still compares 30 days with 30 days: the
  // server's windows on 3 March 2027 (2 Feb – 3 Mar against 3 Jan – 1 Feb),
  // with the seeded demo's figures. tests/revenue_check.php (backend) checks
  // that the dashboard KPIs, the Copilot and the director report give the
  // same 2 773.95 DT, 2 555.90 DT and +8.5% at that moment.
  testWidgets('on the 3rd: last 30 days vs the 30 before, as Copilot and the report',
      (tester) async {
    final start = DateTime(2027, 2, 2);
    String day(int i) =>
        start.add(Duration(days: i)).toIso8601String().substring(0, 10);
    final summary = _summary(30, 0)
      ..['sales_trend'] = [
        for (var i = 0; i < 30; i++)
          {'day': day(i), 'revenue': i == 29 ? 91.45 : 92.5},
      ]
      ..['sales_trend_previous'] = [
        for (var i = 0; i < 30; i++)
          {'day': day(i - 30), 'revenue': i == 29 ? 85.1 : 85.2},
      ];
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        signedInAs(userWith('admin', const ['view_dashboard', 'view_sales'])),
        dashboardProvider.overrideWith(
            (ref) => DashboardNotifier(_FixedDatasource(summary))),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DashboardPage(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Revenue excl. VAT · last 30 days'), findsOneWidget);
    expect(find.textContaining(formatDT(2773.95)), findsWidgets);
    expect(find.text('+8.5%'), findsOneWidget);
    expect(find.text('vs previous 30 days (${formatDT(2555.90)})'), findsOneWidget);
    expect(find.textContaining('month'), findsNothing);
  });
}

class _FixedDatasource extends DashboardRemoteDatasource {
  final Map<String, dynamic> summary;
  _FixedDatasource(this.summary) : super(Dio());
  @override
  Future<Map<String, dynamic>> getSummary({int trendDays = 30}) async => summary;
}
