// Screenshots of the web layout with real data, into docs/screens_check/web/.
// Not part of the test suite:
//
//   flutter test tool/web_screens_test.dart
//   flutter test tool/web_screens_test.dart --dart-define=ONLY=home,sales
//   flutter test tool/web_screens_test.dart --dart-define=LANG=fr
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
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

const _backend = 'C:/xampp/htdocs/forever-one-backend';
const _php = 'C:/xampp/php/php.exe';
const _fixtures = 'test/fixtures/web';
const _out = 'docs/screens_check/web';
const _only = String.fromEnvironment('ONLY');
// fr: only the pages reached by route (the taps look for English labels).
const _lang = String.fromEnvironment('LANG', defaultValue: 'en');

String _read(String path, String query) {
  final name = '${path.substring(1)}${query.isEmpty ? '' : '_$query'}'
      .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  final file = File('$_fixtures/$name.json');
  if (file.existsSync()) return file.readAsStringSync();
  final r = Process.runSync(
    _php,
    ['tool/fetch_fixture.php', _backend, path, query],
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  if (r.exitCode != 0) {
    stderr.writeln('fixture $path?$query: ${r.stderr}${r.stdout}');
    return '{}';
  }
  file.createSync(recursive: true);
  file.writeAsStringSync(r.stdout as String);
  return r.stdout as String;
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
      200,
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
  final count = finder.evaluate().length;
  await tester.tap(count <= 1 ? finder : finder.at(last ? count - 1 : 0));
  await _settle(tester);
}

final _shots = <_Shot>[
  const _Shot('01_login', '/login', signedOut: true),
  const _Shot('02_signup', '/signup', signedOut: true, height: 1000),
  const _Shot('03_home', '/dashboard', height: 1500),
  _Shot('04_sales', '/sales', then: (t) => _tap(t, find.text('Café Majestic'))),
  _Shot(
    '05_invoice',
    '/sales',
    then: (t) async {
      await _tap(t, find.text('Café Majestic'));
      await _tap(t, find.byTooltip('Open invoice'));
    },
  ),
  _Shot(
    '06_payment',
    '/sales',
    then: (t) async {
      await _tap(t, find.text('Overdue 3'));
      await _tap(t, find.text('Restaurant Le Golfe'));
      await _tap(t, find.text('Record payment'));
    },
  ),
  _Shot(
    '07_new_sale',
    '/sales',
    then: (t) async {
      await _tap(t, find.text('New sale'));
      await _tap(t, find.text('Select a customer'));
      await _tap(t, find.text('Café Majestic'), last: true);
      await _tap(t, find.text('Select a product'));
      await _tap(t, find.textContaining("Huile d'olive"), last: true);
      await _tap(t, find.text('Add'));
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
      await _tap(t, find.byTooltip('Open product'));
    },
  ),
  _Shot(
    '10_new_product',
    '/products',
    height: 1600,
    then: (t) => _tap(t, find.text('New product')),
  ),
  _Shot('11_categories', '/categories'),
  _Shot('12_warehouses', '/warehouses'),
  _Shot('13_movements', '/stock-movement'),
  _Shot(
    '14_customers',
    '/customers',
    then: (t) => _tap(t, find.text('Café Majestic')),
  ),
  _Shot(
    '15_customer',
    '/customers',
    height: 1200,
    then: (t) async {
      await _tap(t, find.text('Café Majestic'));
      await _tap(t, find.byTooltip('Open customer'));
    },
  ),
  _Shot(
    '16_new_customer',
    '/customers',
    height: 1300,
    then: (t) => _tap(t, find.text('New customer')),
  ),
  _Shot('17_purchases', '/purchases'),
  _Shot(
    '18_new_purchase',
    '/purchases',
    then: (t) async {
      await _tap(t, find.text('New purchase'));
      await _tap(t, find.text('Select a supplier'));
      await _tap(t, find.text('SOTUPRODIS Sfax'), last: true);
      await _tap(t, find.text('Add a product'));
      await _tap(t, find.textContaining('Café moulu'), last: true);
    },
  ),
  _Shot(
    '18b_purchase',
    '/purchases',
    then: (t) async {
      await _tap(t, find.text('SOTUPRODIS Sfax'));
    },
  ),
  _Shot('19_suppliers', '/suppliers'),
  _Shot(
    '20_supplier',
    '/suppliers',
    height: 1200,
    then: (t) async {
      await _tap(t, find.text('SOTUPRODIS Sfax'));
      await _tap(t, find.byTooltip('Open supplier'));
    },
  ),
  _Shot(
    '20b_new_supplier',
    '/suppliers',
    height: 1300,
    then: (t) => _tap(t, find.text('New supplier')),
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
      await _tap(t, find.text('Gallery'));
      await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    },
  ),
  _Shot('25_users', '/users'),
  _Shot(
    '25b_new_user',
    '/users',
    height: 1200,
    then: (t) => _tap(t, find.text('New user')),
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
    then: (t) => _tap(t, find.text('New category')),
  ),
  _Shot(
    '29_new_warehouse',
    '/warehouses',
    then: (t) => _tap(t, find.text('New warehouse')),
  ),
];

void main() {
  setUpAll(_loadFonts);

  for (final width in [1440.0, 1280.0]) {
    for (final shot in _shots) {
      if (_only.isNotEmpty && !_only.split(',').any(shot.name.contains)) {
        continue;
      }
      if (_lang != 'en' && shot.then != null) continue;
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
        container.read(routerProvider).go(shot.route);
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
