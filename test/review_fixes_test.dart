// The four points of the v1.5.0 review: the Home banner adds up, Insights has
// one order on phone and web, the Stock page shows the server's stock value.
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/di/locale_provider.dart';
import 'package:foreverone/core/network/api_client.dart';
import 'package:foreverone/core/router/app_router.dart';
import 'package:foreverone/features/auth/presentation/providers/auth_provider.dart';
import 'package:foreverone/main.dart';

import 'support/roles.dart';

class _Api implements HttpClientAdapter {
  _Api(this.answers);
  final Map<String, Object> answers;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? _,
      Future<void>? _) async {
    final hit = answers.entries.where((e) => o.uri.path.endsWith(e.key));
    final body = hit.isNotEmpty
        ? hit.first.value
        : o.uri.path.endsWith('/dashboard') || o.uri.path.endsWith('/profile')
            ? {}
            : o.uri.path.endsWith('/notifications')
                ? {'count': 0, 'items': []}
                : [];
    return ResponseBody.fromString(jsonEncode(body), 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

const _phone = Size(412, 915), _web = Size(1440, 900);

Future<void> _open(WidgetTester tester, String page, Size size,
    Map<String, Object> answers, {String lang = 'en'}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  FlutterSecureStorage.setMockInitialValues({'app_locale': lang});
  final client = ApiClient()..dio.httpClientAdapter = _Api(answers);
  await tester.pumpWidget(ProviderScope(overrides: [
    apiClientProvider.overrideWithValue(client),
    signedInAs(userWith('admin', allPermissions)),
  ], child: const MyApp()));
  await tester.pump();
  final c = ProviderScope.containerOf(tester.element(find.byType(MyApp)));
  await c.read(localeProvider.notifier).setLocale(Locale(lang));
  c.read(routerProvider).go(page);
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Map<String, Object> _alert(String type, {int? days, int invoices = 1}) => {
      'type': type, 'severity': 'critical', 'entity': 'x', 'entity_id': 'x',
      'title': 'T', 'value': 1, 'days': ?days, 'invoices': invoices,
    };

void main() {
  // The real font: the test font's square letters wrap far too early.
  setUpAll(() async {
    final inter = FontLoader('Inter');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      inter.addFont(File('assets/fonts/Inter-$w.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(b.buffer)));
    }
    await inter.load();
  });

  // One customer has two late invoices: still one alert.
  final demo = [
    _alert('low_stock'), _alert('low_stock'),
    _alert('overdue_payment', days: 9, invoices: 2),
    _alert('overdue_payment', days: 5), _alert('overdue_payment', days: 2),
    _alert('pending_delivery', days: -3),
  ];
  final every = [
    ...demo, _alert('out_of_stock'), _alert('credit_exceeded'),
    _alert('supplier_payment_due', days: 2), _alert('pending_delivery', days: 4),
  ];

  for (final (size, where) in [(_phone, 'phone'), (_web, 'web')]) {
    for (final (lang, parts) in [
      ('en', ['3 overdue customers', '2 low stock', '1 late delivery']),
      ('fr', ['3 clients en retard', '2 stock faible', '1 livraison en retard']),
    ]) {
      testWidgets('Home banner ($where, $lang) shows every part, and they add up',
          (tester) async {
        for (final (items, full) in [(demo, false), (every, true)]) {
          await _open(tester, '/dashboard', size, {
            '/notifications': {'count': items.length, 'items': items},
          }, lang: lang);
          final banner = find.textContaining(parts.last, findRichText: true);
          expect(banner, findsOneWidget);
          final paragraph = tester.widget<RichText>(find.descendant(
              of: banner, matching: find.byType(RichText), matchRoot: true).first);
          final text = paragraph.text.toPlainText();
          for (final p in parts) {
            expect(text, contains(p));
          }
          final n = [for (final m in RegExp(r'\d+').allMatches(text)) int.parse(m[0]!)];
          expect(n.first, items.length);
          expect(n.skip(1).reduce((a, b) => a + b), n.first, reason: text);
          // Nothing can be cut: no line limit, and it fits its box.
          expect(paragraph.maxLines, isNull);
          expect(tester.takeException(), isNull);
          if (!full) {
            final style = paragraph.text.style?.fontSize ?? 14;
            expect(tester.getSize(banner).height, lessThan(style * 2 * 2), reason: 'two lines at most: $text');
          }
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    testWidgets('Insights > Stock ($where): the most urgent first', (tester) async {
      Map<String, Object?> f(String name, int stock, int min, int? days, String urgency) => {
            'product_id': name, 'name': name, 'current_stock': stock,
            'min_threshold': min, 'daily_sales_rate': 1, 'days_of_coverage': days,
            'suggested_order': 0, 'urgency': urgency,
          };
      await _open(tester, '/insights', size, {
        '/predictions/stock': [
          f('Never sold', 30, 5, null, 'ok'), f('Jus', 44, 15, 20, 'ok'),
          f('Lait', 149, 20, 121, 'ok'), f('Concentré', 7, 20, 7, 'critical'),
          f('Semoule', 4, 15, 6, 'critical'), f('Gone', 0, 5, 0, 'critical'),
        ],
      });
      final order = ['Gone', 'Semoule', 'Concentré', 'Jus', 'Lait', 'Never sold'];
      final shown = order.where((n) => find.text(n).evaluate().isNotEmpty).toList();
      expect(shown.length, greaterThanOrEqualTo(4));
      expect(shown, order.take(shown.length));
      final y = [for (final n in shown) tester.getTopLeft(find.text(n)).dy];
      expect(y, [...y]..sort());
    });
  }

  testWidgets('Stock page: the total is the sum of the server values', (tester) async {
    Map<String, Object> p(String id, int stock, String cost, String value) => {
          'id': id, 'name': 'Product $id', 'price': '9', 'cost': cost,
          'min_threshold': 1, 'unit': 'u', 'current_stock': stock, 'stock_value': value,
        };
    await _open(tester, '/products', _web, {
      '/products': [p('a', 149, '1.35', '4884.90'), p('b', 4, '9.50', '38.00')],
    });
    expect(find.text('4\u00A0922.90\u00A0DT'), findsOneWidget);
  });
}
