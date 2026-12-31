// What each role sees and can open, checked on the whole app (router, shell,
// bottom bar, pages) with the permissions the backend gives the Stock manager
// and the Sales rep. The backend's own checks stay: this is the UI side.
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/di/locale_provider.dart';
import 'package:foreverone/core/network/api_client.dart';
import 'package:foreverone/core/router/app_destinations.dart';
import 'package:foreverone/core/router/app_router.dart';
import 'package:foreverone/core/router/auth_redirect.dart';
import 'package:foreverone/core/utils/formatters.dart';
import 'package:foreverone/features/auth/domain/entities/user_entity.dart';
import 'package:foreverone/features/auth/presentation/providers/auth_provider.dart';
import 'package:foreverone/main.dart';
import 'package:foreverone/l10n/app_localizations.dart';
import 'package:foreverone/shared/widgets/app_form_kit.dart';
import 'package:foreverone/shared/widgets/app_page_header.dart';

import 'support/roles.dart';

/// What the app sent in the current test (path and body).
final _sent = <RequestOptions>[];

/// Every GET answers an empty list / object, so pages show their empty state.
class _Empty implements HttpClientAdapter {
  _Empty({this.lists = const {}});

  /// Answers for given paths (the rest is empty). A key may start with a
  /// method ("POST /sales"), which wins over the plain path.
  final Map<String, String> lists;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final path = options.uri.path;
    _sent.add(options);
    bool forMethod(String key) {
      final parts = key.split(' ');
      return parts.length == 2 && parts[0] == options.method && path.endsWith(parts[1]);
    }
    final listed = [
      ...lists.entries.where((e) => forMethod(e.key)),
      ...lists.entries.where((e) => !e.key.contains(' ') && path.endsWith(e.key)),
    ];
    final body = listed.isNotEmpty
        ? listed.first.value
        : path.endsWith('/dashboard') || path.endsWith('/profile')
        ? '{}'
        : path.endsWith('/notifications')
            ? '{"count":0,"items":[]}'
            : '[]';
    return ResponseBody.fromString(body, 200, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

Future<ProviderContainer> _open(
    WidgetTester tester, UserEntity user, String location,
    {Size size = const Size(412, 915), Map<String, String> lists = const {}}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  FlutterSecureStorage.setMockInitialValues({});
  final client = ApiClient()..dio.httpClientAdapter = _Empty(lists: lists);
  await tester.pumpWidget(ProviderScope(
    overrides: [apiClientProvider.overrideWithValue(client), signedInAs(user)],
    child: const MyApp(),
  ));
  await tester.pump();
  final container = ProviderScope.containerOf(tester.element(find.byType(MyApp)));
  container.read(routerProvider).go(location);
  await _settle(tester);
  return container;
}

/// Lets navigation and loads finish; loading skeletons never "settle".
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Set<String> _barLabels(WidgetTester tester) => {
      for (final d in tester.widgetList<NavigationDestination>(
          find.byType(NavigationDestination)))
        d.label,
    };

String _location(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

void main() {
  final admin = userWith('admin', allPermissions);

  group('Stock manager', () {
    test('bottom bar is Home, Stock, Movements, More', () {
      expect(visibleTabs(stockManager),
          ['/dashboard', '/products', '/stock-movement', moreRoute]);
    });

    test('the menu lists only what the role may open', () {
      final routes = {
        for (final g in NavGroup.values)
          for (final d in navItems(g, stockManager)) d.route,
      };
      expect(routes, {
        '/dashboard', '/products', '/categories', '/warehouses',
        '/stock-movement', '/suppliers', '/purchases', '/ai', '/insights',
        '/scan', '/profile',
      });
    });

    test('pages of other roles show no-access, forms need the manage right',
        () {
      String? go(String l) => computeRedirect(
          status: AuthStatus.authenticated,
          user: stockManager,
          location: Uri.parse(l));
      for (final l in [
        '/sales', '/sales/new', '/customers', '/customers/abc',
        '/users', '/audit', '/purchases/abc/payment', '/suppliers/new',
        '/suppliers/abc/edit',
      ]) {
        expect(go(l), noAccessRoute, reason: l);
      }
      for (final l in [
        '/dashboard', '/products', '/products/new', '/products/abc/movement',
        '/purchases/new', '/purchases/abc/edit', '/suppliers', '/suppliers/abc',
        '/warehouses/new', '/categories/new', '/stock-movement', '/profile',
        '/profile/edit', '/notifications', '/ai', '/insights', '/scan',
      ]) {
        expect(go(l), isNull, reason: l);
      }
    });

    testWidgets('phone: bar adapts and Sales is a clean no-access page',
        (tester) async {
      final c = await _open(tester, stockManager, '/dashboard');
      expect(_barLabels(tester), {'Home', 'Stock', 'Movements', 'More'});
      // Home has no revenue, customers or report.
      expect(find.text('PDF report'), findsNothing);
      expect(find.text('New sale'), findsNothing);
      expect(find.text('Record movement'), findsWidgets);

      c.read(routerProvider).go('/sales');
      await _settle(tester);
      expect(_location(c), noAccessRoute);
      expect(find.text("You don't have access to this page"), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('phone: Suppliers is read-only, Products can add',
        (tester) async {
      final c = await _open(tester, stockManager, '/suppliers');
      expect(find.byType(AppAddFab), findsNothing);
      c.read(routerProvider).go('/products');
      await _settle(tester);
      expect(find.byType(AppAddFab), findsOneWidget);
    });

    testWidgets('web: sidebar has no Sales, Customers or Users',
        (tester) async {
      await _open(tester, stockManager, '/dashboard',
          size: const Size(1440, 900));
      for (final hidden in ['Sales', 'Customers', 'Users', 'Audit log']) {
        expect(find.text(hidden), findsNothing, reason: hidden);
      }
      expect(find.text('Purchases'), findsWidgets);
    });
  });

  group('Sales rep', () {
    test('bottom bar is Home, Sales, Stock, Customers, More', () {
      expect(visibleTabs(salesRep),
          ['/dashboard', '/sales', '/products', '/customers', moreRoute]);
    });

    test('the menu lists only what the role may open', () {
      final routes = {
        for (final g in NavGroup.values)
          for (final d in navItems(g, salesRep)) d.route,
      };
      expect(routes, {
        '/dashboard', '/sales', '/customers', '/products', '/categories',
        '/ai', '/insights', '/profile',
      });
    });

    test('purchasing, movements, scan and admin pages show no-access', () {
      String? go(String l) => computeRedirect(
          status: AuthStatus.authenticated,
          user: salesRep,
          location: Uri.parse(l));
      for (final l in [
        '/purchases', '/suppliers', '/warehouses', '/stock-movement',
        '/products/abc/movement', '/products/new', '/products/abc/edit',
        '/categories/new', '/scan', '/users', '/audit',
      ]) {
        expect(go(l), noAccessRoute, reason: l);
      }
      for (final l in [
        '/sales', '/sales/new', '/sales/abc/payment', '/customers/new',
        '/customers/abc/edit', '/products', '/products/abc', '/categories',
      ]) {
        expect(go(l), isNull, reason: l);
      }
    });

    testWidgets('phone: bar, no report, add buttons only where allowed',
        (tester) async {
      final c = await _open(tester, salesRep, '/dashboard');
      expect(_barLabels(tester), {'Home', 'Sales', 'Stock', 'Customers', 'More'});
      expect(find.text('Record movement'), findsNothing);

      c.read(routerProvider).go('/sales');
      await _settle(tester);
      expect(find.byType(AppAddFab), findsOneWidget);

      c.read(routerProvider).go('/products');
      await _settle(tester);
      expect(find.byType(AppAddFab), findsNothing);

      c.read(routerProvider).go('/purchases');
      await _settle(tester);
      expect(_location(c), noAccessRoute);
      expect(tester.takeException(), isNull);
    });
  });

  group('New sale', () {
    const data = {
      '/warehouses': '[{"id":"w1","name":"Dépôt Principal","is_active":1}]',
      '/customers': '[{"id":"c1","name":"Café Majestic"}]',
      '/products': '[{"id":"p1","name":"Huile","price":"10","vat_rate":"19","is_active":1,"current_stock":50}]',
    };

    testWidgets('the sales rep gets the warehouse and can fill the sale',
        (tester) async {
      await _open(tester, salesRep, '/sales/new', lists: data);
      expect(find.text('Dépôt Principal'), findsOneWidget);
      expect(find.text('Select a warehouse'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    // The supplier column is hidden from sales reps: the default sort must
    // still be the stock, not the column after it (VAT).
    for (final (name, user) in [('sales rep', salesRep), ('stock manager', stockManager)]) {
      testWidgets('$name: the product list opens on the lowest stock', (tester) async {
        await _open(tester, user, '/products', lists: {
          '/products': '[{"id":"p1","name":"Huile","price":"10","vat_rate":"7","is_active":1,"current_stock":50},'
              '{"id":"p2","name":"Semoule","price":"10","vat_rate":"19","is_active":1,"current_stock":4}]',
        });
        expect(find.text('Stock (lowest first)'), findsOneWidget);
        expect(tester.getTopLeft(find.text('Semoule')).dy,
            lessThan(tester.getTopLeft(find.text('Huile')).dy));
      });
    }

    // French "41 restants" is wider than the "En stock" pill above it: the
    // column was sized for the pill and cut the word.
    testWidgets('phone: the stock left is never cut, EN and FR', (tester) async {
      await _open(tester, stockManager, '/products', lists: {
        '/products': '[{"id":"p1","name":"Huile","price":"10","vat_rate":"7","is_active":1,"current_stock":41},'
            '{"id":"p2","name":"Pates","price":"10","vat_rate":"19","is_active":1,"current_stock":96}]',
      });
      void whole(String text) => expect(
          tester.renderObject<RenderParagraph>(find.text(text)).didExceedMaxLines,
          isFalse,
          reason: text);
      whole('41 left');
      whole('96 left');
      ProviderScope.containerOf(tester.element(find.text('Huile')))
          .read(localeProvider.notifier)
          .setLocale(const Locale('fr'));
      await _settle(tester);
      whole('41 restants');
      whole('96 restants');
    });

    testWidgets('the stock manager cannot open it', (tester) async {
      final c = await _open(tester, stockManager, '/sales/new', lists: data);
      expect(_location(c), noAccessRoute);
      expect(find.text("You don't have access to this page"), findsOneWidget);
    });

    test('the sales rep has the warehouse names but not the warehouse pages',
        () {
      expect(salesRep.can('view_warehouses'), isTrue);
      expect(salesRep.can('manage_warehouses'), isFalse);
      expect(navItems(NavGroup.inventory, salesRep).map((d) => d.route),
          isNot(contains('/warehouses')));
    });
  });

  group('Insights', () {
    const data = {
      '/predictions/stock':
          '[{"product_id":"p1","name":"Semoule","current_stock":0,"min_threshold":15,"daily_sales_rate":1,"days_of_coverage":0,"suggested_order":30,"urgency":"critical"}]',
      '/predictions/dormant':
          '[{"id":"p2","name":"Thon","last_sale":"2026-10-01","days_since_sale":60,"never_sold":false},'
          '{"id":"p3","name":"Papier","last_sale":"2026-09-01","days_since_sale":90,"never_sold":false}]',
    };

    for (final size in const [Size(412, 915), Size(1440, 900)]) {
      testWidgets('"1 out of stock" shows on the Stock tab only (${size.width.toInt()} px)',
          (tester) async {
        await _open(tester, admin, '/insights', lists: data, size: size);
        expect(find.text('1 out of stock'), findsOneWidget);
        // The Dormant tab (web) or chip (phone); the web side bar also has a
        // "Stock" item, so look inside the tab bar there.
        Finder tab(String label) => find.byType(TabBar).evaluate().isEmpty
            ? find.text(label).first
            : find.descendant(of: find.byType(TabBar), matching: find.text(label));
        await tester.tap(tab('Dormant'));
        await _settle(tester);
        expect(find.text('1 out of stock'), findsNothing);
        await tester.tap(tab('Stock'));
        await _settle(tester);
        expect(find.text('1 out of stock'), findsOneWidget);
      });
    }

    // The sort line is shown below the web width (the web table has the
    // arrow in its column title instead).
    testWidgets('the Dormant sort says "Oldest sale first", not "highest first"',
        (tester) async {
      await _open(tester, admin, '/insights', lists: data);
      await tester.tap(find.text('Dormant').first);
      await _settle(tester);
      expect(find.text('Oldest sale first'), findsOneWidget);
      expect(find.textContaining('highest first'), findsNothing);
    });
  });

  group('Cancelling instead of deleting', () {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final data = {
      '/sales': '['
          '{"id":"s1","customer_id":"c1","customer_name":"Café Majestic","number":"FAC-2026-0071","subtotal_ht":"100","total_vat":"19","total":"119","paid":"0","status":"confirmed","due_date":"2099-01-01","created_at":"$today 10:00:00"},'
          '{"id":"s2","customer_id":"c2","customer_name":"Snack Chez Ali","number":"FAC-2026-0072","subtotal_ht":"420","total_vat":"80","total":"500","paid":"0","status":"cancelled","credit_note_number":"AV-2026-0001","cancel_reason":"Doublon","due_date":"2099-01-01","created_at":"$today 09:00:00"}'
          ']',
      '/sales/show': '{"sale":{"id":"s1","customer_id":"c1","customer_name":"Café Majestic","number":"FAC-2026-0071","subtotal_ht":"100","total_vat":"19","total":"119","paid":"0","status":"confirmed","due_date":"2099-01-01","created_at":"$today 10:00:00"},"lines":[]}',
      '/sales/cancel': '{"status":"cancelled","credit_note_number":"AV-2026-0001"}',
    };

    testWidgets('a cancelled sale has a grey Cancelled pill and counts nowhere',
        (tester) async {
      await _open(tester, admin, '/sales', lists: data, size: const Size(1440, 900));
      expect(find.text('Cancelled'), findsWidgets);
      expect(find.text('FAC-2026-0072'), findsOneWidget);
      // Invoiced = the confirmed sale only (119), not 119 + 500.
      expect(find.text(formatDT(119)), findsWidgets);
      expect(find.text(formatDT(619)), findsNothing);
      expect(find.text('To collect · incl. VAT'), findsOneWidget);
      expect(find.text('Invoiced · incl. VAT'), findsOneWidget);
    });

    testWidgets('the sales rep sees no Cancel sale; there is no Delete', (tester) async {
      await _open(tester, salesRep, '/sales', lists: data);
      await tester.tap(find.text('Café Majestic'));
      await _settle(tester);
      expect(find.text('Record payment'), findsOneWidget);
      expect(find.text('Cancel sale'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('admin cancels with a required reason', (tester) async {
      // A tall phone: the invoice, its buttons and Cancel sale fit.
      await _open(tester, admin, '/sales', lists: data, size: const Size(412, 1400));
      await tester.tap(find.text('Café Majestic'));
      await _settle(tester);
      expect(find.text('Delete'), findsNothing);
      _sent.clear();
      await tester.tap(find.text('Cancel sale'));
      await _settle(tester);
      final confirm = find.descendant(
          of: find.byType(AlertDialog), matching: find.text('Cancel sale'));
      expect(confirm, findsOneWidget);
      // No reason: refused on the spot, nothing sent.
      await tester.tap(confirm);
      await _settle(tester);
      expect(find.text('Enter a reason'), findsOneWidget);
      expect(_sent.where((r) => r.path.endsWith('/sales/cancel')), isEmpty);
      // With a reason it goes to the API.
      await tester.enterText(find.byType(TextField), 'Doublon');
      await tester.tap(confirm);
      await _settle(tester);
      final call = _sent.where((r) => r.path.endsWith('/sales/cancel')).single;
      expect(call.data, {'id': 's1', 'reason': 'Doublon'});
      expect(_sent.where((r) => r.path.endsWith('/sales/delete')), isEmpty);
    });
  });

  group('Confirmed sales are locked; Correct reissues them (v1.3)', () {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final sale =
        '{"id":"s1","customer_id":"c1","warehouse_id":"w1","customer_name":"Café Majestic","number":"FAC-2026-0071","subtotal_ht":"20","total_vat":"3.8","total":"23.8","paid":"0","status":"confirmed","notes":"Livrer le matin","due_date":"2099-01-01","created_at":"$today 10:00:00"}';
    final data = {
      '/sales': '[$sale,'
          '{"id":"s2","customer_id":"c2","customer_name":"Snack Chez Ali","number":"FAC-2026-0072","subtotal_ht":"420","total_vat":"80","total":"500","paid":"0","status":"cancelled","credit_note_number":"AV-2026-0001","cancel_reason":"Doublon","due_date":"2099-01-01","created_at":"$today 09:00:00"}'
          ']',
      '/sales/show': '{"sale":$sale,"lines":[{"product_id":"p1","product_name":"Huile","quantity":"2","unit_price":"10","vat_rate":"19"}]}',
      '/sales/cancel': '{"status":"cancelled","credit_note_number":"AV-2026-0002"}',
      '/sales/notes': '{"status":"updated"}',
      '/warehouses': '[{"id":"w1","name":"Dépôt Principal","is_active":1}]',
      '/customers': '[{"id":"c1","name":"Café Majestic"}]',
      '/products': '[{"id":"p1","name":"Huile","price":"10","vat_rate":"19","is_active":1,"current_stock":50}]',
    };

    for (final size in const [Size(412, 1400), Size(1920, 1000)]) {
      testWidgets('sales rep: a confirmed sale has no Edit and no Correct, only Edit notes (${size.width.toInt()} px)',
          (tester) async {
        await _open(tester, salesRep, '/sales', lists: data, size: size);
        await tester.tap(find.text('Café Majestic'));
        await _settle(tester);
        expect(find.text('Edit'), findsNothing);
        expect(find.text('Correct'), findsNothing);
        expect(find.text('Edit notes'), findsOneWidget);
        expect(find.text('Livrer le matin'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the row menu has no Edit either', (tester) async {
      await _open(tester, admin, '/sales', lists: data, size: const Size(1440, 900));
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await _settle(tester);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Correct'), findsOneWidget);
    });

    testWidgets('the notes still change', (tester) async {
      await _open(tester, salesRep, '/sales', lists: data, size: const Size(412, 1400));
      await tester.tap(find.text('Café Majestic'));
      await _settle(tester);
      _sent.clear();
      await tester.tap(find.text('Edit notes'));
      await _settle(tester);
      await tester.enterText(
          find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
          'Livrer avant 9 h');
      await tester.tap(find.text('Save'));
      await _settle(tester);
      final call = _sent.where((r) => r.path.endsWith('/sales/notes')).single;
      expect(call.data, {'id': 's1', 'notes': 'Livrer avant 9 h'});
      expect(_sent.where((r) => r.path.endsWith('/sales/update')), isEmpty);
    });

    testWidgets('admin Corrects: reason, cancel, then New sale with the same lines',
        (tester) async {
      await _open(tester, admin, '/sales', lists: data, size: const Size(412, 1400));
      await tester.tap(find.text('Café Majestic'));
      await _settle(tester);
      expect(find.text('Edit'), findsNothing);
      _sent.clear();
      await tester.tap(find.text('Correct'));
      await _settle(tester);
      final confirm = find.descendant(
          of: find.byType(AlertDialog), matching: find.text('Correct'));
      await tester.tap(confirm);
      await _settle(tester);
      expect(_sent.where((r) => r.path.endsWith('/sales/cancel')), isEmpty,
          reason: 'no reason, nothing is cancelled');
      await tester.enterText(
          find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
          'Mauvaise quantité');
      await tester.tap(confirm);
      await _settle(tester);
      final call = _sent.where((r) => r.path.endsWith('/sales/cancel')).single;
      expect(call.data, {'id': 's1', 'reason': 'Mauvaise quantité'});
      expect(_sent.where((r) => r.path.endsWith('/sales/update')), isEmpty);
      // New sale, pre-filled.
      expect(find.text('Corrected sale'), findsOneWidget);
      expect(find.textContaining('FAC-2026-0071 is cancelled (credit note AV-2026-0002)'), findsOneWidget);
      expect(find.text('Café Majestic'), findsOneWidget);
      expect(find.text('Huile'), findsOneWidget);
      expect(find.text('Confirm sale'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a cancelled sale offers its credit note PDF', (tester) async {
      await _open(tester, salesRep, '/sales', lists: data, size: const Size(1920, 1000));
      await tester.tap(find.text('FAC-2026-0072'));
      await _settle(tester);
      expect(find.textContaining('Credit note: AV-2026-0001'), findsOneWidget);
      _sent.clear();
      await tester.ensureVisible(find.byKey(const ValueKey('doc-open-AV-2026-0001')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('doc-open-AV-2026-0001')));
      await _settle(tester);
      final call = _sent.where((r) => r.path.endsWith('/sales/credit-note')).single;
      expect(call.queryParameters, {'id': 's2', 'lang': 'en'});
      expect(find.text('Edit notes'), findsNothing);
    });
  });

  group('Invoice PDF, timbre fiscal and company (v1.4)', () {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final sale =
        '{"id":"s1","customer_id":"c1","warehouse_id":"w1","customer_name":"Café Majestic","number":"FAC-2026-0071","subtotal_ht":"20","total_vat":"3.8","stamp_duty":"1.000","total":"24.8","paid":"0","status":"confirmed","due_date":"2099-01-01","created_at":"$today 10:00:00"}';
    final data = {
      '/sales': '[$sale,'
          '{"id":"s2","customer_id":"c2","customer_name":"Snack Chez Ali","number":"FAC-2026-0072","subtotal_ht":"420","total_vat":"80","stamp_duty":"1.000","total":"501","paid":"0","status":"cancelled","credit_note_number":"AV-2026-0001","cancel_reason":"Doublon","due_date":"2099-01-01","created_at":"$today 09:00:00"},'
          '{"id":"s3","customer_id":"c3","customer_name":"Hôtel Ancien","number":"FAC-2025-0400","subtotal_ht":"100","total_vat":"19","stamp_duty":"0","total":"119","paid":"119","status":"confirmed","created_at":"2025-06-01 09:00:00"}'
          ']',
      '/sales/show': '{"sale":$sale,"lines":[{"product_id":"p1","product_name":"Huile","quantity":"2","unit_price":"10","vat_rate":"19"}]}',
      '/sales/cancel': '{"status":"cancelled","credit_note_number":"AV-2026-0002"}',
      '/warehouses': '[{"id":"w1","name":"Dépôt Principal","is_active":1}]',
      '/customers': '[{"id":"c1","name":"Café Majestic"}]',
      '/products': '[{"id":"p1","name":"Huile","price":"10","vat_rate":"19","is_active":1,"current_stock":50}]',
      '/company': '{"id":"t1","name":"Épicerie El Baraka","address":"27 Rue Habib Thameur, 3000 Sfax","phone":"74 401 220","tax_id":"1487523/K/A/M/000","trade_register":"B01238452019"}',
    };

    testWidgets('phone: the invoice shows the timbre fiscal and its PDF with Open, Download, Share',
        (tester) async {
      await _open(tester, salesRep, '/sales', lists: data, size: const Size(412, 1800));
      await tester.tap(find.text('Café Majestic'));
      await _settle(tester);
      expect(find.text('Stamp duty (timbre fiscal)'), findsOneWidget);
      expect(find.text(formatDT(1)), findsOneWidget);
      expect(find.text(formatDT(24.8)), findsWidgets);
      expect(find.text('FAC-2026-0071.pdf'), findsOneWidget);
      // Record payment stays above the documents.
      expect(tester.getTopLeft(find.text('Record payment')).dy,
          lessThan(tester.getTopLeft(find.text('FAC-2026-0071.pdf')).dy));
      for (final action in ['open', 'download', 'share']) {
        _sent.clear();
        await tester.tap(find.byKey(ValueKey('doc-$action-FAC-2026-0071')));
        await _settle(tester);
        final call = _sent.where((r) => r.path.endsWith('/sales/invoice')).single;
        expect(call.queryParameters, {'id': 's1', 'lang': 'en'}, reason: action);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('web: a cancelled sale lists the invoice and its credit note', (tester) async {
      await _open(tester, salesRep, '/sales', lists: data, size: const Size(1920, 1000));
      await tester.tap(find.text('FAC-2026-0072'));
      await _settle(tester);
      expect(find.text('FAC-2026-0072.pdf'), findsOneWidget);
      expect(find.text('AV-2026-0001.pdf'), findsOneWidget);
      _sent.clear();
      await tester.ensureVisible(find.byKey(const ValueKey('doc-download-AV-2026-0001')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('doc-download-AV-2026-0001')));
      await _settle(tester);
      expect(_sent.where((r) => r.path.endsWith('/sales/credit-note')).single.queryParameters,
          {'id': 's2', 'lang': 'en'});
    });

    testWidgets('an older invoice without timbre shows no timbre row', (tester) async {
      await _open(tester, salesRep, '/sales', lists: data, size: const Size(1920, 1000));
      await tester.tap(find.text('FAC-2025-0400'));
      await _settle(tester);
      expect(find.text('Stamp duty (timbre fiscal)'), findsNothing);
      expect(find.text('FAC-2025-0400.pdf'), findsOneWidget);
    });

    testWidgets('the row menu opens the invoice PDF', (tester) async {
      await _open(tester, salesRep, '/sales', lists: data, size: const Size(1920, 1000));
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await _settle(tester);
      _sent.clear();
      await tester.tap(find.text('Invoice (PDF)'));
      await _settle(tester);
      expect(_sent.where((r) => r.path.endsWith('/sales/invoice')), hasLength(1));
    });

    testWidgets('New sale counts the timbre fiscal in the total', (tester) async {
      await _open(tester, admin, '/sales', lists: data, size: const Size(412, 1400));
      await tester.tap(find.text('Café Majestic'));
      await _settle(tester);
      await tester.tap(find.text('Correct'));
      await _settle(tester);
      await tester.enterText(
          find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), 'Erreur');
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Correct')));
      await _settle(tester);
      // 2 × 10 excl. VAT + 19 % VAT + 1.000 timbre.
      expect(find.descendant(of: find.byType(AppTotalsBar), matching: find.text('Stamp duty (timbre fiscal)')),
          findsOneWidget);
      expect(find.text(formatDT(24.8)), findsOneWidget);
    });

    test('only the admin may open Company', () {
      expect(navItems(NavGroup.admin, admin).map((d) => d.route), contains('/company'));
      final finance = userWith('finance',
          allPermissions.where((p) => p != 'manage_users' && p != 'manage_company').toList());
      for (final u in [salesRep, stockManager, finance]) {
        expect(navItems(NavGroup.admin, u).map((d) => d.route), isNot(contains('/company')), reason: u.role);
        expect(
            computeRedirect(status: AuthStatus.authenticated, user: u, location: Uri.parse('/company')),
            noAccessRoute,
            reason: u.role);
      }
    });

    testWidgets('admin edits the company details printed on invoices', (tester) async {
      await _open(tester, admin, '/company', lists: data, size: const Size(412, 1000));
      expect(find.text('Épicerie El Baraka'), findsOneWidget);
      expect(find.text('1487523/K/A/M/000'), findsOneWidget);
      expect(find.text('B01238452019'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, '74 401 220'), '74 000 000');
      await tester.pump();
      _sent.clear();
      await tester.tap(find.text('Save'));
      await _settle(tester);
      final call = _sent.where((r) => r.method == 'POST' && r.path.endsWith('/company')).single;
      expect(call.data, {
        'name': 'Épicerie El Baraka',
        'address': '27 Rue Habib Thameur, 3000 Sfax',
        'phone': '74 000 000',
        'tax_id': '1487523/K/A/M/000',
        'trade_register': 'B01238452019',
      });
      expect(tester.takeException(), isNull);
    });

    testWidgets('admin finds Company under Administration in More', (tester) async {
      await _open(tester, admin, moreRoute, size: const Size(412, 1600));
      expect(find.text('Company'), findsOneWidget);
    });
  });

  group('Leaving a form asks first; timbre fiscal per sale (v1.4.1)', () {
    final data = {
      '/warehouses': '[{"id":"w1","name":"Dépôt Principal","is_active":1}]',
      '/customers': '[{"id":"c1","name":"Café Majestic","customer_type":"company"},'
          '{"id":"c2","name":"Mongi Sassi","customer_type":"individual"}]',
      '/products': '[{"id":"p1","name":"Huile","price":"10","vat_rate":"19","is_active":1,"current_stock":50}]',
      'POST /sales': '{"id":"n1","number":"FAC-2026-0100","subtotal_ht":"10","total_vat":"1.9","stamp_duty":"0","total":"11.9"}',
    };
    final discardSale = find.text('Discard this sale?');
    final stampSwitch = find.byKey(const ValueKey('stamp-duty-switch'));
    Finder total(double v) =>
        find.descendant(of: find.byType(AppTotalsBar), matching: find.text(formatDT(v)));
    final totalsStamp = find.descendant(
        of: find.byType(AppTotalsBar), matching: find.text('Stamp duty (timbre fiscal)'));

    Future<ProviderContainer> openOver(WidgetTester tester, String base, String form,
        {UserEntity? user, Size size = const Size(412, 1400)}) async {
      final c = await _open(tester, user ?? admin, base, lists: data, size: size);
      c.read(routerProvider).push(form);
      await _settle(tester);
      return c;
    }

    Future<void> addProduct(WidgetTester tester) async {
      await tester.tap(find.byWidgetPredicate((w) => w is AppFilledDropdown));
      await _settle(tester);
      await tester.tap(find.textContaining('Huile ·').last);
      await _settle(tester);
      await tester.tap(find.text('Add'));
      await _settle(tester);
    }

    Future<void> pickCustomer(WidgetTester tester, String name) async {
      await tester.tap(find.text('Customer'));
      await _settle(tester);
      await tester.tap(find.text(name).last);
      await _settle(tester);
    }

    testWidgets('New sale with nothing changed closes without asking', (tester) async {
      final c = await openOver(tester, '/sales', '/sales/new');
      expect(find.text('Confirm sale'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await _settle(tester);
      expect(discardSale, findsNothing);
      expect(_location(c), '/sales');
    });

    testWidgets('New sale with a product asks "Discard this sale?" on × and on Android Back',
        (tester) async {
      final c = await openOver(tester, '/sales', '/sales/new');
      await addProduct(tester);
      expect(find.text('Huile'), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await _settle(tester);
      expect(discardSale, findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await _settle(tester);
      expect(find.text('Huile'), findsOneWidget, reason: 'Keep editing stays on the sale');

      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(discardSale, findsOneWidget, reason: 'Android Back asks too');
      await tester.tap(find.text('Discard'));
      await _settle(tester);
      expect(discardSale, findsNothing);
      expect(find.text('Confirm sale'), findsNothing);
      expect(_location(c), '/sales');
    });

    testWidgets('confirming a sale leaves without asking', (tester) async {
      await openOver(tester, '/sales', '/sales/new');
      await pickCustomer(tester, 'Café Majestic');
      await addProduct(tester);
      await tester.tap(find.text('Confirm sale'));
      await _settle(tester);
      expect(discardSale, findsNothing);
      expect(find.text('Confirm sale'), findsNothing);
    });

    for (final (name, base, form, type) in [
      ('customer', '/customers', '/customers/new', 'Café du Port'),
      ('supplier', '/suppliers', '/suppliers/new', 'Sotupa'),
      ('product', '/products', '/products/new', 'Farine 1 kg'),
    ]) {
      testWidgets('$name form: no question untouched, "Discard your changes?" once typed',
          (tester) async {
        final c = await openOver(tester, base, form);
        await tester.binding.handlePopRoute();
        await _settle(tester);
        expect(find.text('Discard your changes?'), findsNothing);
        expect(_location(c), base);

        c.read(routerProvider).push(form);
        await _settle(tester);
        await tester.enterText(find.byType(TextField).first, type);
        await tester.pump();
        await tester.binding.handlePopRoute();
        await _settle(tester);
        expect(find.text('Discard your changes?'), findsOneWidget);
        await tester.tap(find.text('Discard'));
        await _settle(tester);
        expect(_location(c), base);
      });
    }

    testWidgets('New purchase asks "Discard this purchase?" once something is chosen',
        (tester) async {
      await openOver(tester, '/purchases', '/purchases/new');
      await tester.enterText(find.byType(TextField).first, 'BL-77');
      await tester.pump();
      await tester.tap(find.byTooltip('Close'));
      await _settle(tester);
      expect(find.text('Discard this purchase?'), findsOneWidget);
    });

    testWidgets('a pushed stock movement asks "Discard this movement?" once a quantity is typed',
        (tester) async {
      // Opened from a product, over its page.
      await openOver(tester, '/products', '/products/p1/movement');
      await tester.enterText(find.widgetWithText(TextField, 'Enter quantity'), '5');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.text('Discard this movement?'), findsOneWidget);
    });

    testWidgets('a payment asks "Discard this payment?" once an amount is typed', (tester) async {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final sale = '{"id":"s1","customer_id":"c1","customer_name":"Café Majestic","number":"FAC-2026-0071","subtotal_ht":"20","total_vat":"3.8","stamp_duty":"1.000","total":"24.8","paid":"0","status":"confirmed","created_at":"$today 10:00:00"}';
      data['/sales'] = '[$sale]';
      data['/sales/show'] = '{"sale":$sale,"lines":[]}';
      data['/payments/sale-balance'] = '{"total":24.8,"paid":0,"balance":24.8}';
      addTearDown(() => data..remove('/sales')..remove('/sales/show')..remove('/payments/sale-balance'));
      await openOver(tester, '/sales', '/sales/s1/payment');
      await tester.enterText(find.byType(TextField).first, '10');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.text('Discard this payment?'), findsOneWidget);
    });

    testWidgets('timbre fiscal: ON for a company, OFF for an individual, the user decides',
        (tester) async {
      await openOver(tester, '/sales', '/sales/new');
      await pickCustomer(tester, 'Café Majestic');
      await addProduct(tester);
      expect(tester.widget<Switch>(stampSwitch).value, isTrue);
      expect(totalsStamp, findsOneWidget);
      // 10 excl. VAT + 19 % VAT + 1.000 timbre.
      expect(total(12.9), findsOneWidget);

      await pickCustomer(tester, 'Mongi Sassi');
      expect(tester.widget<Switch>(stampSwitch).value, isFalse);
      expect(totalsStamp, findsNothing);
      expect(total(11.9), findsOneWidget);

      await tester.tap(stampSwitch);
      await _settle(tester);
      expect(tester.widget<Switch>(stampSwitch).value, isTrue);
      expect(totalsStamp, findsOneWidget);
      expect(total(12.9), findsOneWidget);

      _sent.clear();
      await tester.tap(find.text('Confirm sale'));
      await _settle(tester);
      final post = _sent.where((r) => r.method == 'POST' && r.path.endsWith('/sales')).single;
      expect((post.data as Map)['customer_id'], 'c2');
      expect((post.data as Map)['stamp_duty'], isTrue);
    });

    testWidgets('timbre fiscal switched off for a company is sent as false', (tester) async {
      await openOver(tester, '/sales', '/sales/new');
      await pickCustomer(tester, 'Café Majestic');
      await addProduct(tester);
      await tester.tap(stampSwitch);
      await _settle(tester);
      expect(totalsStamp, findsNothing);
      _sent.clear();
      await tester.tap(find.text('Confirm sale'));
      await _settle(tester);
      final post = _sent.where((r) => r.method == 'POST' && r.path.endsWith('/sales')).single;
      expect((post.data as Map)['stamp_duty'], isFalse);
    });

    testWidgets('web: New sale has the timbre switch, OFF for an individual', (tester) async {
      await openOver(tester, '/sales', '/sales/new', size: const Size(1920, 1200));
      await pickCustomer(tester, 'Mongi Sassi');
      expect(tester.widget<Switch>(stampSwitch).value, isFalse);
      await pickCustomer(tester, 'Café Majestic');
      expect(tester.widget<Switch>(stampSwitch).value, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('Stock movement asks before discarding from everywhere (v1.4.2)', () {
    final data = {
      '/warehouses': '[{"id":"w1","name":"Dépôt Principal","is_active":1}]',
      '/products': '[{"id":"p1","name":"Huile","price":"10","vat_rate":"19","is_active":1,"current_stock":50}]',
    };
    final question = find.text('Discard this movement?');
    final qty = find.widgetWithText(TextField, 'Enter quantity');
    Finder tab(String label) => find.descendant(
        of: find.byType(NavigationBar), matching: find.text(label));

    testWidgets('bottom-bar tab: switching tabs asks, Keep editing stays, Discard leaves a fresh form',
        (tester) async {
      final c = await _open(tester, stockManager, '/stock-movement', lists: data);
      // Nothing typed: no question.
      await tester.tap(tab('Home'));
      await _settle(tester);
      expect(question, findsNothing);
      expect(_location(c), '/dashboard');

      await tester.tap(tab('Movements'));
      await _settle(tester);
      await tester.enterText(qty, '5');
      await tester.pump();
      await tester.tap(tab('Stock'));
      await _settle(tester);
      expect(question, findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await _settle(tester);
      expect(_location(c), '/stock-movement');
      expect(find.text('5'), findsOneWidget);

      await tester.tap(tab('Stock'));
      await _settle(tester);
      await tester.tap(find.text('Discard'));
      await _settle(tester);
      expect(_location(c), '/products');

      // The tab kept its page: it comes back empty, and leaves without asking.
      await tester.tap(tab('Movements'));
      await _settle(tester);
      expect(find.text('5'), findsNothing);
      await tester.tap(tab('Home'));
      await _settle(tester);
      expect(question, findsNothing);
      expect(_location(c), '/dashboard');
    });

    testWidgets('bottom-bar tab: Android Back asks before going home', (tester) async {
      final c = await _open(tester, stockManager, '/stock-movement', lists: data);
      await tester.enterText(qty, '3');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(question, findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await _settle(tester);
      expect(_location(c), '/stock-movement');
      await tester.binding.handlePopRoute();
      await _settle(tester);
      await tester.tap(find.text('Discard'));
      await _settle(tester);
      expect(_location(c), '/dashboard');
    });

    testWidgets('bottom-bar tab: the menu asks before opening another section', (tester) async {
      final c = await _open(tester, stockManager, '/stock-movement', lists: data);
      await tester.enterText(qty, '7');
      await tester.pump();
      await tester.tap(find.byTooltip('Open menu'));
      await _settle(tester);
      await tester.tap(find.descendant(of: find.byType(Drawer), matching: find.text('Suppliers')));
      await _settle(tester);
      expect(question, findsOneWidget);
      await tester.tap(find.text('Discard'));
      await _settle(tester);
      expect(_location(c), '/suppliers');
    });

    testWidgets('menu page (admin): ← and Android Back ask; untouched leaves at once', (tester) async {
      final c = await _open(tester, admin, '/stock-movement', lists: data);
      await tester.tap(find.byTooltip('Back'));
      await _settle(tester);
      expect(question, findsNothing);
      expect(_location(c), isNot('/stock-movement'));

      c.read(routerProvider).go('/stock-movement');
      await _settle(tester);
      await tester.enterText(qty, '2');
      await tester.pump();
      await tester.tap(find.byTooltip('Back'));
      await _settle(tester);
      expect(question, findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await _settle(tester);
      expect(_location(c), '/stock-movement');
      expect(find.text('2'), findsOneWidget, reason: 'Keep editing keeps the quantity');

      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(question, findsOneWidget);
      await tester.tap(find.text('Discard'));
      await _settle(tester);
      expect(_location(c), '/dashboard');
    });
  });

  group('Received purchases are locked too (v1.3)', () {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final data = {
      '/purchases': '['
          '{"id":"p1","supplier_id":"f1","warehouse_id":"w1","supplier_name":"Sotupa","number":"BC-2026-0010","subtotal_ht":"100","total_vat":"19","total":"119","paid":"0","status":"received","created_at":"$today 10:00:00"},'
          '{"id":"p2","supplier_id":"f2","warehouse_id":"w1","supplier_name":"Délice Danone","number":"BC-2026-0011","subtotal_ht":"50","total_vat":"9.5","total":"59.5","paid":"0","status":"draft","created_at":"$today 09:00:00"}'
          ']',
      '/purchases/show': '{"purchase":{},"lines":[]}',
    };

    testWidgets('a received purchase has Correct, not Edit; a pending one keeps Edit',
        (tester) async {
      await _open(tester, admin, '/purchases', lists: data, size: const Size(1920, 1000));
      await tester.tap(find.text('Sotupa'));
      await _settle(tester);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Correct'), findsOneWidget);
      expect(find.text('Edit notes'), findsOneWidget);
      await tester.tap(find.text('Délice Danone'));
      await _settle(tester);
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Correct'), findsNothing);
    });

    testWidgets('the stock manager cannot Correct (no cancel right)', (tester) async {
      await _open(tester, stockManager, '/purchases', lists: data, size: const Size(1920, 1000));
      await tester.tap(find.text('Sotupa'));
      await _settle(tester);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Correct'), findsNothing);
      expect(find.text('Edit notes'), findsOneWidget);
    });
  });

  group('Purchases: Awaiting delivery counts late orders too (v1.4.3)', () {
    String day(int offset) => DateTime.now()
        .add(Duration(days: offset))
        .toIso8601String()
        .substring(0, 10);
    String row(String id, String supplier, String status, {int? expectedIn}) =>
        '{"id":"$id","supplier_id":"f$id","warehouse_id":"w1","supplier_name":"$supplier",'
        '"number":"BC-2026-00$id","subtotal_ht":"100","total_vat":"19","total":"119","paid":"0",'
        '"status":"$status","created_at":"${day(-9)} 10:00:00"'
        '${expectedIn == null ? '' : ',"expected_date":"${day(expectedIn)}"'}}';
    Map<String, String> data(List<String> rows) => {
      '/purchases': '[${rows.join(',')}]',
      '/purchases/show': '{"purchase":{},"lines":[]}',
    };

    for (final size in const [Size(412, 915), Size(1920, 1000)]) {
      final w = size.width.toInt();
      testWidgets('one late, one on its way, one received: "2 · 1 late" ($w px)',
          (tester) async {
        await _open(tester, stockManager, '/purchases', size: size, lists: data([
          row('11', 'SOTUPRODIS', 'draft', expectedIn: -6),
          row('12', 'Délice Danone', 'draft', expectedIn: 3),
          row('13', 'Sotupa', 'received'),
        ]));
        expect(find.text('Awaiting delivery'), findsOneWidget);
        expect(find.text('2 · 1 late'), findsOneWidget);
        // The filter chips stay as they were.
        expect(find.text('Pending delivery'), findsWidgets);
        expect(find.text('Late delivery'), findsWidgets);
      });

      testWidgets('only the late order: "1 · 1 late", not 0 ($w px)', (tester) async {
        await _open(tester, admin, '/purchases', size: size, lists: data([
          row('11', 'SOTUPRODIS', 'draft', expectedIn: -6),
          row('13', 'Sotupa', 'received'),
        ]));
        expect(find.text('1 · 1 late'), findsOneWidget);
      });
    }

    testWidgets('none late: just the count; cancelled and received not counted',
        (tester) async {
      await _open(tester, admin, '/purchases', size: const Size(1920, 1000), lists: data([
        row('12', 'Délice Danone', 'draft', expectedIn: 3),
        row('14', 'Sotupa', 'draft'),
        row('13', 'Emballages', 'received'),
        row('15', 'Café Bon', 'cancelled', expectedIn: -6),
      ]));
      final card = find.ancestor(
        of: find.text('Awaiting delivery'),
        matching: find.byWidgetPredicate((w) => w is Semantics || w is Column),
      ).first;
      expect(find.descendant(of: card, matching: find.text('2')), findsOneWidget);
      expect(find.textContaining('late'), findsNothing);
    });

    testWidgets('French: "En attente de livraison" and "1 · 1 en retard"', (tester) async {
      final fr = lookupAppLocalizations(const Locale('fr'));
      expect(fr.awaitingDelivery, 'En attente de livraison');
      expect(fr.awaitingDeliveryLate(1, 1), '1 · 1 en retard');
      final en = lookupAppLocalizations(const Locale('en'));
      expect(en.awaitingDeliveryLate(2, 1), '2 · 1 late');
    });
  });

  group('Follow-ups cards', () {
    final data = {
      '/predictions/customers': '['
          '{"customer_id":"c1","name":"Supérette Ennour","balance":626.75,"credit_limit":9000,"days_since_purchase":1,"never_purchased":false,"over_credit_limit":false,"overdue_count":1,"overdue_amount":56.58,"days_late":1,"score":11},'
          '{"customer_id":"c2","name":"Mongi Sassi","balance":1.87,"credit_limit":0,"days_since_purchase":0,"never_purchased":false,"over_credit_limit":false,"overdue_count":0,"overdue_amount":0,"days_late":0,"score":0}'
          ']',
    };

    for (final size in const [Size(412, 915), Size(1440, 900)]) {
      testWidgets('owes, overdue and days late; no score (${size.width.toInt()} px)',
          (tester) async {
        await _open(tester, admin, '/insights', lists: data, size: size);
        Finder tab() => find.byType(TabBar).evaluate().isEmpty
            ? find.text('Follow-ups').first
            : find.descendant(of: find.byType(TabBar), matching: find.text('Follow-ups'));
        await tester.tap(tab());
        await _settle(tester);
        expect(find.textContaining('Owes ${formatDT(626.75)} · ${formatDT(56.58)} overdue, 1 day late'), findsOneWidget);
        expect(find.textContaining('Owes ${formatDT(1.87)} · not due yet'), findsOneWidget);
        // The score only sorts: never shown. The overdue customer comes first.
        expect(find.text('Score'), findsNothing);
        expect(find.text('11'), findsNothing);
        expect(tester.getTopLeft(find.text('Supérette Ennour')).dy,
            lessThan(tester.getTopLeft(find.text('Mongi Sassi')).dy));
      });
    }
  });

  group('Admin keeps everything', () {
    test('bar is Home, Sales, Stock, Customers, More; Movements is in More',
        () {
      expect(visibleTabs(admin),
          ['/dashboard', '/sales', '/products', '/customers', moreRoute]);
      expect(
          navItems(NavGroup.inventory, admin).map((d) => d.route),
          containsAll(['/stock-movement', '/warehouses']));
    });
  });
}
