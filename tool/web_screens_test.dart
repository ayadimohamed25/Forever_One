// Screenshots of the web layout with real data, into docs/screens_check/web/.
// Not part of the test suite:
//
//   flutter test tool/web_screens_test.dart
//   flutter test tool/web_screens_test.dart --dart-define=ONLY=home,sales
//   flutter test tool/web_screens_test.dart --dart-define=LANG=fr
//   flutter test tool/web_screens_test.dart --dart-define=WIDTHS=840,1023
//
// It prints CUT for every text that does not fit, and in French EN for every
// text still showing the English wording.
//
// The whole app runs at web width; each API call is answered from
// test/fixtures/web/, filled on first use by tool/fetch_fixture.php from the
// local database. Delete that folder to read the database again.
// ignore_for_file: invalid_use_of_visible_for_testing_member, unused_element_parameter
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/di/locale_provider.dart';
import 'package:foreverone/core/network/api_client.dart';
import 'package:foreverone/core/router/app_router.dart';
import 'package:foreverone/features/auth/data/models/user_model.dart';
import 'package:foreverone/features/auth/domain/entities/user_entity.dart';
import 'package:foreverone/features/auth/presentation/providers/auth_provider.dart';
import 'package:foreverone/main.dart';
import 'package:foreverone/shared/widgets/app_logo.dart';
import 'package:foreverone/shared/widgets/app_shell.dart' show AppBreakpoints;
import 'package:foreverone/shared/widgets/app_widgets.dart';
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:foreverone/core/router/screen_routes.dart';

const _backend = 'C:/xampp/htdocs/forever-one-backend';
const _php = 'C:/xampp/php/php.exe';
// ROLE=stock or ROLE=sales: the same pages as that role (its own data and
// permissions, from the local database), into docs/screens_check/roles_check/.
const _role = String.fromEnvironment('ROLE');
const _roleEmails = {
  'stock': 'stock@elbaraka.tn',
  'sales': 'ventes@elbaraka.tn',
};
final _fixtures = _role.isEmpty ? 'test/fixtures/web' : 'test/fixtures/web_$_role';
final _out = _role.isEmpty
    ? 'docs/screens_check/web'
    : 'docs/screens_check/roles_check/$_role';
const _only = String.fromEnvironment('ONLY');
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');
const _widths = String.fromEnvironment('WIDTHS', defaultValue: '1440,1280');

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;
final _en = _arb('en'), _shown = _arb(_lang);

/// The wording(s) on screen for an English label. A trailing count is kept
/// ("Overdue 3"); anything that is not an app string (a name) stays as is.
Set<String> _words(String english) {
  final m = RegExp(r'^(.*?)( \d+)?$').firstMatch(english)!;
  final found = {
    for (final e in _en.entries)
      if (!e.key.startsWith('@') && e.value == m[1])
        '${_shown[e.key]}${m[2] ?? ''}',
  };
  return found.isEmpty ? {english} : found;
}

Finder _label(String english) {
  final words = _words(english);
  return find.byWidgetPredicate((w) => w is Text && words.contains(w.data));
}

Finder _tip(String english) {
  final words = _words(english);
  return find.byWidgetPredicate(
    (w) => w is Tooltip && words.contains(w.message),
  );
}

/// Prints the texts on screen that are cut off, and English ones in French.
void _audit(String shot) {
  final english = {
    for (final e in _en.entries)
      if (!e.key.startsWith('@') &&
          e.value != _shown[e.key] &&
          !_shown.values.contains(e.value))
        e.value as String,
  };
  final seen = <String>{};
  for (final element in find.byType(RichText).evaluate()) {
    final box = element.renderObject;
    if (box is! RenderParagraph || !box.hasSize) continue;
    final text = box.text.toPlainText().trim();
    if (text.isEmpty) continue;
    final cut =
        box.didExceedMaxLines ||
        ((!box.softWrap || box.maxLines == 1) &&
            box.getMaxIntrinsicWidth(double.infinity) > box.size.width + 0.5);
    if (cut && seen.add('c$text')) debugPrint('CUT|$shot|$text');
    if (_lang != 'en' && english.contains(text) && seen.add('e$text')) {
      debugPrint('EN|$shot|$text');
    }
  }
}

String _read(String path, String query) {
  final name = '${path.substring(1)}${query.isEmpty ? '' : '_$query'}'
      .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  final file = File('$_fixtures/$name.json');
  if (file.existsSync()) return file.readAsStringSync();
  final r = Process.runSync(
    _php,
    ['tool/fetch_fixture.php', _backend, path, query],
    environment: {if (_role.isNotEmpty) 'FIXTURE_EMAIL': _roleEmails[_role]!},
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  if (r.exitCode != 0) {
    stderr.writeln('fixture $path?$query: ${r.stderr}${r.stdout}');
    return '{}';
  }
  // A list the role may not read: the app gets what it would get (nothing).
  final out = (r.stdout as String).contains('"error":"FORBIDDEN"') &&
          path == '/warehouses'
      ? '[]'
      : r.stdout as String;
  file.createSync(recursive: true);
  file.writeAsStringSync(out);
  return out;
}

String _first(String list) {
  final data = jsonDecode(_read('/$list', ''));
  final rows = data is List ? data : (data as Map).values.first as List;
  return (rows.first as Map)['id'].toString();
}

/// "Gallery" picks the logo, and the server answers with a sample reading
/// (the OCR itself can't run from a test).
class _Picker extends ImagePickerPlatform {
  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async =>
      XFile.fromData(File(AppLogo.asset).readAsBytesSync(), name: 'scan.png');
}

const _scanned =
    '{"id":"sample","raw_text":"FACTURE\\nTotal TTC 444.77 DT\\n11/12/2026",'
    '"extracted_amount":"444.77","extracted_date":"11/12/2026",'
    '"confidence":82}';

class _Fixtures implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.split('/api/v1').last;
    final body = options.method == 'GET'
        ? _read(path, options.uri.query)
        : path == '/documents/scan'
        ? _scanned
        : '{}';
    return ResponseBody.fromString(
      body,
      // A sign-in is refused, to see the message.
      path == '/auth/login' ? 401 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _SignedIn extends AuthNotifier {
  _SignedIn(super.login, super.repository, UserEntity? user) {
    state = user == null
        ? const AuthState(status: AuthStatus.unauthenticated)
        : AuthState(status: AuthStatus.authenticated, user: user);
  }

  @override
  Future<void> restore() async {}
}

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(
      File(
        'assets/fonts/Inter-$w.ttf',
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  }
  await inter.load();
  final sdk = Platform.environment['FLUTTER_ROOT']!;
  await (FontLoader('MaterialIcons')..addFont(
        File(
          '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ).readAsBytes().then((b) => ByteData.view(b.buffer)),
      ))
      .load();
}

/// A page to photograph: the route, and what to do once it is there.
class _Shot {
  final String name;
  final String route;
  final double height;
  final bool signedOut;
  final Future<void> Function(WidgetTester tester)? then;
  const _Shot(
    this.name,
    this.route, {
    this.height = 900,
    this.signedOut = false,
    this.then,
  });
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(
  WidgetTester tester,
  Finder finder, {
  bool last = false,
}) async {
  // Lists build lazily: what is further down is scrolled to first.
  if (finder.evaluate().isEmpty) {
    final down = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(finder, 200, scrollable: down.last);
    await _settle(tester);
  }
  final count = finder.evaluate().length;
  await tester.tap(count <= 1 ? finder : finder.at(last ? count - 1 : 0));
  await _settle(tester);
}

/// Opens a row's ⋮ menu and picks [english].
Future<void> _menu(
  WidgetTester tester,
  String english, {
  bool last = false,
}) async {
  await _tap(tester, find.byIcon(Icons.more_vert), last: last);
  await _tap(tester, _label(english), last: true);
}

final _shots = <_Shot>[
  const _Shot('01_login', '/login', signedOut: true),
  const _Shot('02_signup', '/signup', signedOut: true, height: 1000),
  const _Shot('03_home', '/dashboard', height: 1500),
  _Shot('04_sales', '/sales', then: (t) => _tap(t, _label('Café Majestic'))),
  _Shot(
    '05_invoice',
    '/sales',
    then: (t) async {
      await _tap(t, _label('Café Majestic'));
      await _tap(t, _tip('Open invoice'));
    },
  ),
  _Shot(
    '06_payment',
    '/sales',
    then: (t) async {
      await _tap(t, _label('Overdue 3'));
      await _tap(t, _label('Restaurant Le Golfe'));
      await _tap(t, _label('Record payment'));
    },
  ),
  _Shot(
    '07_new_sale',
    '/sales',
    then: (t) async {
      await _tap(t, _label('New sale'));
      await _tap(t, _label('Select a customer'));
      await _tap(t, _label('Café Majestic'), last: true);
      await _tap(t, _label('Select a product'));
      await _tap(t, find.textContaining("Huile d'olive"), last: true);
      await _tap(t, _label('Add'));
    },
  ),
  _Shot(
    '08_stock',
    '/products',
    then: (t) => _tap(t, find.textContaining('Concentré de tomate')),
  ),
  _Shot(
    '09_product',
    '/products',
    height: 1200,
    then: (t) async {
      await _tap(t, find.textContaining('Concentré de tomate'));
      await _tap(t, _tip('Open product'));
    },
  ),
  _Shot(
    '10_new_product',
    '/products',
    height: 1600,
    then: (t) => _tap(t, _label('New product')),
  ),
  _Shot('11_categories', '/categories'),
  _Shot('12_warehouses', '/warehouses'),
  _Shot('13_movements', '/stock-movement'),
  _Shot(
    '14_customers',
    '/customers',
    then: (t) => _tap(t, _label('Café Majestic')),
  ),
  _Shot(
    '15_customer',
    '/customers',
    height: 1200,
    then: (t) async {
      await _tap(t, _label('Café Majestic'));
      await _tap(t, _tip('Open customer'));
    },
  ),
  _Shot(
    '16_new_customer',
    '/customers',
    height: 1300,
    then: (t) => _tap(t, _label('New customer')),
  ),
  _Shot('17_purchases', '/purchases'),
  _Shot(
    '18_new_purchase',
    '/purchases',
    then: (t) async {
      await _tap(t, _label('New purchase'));
      await _tap(t, _label('Select a supplier'));
      await _tap(t, _label('SOTUPRODIS Sfax'), last: true);
      await _tap(t, _label('Add a product'));
      await _tap(t, find.textContaining('Café moulu'), last: true);
    },
  ),
  _Shot(
    '18b_purchase',
    '/purchases',
    then: (t) async {
      await _tap(t, _label('SOTUPRODIS Sfax'));
    },
  ),
  _Shot('19_suppliers', '/suppliers'),
  _Shot(
    '20_supplier',
    '/suppliers',
    height: 1200,
    then: (t) async {
      await _tap(t, _label('SOTUPRODIS Sfax'));
      await _tap(t, _tip('Open supplier'));
    },
  ),
  _Shot(
    '20b_new_supplier',
    '/suppliers',
    height: 1300,
    then: (t) => _tap(t, _label('New supplier')),
  ),
  _Shot(
    '21_notifications',
    '/',
    then: (t) => _tap(t, find.byIcon(Icons.notifications_none_outlined)),
  ),
  _Shot('22_insights', '/insights'),
  _Shot('23_copilot', '/ai'),
  _Shot('24_scanner', '/scan'),
  _Shot(
    '24b_scan_review',
    '/scan',
    then: (t) async {
      ImagePickerPlatform.instance = _Picker();
      await _tap(t, _label('Gallery'));
      await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    },
  ),
  _Shot('25_users', '/users'),
  _Shot(
    '25b_new_user',
    '/users',
    height: 1200,
    then: (t) => _tap(t, _label('New user')),
  ),
  _Shot('26_audit', '/audit'),
  _Shot('27_profile', '/profile'),
  _Shot(
    '27b_edit_profile',
    '/profile',
    then: (t) => _tap(t, find.byIcon(Icons.edit_outlined)),
  ),
  _Shot(
    '28_new_category',
    '/categories',
    then: (t) => _tap(t, _label('New category')),
  ),
  _Shot(
    '29_new_warehouse',
    '/warehouses',
    then: (t) => _tap(t, _label('New warehouse')),
  ),
  // ── Side panels not covered above ──
  _Shot(
    '04b_sales_overdue',
    '/sales',
    then: (t) async {
      await _tap(t, _label('Overdue 3'));
      await _tap(t, _label('Restaurant Le Golfe'));
    },
  ),
  // ── v1.3: a confirmed sale is locked (Correct, no Edit); a cancelled one
  // has its credit note PDF; a received purchase is locked, a pending one
  // keeps Edit. Numbers from the demo seed.
  _Shot('04c_sale_confirmed_locked', '/sales',
      then: (t) => _tap(t, _label('FAC-2026-0067'))),
  _Shot('04d_sale_cancelled_credit_note', '/sales',
      then: (t) => _tap(t, _label('FAC-2026-0068'))),
  _Shot('18d_purchase_received_locked', '/purchases',
      then: (t) => _tap(t, _label('BC-2026-0011'))),
  _Shot('18e_purchase_pending_editable', '/purchases',
      then: (t) => _tap(t, _label('BC-2026-0009'))),
  // ── v1.4: the timbre fiscal in the totals, the invoice PDF (and the credit
  // note once cancelled) with Open, Download and Share; Settings > Company.
  _Shot('04e_sale_invoice_documents', '/sales', height: 1500,
      then: (t) async {
        await _tap(t, _label('Partially paid 3'));
        await _tap(t, _label('FAC-2026-0029'));
      }),
  _Shot('04f_sale_cancelled_documents', '/sales', height: 1500,
      then: (t) => _tap(t, _label('FAC-2026-0068'))),
  _Shot('25c_company', '/company', height: 1000),
  _Shot('19b_supplier_panel', '/suppliers',
      then: (t) => _tap(t, _label('SOTUPRODIS Sfax'))),
  _Shot(
    '18c_purchase_page',
    '/purchases',
    height: 1200,
    then: (t) async {
      await _tap(t, _label('SOTUPRODIS Sfax'));
      await _tap(t, _tip('Open invoice'));
    },
  ),
  // ── Edit forms ──
  _Shot('31_edit_sale', '/sales', height: 1200, then: (t) => _menu(t, 'Edit')),
  _Shot('32_edit_purchase', '/purchases',
      height: 1200, then: (t) => _menu(t, 'Edit')),
  _Shot('33_edit_customer', '/customers',
      height: 1300, then: (t) => _menu(t, 'Edit')),
  _Shot('34_edit_supplier', '/suppliers',
      height: 1300, then: (t) => _menu(t, 'Edit')),
  _Shot('35_edit_product', '/products',
      height: 1600, then: (t) => _menu(t, 'Edit')),
  _Shot('36_edit_category', '/categories', then: (t) => _menu(t, 'Edit')),
  _Shot('37_edit_warehouse', '/warehouses', then: (t) => _menu(t, 'Edit')),
  _Shot('38_edit_user', '/users',
      height: 1200, then: (t) => _menu(t, 'Edit', last: true)),
  // ── Empty forms saved: the error messages ──
  _Shot('40_login_errors', '/login',
      signedOut: true, then: (t) => _tap(t, find.byType(FilledButton))),
  _Shot('41_signup_errors', '/signup',
      signedOut: true,
      height: 1100,
      then: (t) => _tap(t, find.byType(FilledButton))),
  _Shot('42_product_errors', '/products', height: 1600, then: (t) async {
    await _tap(t, _label('New product'));
    await _tap(t, find.byType(AppFixedActionButton));
  }),
  _Shot('43_customer_errors', '/customers', height: 1300, then: (t) async {
    await _tap(t, _label('New customer'));
    await _tap(t, find.byType(AppFixedActionButton));
  }),
  // ── Dialogs, menus, pickers, tabs ──
  _Shot('50_delete_sale', '/sales', then: (t) => _menu(t, 'Delete')),
  _Shot('51_delete_purchase', '/purchases', then: (t) => _menu(t, 'Delete')),
  _Shot('52_delete_customer', '/customers', then: (t) => _menu(t, 'Delete')),
  _Shot('53_delete_supplier', '/suppliers', then: (t) => _menu(t, 'Delete')),
  _Shot('54_delete_product', '/products', then: (t) => _menu(t, 'Delete')),
  _Shot('55_delete_category', '/categories', then: (t) => _menu(t, 'Delete')),
  _Shot('56_delete_warehouse', '/warehouses', then: (t) => _menu(t, 'Delete')),
  _Shot('57_delete_user', '/users',
      then: (t) => _menu(t, 'Delete', last: true)),
  _Shot('58_reset_password', '/users',
      then: (t) => _menu(t, 'Reset password', last: true)),
  _Shot('59_change_password', '/profile',
      then: (t) => _tap(t, _label('Change password'))),
  _Shot('60_logout', '/dashboard', then: (t) => _tap(t, _label('Logout'))),
  _Shot('61_leave_form', '/customers', then: (t) async {
    await _tap(t, _label('New customer'));
    await t.enterText(find.byType(TextField).first, 'Café');
    await _tap(t, _label('Home'));
  }),
  _Shot('62_row_menu', '/users',
      then: (t) => _tap(t, find.byIcon(Icons.more_vert), last: true)),
  _Shot('63_date_filter', '/sales',
      then: (t) => _tap(t, find.textContaining('Date'))),
  _Shot('64_customer_picker', '/sales', then: (t) async {
    await _tap(t, _label('New sale'));
    await _tap(t, _label('Select a customer'));
  }),
  _Shot('65_product_picker', '/sales', then: (t) async {
    await _tap(t, _label('New sale'));
    await _tap(t, _label('Select a product'));
  }),
  _Shot('66_supplier_picker', '/purchases', then: (t) async {
    await _tap(t, _label('New purchase'));
    await _tap(t, _label('Select a supplier'));
  }),
  _Shot('67_transfer', '/stock-movement',
      then: (t) => _tap(t, _label('Transfer'))),
  _Shot('68_correction', '/stock-movement',
      then: (t) => _tap(t, _label('Correction'))),
  _Shot('69_dormant', '/insights', then: (t) => _tap(t, _label('Dormant'))),
  _Shot('70_follow_ups', '/insights',
      then: (t) => _tap(t, _label('Follow-ups'))),
  _Shot('71_scan_date', '/scan', then: (t) async {
    ImagePickerPlatform.instance = _Picker();
    await _tap(t, _label('Gallery'));
    await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    await _settle(t);
    await _tap(t, find.byIcon(Icons.calendar_today_outlined));
  }),
  // ── Each page opened by its URL (as after a refresh) ──
  _Shot('72_url_notifications', '/notifications'),
  _Shot('73_url_new_sale', '/sales/new'),
  _Shot('74_url_edit_sale', '/sales/:sales/edit', height: 1200),
  _Shot('75_url_edit_purchase', '/purchases/:purchases/edit', height: 1200),
  _Shot('76_url_sale', '/sales/:sales'),
  _Shot('77_url_payment', '/sales/:sales/payment'),
  _Shot('78_url_customer', '/customers/:customers', height: 1200),
  _Shot('79_url_edit_customer', '/customers/:customers/edit', height: 1300),
  _Shot('80_url_edit_product', '/products/:products/edit', height: 1600),
  _Shot('81_url_edit_profile', '/profile/edit'),
  _Shot('82_url_edit_category', '/categories/:categories/edit'),
  _Shot('83_url_new_warehouse', '/warehouses/new'),
  _Shot('84_url_edit_user', '/users/:users/edit', height: 1200),
  _Shot('85_url_purchase_payment', '/purchases/:purchases/payment'),
  _Shot('86_url_edit_supplier', '/suppliers/:suppliers/edit', height: 1300),
  _Shot(
    '87_url_back',
    '/customers/:customers',
    then: (t) => _tap(t, find.byIcon(Icons.arrow_back)),
  ),
  // ── Leaving an untouched form asks nothing ──
  _Shot('88_leave_untouched', '/sales', then: (t) async {
    await _tap(t, _label('New sale'));
    await _tap(t, _label('Home'));
  }),
  _Shot('89_leave_untouched_edit', '/sales', then: (t) async {
    await _menu(t, 'Edit');
    await _tap(t, _label('Home'));
  }),
];

/// The pages each role can reach, and one the role cannot (opened by its
/// address). Phone widths show the bottom bar on its tab pages.
final _roleShots = <String, List<_Shot>>{
  'stock': [
    const _Shot('01_home', '/dashboard', height: 1500),
    _Shot('02_drawer', '/dashboard', then: (t) => _tap(t, _tip('Open menu'))),
    const _Shot('03_more', '/more', height: 1100),
    const _Shot('04_stock', '/products'),
    const _Shot('05_product', '/products/:products', height: 1200),
    const _Shot('06_movements', '/stock-movement', height: 1300),
    const _Shot('07_categories', '/categories'),
    const _Shot('08_warehouses', '/warehouses'),
    const _Shot('09_suppliers', '/suppliers'),
    const _Shot('10_supplier', '/suppliers/:suppliers', height: 1200),
    const _Shot('11_purchases', '/purchases'),
    const _Shot('12_new_purchase', '/purchases/new', height: 1300),
    const _Shot('13_notifications', '/notifications', height: 1100),
    const _Shot('14_copilot', '/ai'),
    const _Shot('15_insights', '/insights'),
    const _Shot('16_scanner', '/scan'),
    const _Shot('17_profile', '/profile'),
    const _Shot('18_no_access_sales', '/sales'),
    const _Shot('19_no_access_customers', '/customers/new'),
    const _Shot('20_no_access_users', '/users'),
  ],
  'sales': [
    const _Shot('01_home', '/dashboard', height: 1500),
    _Shot('02_drawer', '/dashboard', then: (t) => _tap(t, _tip('Open menu'))),
    const _Shot('03_more', '/more', height: 1100),
    const _Shot('04_sales', '/sales'),
    const _Shot('05_sale', '/sales/:sales', height: 1200),
    const _Shot('06_new_sale', '/sales/new', height: 1300),
    const _Shot('07_customers', '/customers'),
    const _Shot('08_customer', '/customers/:customers', height: 1200),
    const _Shot('09_stock', '/products'),
    const _Shot('10_product', '/products/:products', height: 1200),
    const _Shot('11_categories', '/categories'),
    const _Shot('12_notifications', '/notifications', height: 1100),
    const _Shot('13_copilot', '/ai'),
    const _Shot('14_insights', '/insights'),
    const _Shot('15_profile', '/profile'),
    const _Shot('16_no_access_purchases', '/purchases'),
    const _Shot('17_no_access_suppliers', '/suppliers'),
    const _Shot('18_no_access_movements', '/stock-movement'),
    const _Shot('19_no_access_scan', '/scan'),
    const _Shot('20_no_access_new_product', '/products/new'),
  ],
};

void main() {
  setUpAll(_loadFonts);

  for (final width in _widths.split(',').map(double.parse)) {
    for (final shot in _role.isEmpty ? _shots : _roleShots[_role]!) {
      if (_only.isNotEmpty && !_only.split(',').any(shot.name.contains)) {
        continue;
      }
      // The menu button is the phone's; the web has the sidebar.
      if (shot.name.contains('drawer') && width >= AppBreakpoints.desktop) {
        continue;
      }
      testWidgets('${shot.name} at ${width.toInt()}', (tester) async {
        tester.view.physicalSize = Size(width, shot.height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        debugDisableShadows = false;
        FlutterSecureStorage.setMockInitialValues({});

        final profile =
            jsonDecode(_read('/profile', '')) as Map<String, dynamic>;
        final user = UserModel.fromJson({
          ...profile['user'] as Map<String, dynamic>,
          'permissions': profile['permissions'],
        });
        final client = ApiClient();
        client.dio.httpClientAdapter = _Fixtures();

        final key = GlobalKey();
        late ProviderContainer container;
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: ProviderScope(
              overrides: [
                apiClientProvider.overrideWithValue(client),
                authNotifierProvider.overrideWith(
                  (ref) => _SignedIn(
                    ref.read(loginUsecaseProvider),
                    ref.read(authRepositoryProvider),
                    shot.signedOut ? null : user,
                  ),
                ),
              ],
              child: const MyApp(),
            ),
          ),
        );
        await tester.pump();
        container = ProviderScope.containerOf(
          tester.element(find.byType(MyApp)),
        );
        await container
            .read(localeProvider.notifier)
            .setLocale(const Locale(_lang));
        // ':sales' in a route is the first record of that list.
        container.read(routerProvider).go(
          shot.route.replaceAllMapped(RegExp(r':(\w+)'), (m) => _first(m[1]!)),
        );
        await tester.runAsync(
          () => precacheImage(
            const AssetImage(AppLogo.asset),
            tester.element(find.byType(MyApp)),
          ),
        );
        await _settle(tester);
        if (shot.then != null) {
          await shot.then!(tester);
          await _settle(tester);
        }
        _audit('${shot.name}|${width.toInt()}');
        if (!shot.signedOut) {
          final router = container.read(routerProvider);
          debugPrint(
            'URL|${shot.name}|${width.toInt()}|${topLocation(router)}'
            '|back ${router.canPop()}',
          );
        }

        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          final suffix =
              '${width == 1440 ? '' : '_${width.toInt()}'}'
              '${_lang == 'en' ? '' : '_$_lang'}';
          File('$_out/${shot.name}$suffix.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
        debugDisableShadows = true;
        // Let pending timers (snack bars, pulses) finish.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 30));
      });
    }
  }
}
