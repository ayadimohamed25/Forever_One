import 'package:dartz/dartz.dart' show Either, Left;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/errors/failures.dart';
import 'package:foreverone/core/network/api_client.dart';
import 'package:foreverone/features/auth/presentation/providers/auth_provider.dart';
import 'package:foreverone/features/finance/data/datasources/payment_remote_datasource.dart';
import 'package:foreverone/features/finance/data/repositories/payment_repository_impl.dart';
import 'package:foreverone/features/finance/domain/entities/balance_entity.dart';
import 'package:foreverone/features/finance/presentation/pages/payment_page.dart';
import 'package:foreverone/features/finance/presentation/providers/payment_provider.dart';
import 'package:foreverone/features/sales/presentation/pages/create_sale_page.dart';
import 'package:foreverone/features/stock/presentation/pages/stock_movement_page.dart';
import 'package:foreverone/l10n/app_localizations.dart';

/// Refuses every payment, like the server above the balance.
class _Refusing extends PaymentRepositoryImpl {
  _Refusing() : super(PaymentRemoteDatasource(Dio()));

  @override
  Future<Either<Failure, BalanceEntity>> getSaleBalance(String saleId) async =>
      Left(ServerFailure('AMOUNT_ABOVE_BALANCE'));
}

/// The balance is loaded; pay() is refused.
class _Notifier extends PaymentNotifier {
  _Notifier(Ref ref)
    : super(_Refusing(), ref.read(recordPaymentUseCaseProvider)) {
    state = _loaded;
  }
  static const _loaded = PaymentState(
    balance: BalanceEntity(total: 100, paid: 0, balance: 100),
  );
  int sent = 0;

  @override
  Future<void> loadSaleBalance(String saleId) async => state = _loaded;

  @override
  Future<void> pay({
    String? saleId,
    String? purchaseId,
    required double amount,
    required String method,
  }) async {
    sent++;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    state = PaymentState(balance: state.balance, error: 'AMOUNT_ABOVE_BALANCE');
  }
}

Widget _app(
  Widget home, [
  List<Override> overrides = const [],
  String locale = 'en',
]) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: Locale(locale),
    home: home,
  ),
);

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => null,
        );
  });

  testWidgets('a refused payment keeps the amount, says why, and a double '
      'tap sends it once', (tester) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late _Notifier notifier;
    await tester.pumpWidget(
      _app(const PaymentPage(saleId: 's1', party: 'Client'), [
        paymentProvider.overrideWith((ref) => notifier = _Notifier(ref)),
      ]),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(EditableText).first, '5000');
    await tester.pump();
    final button = find.text('Record payment').last;
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 200));
    expect(notifier.sent, 1);
    expect(find.text('5000'), findsOneWidget);
    expect(find.text('This is more than what is left to pay.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  for (final width in [1440.0, 412.0]) {
    testWidgets('new sale shows the chosen warehouse\'s stock and follows a '
        'change of warehouse (${width.toInt()} px)', (tester) async {
      tester.view.physicalSize = Size(width, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final server = _Server();
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(
        _app(const CreateSalePage(), [
          apiClientProvider.overrideWithValue(server.client),
        ]),
      );
      await tester.pumpAndSettle();
      Future<void> tapText(String text) async {
        await tester.tap(find.text(text).last);
        await tester.pumpAndSettle();
      }

      // 10 in Principal, 3 in Sakiet, 13 in all.
      await tapText(l10n.selectWarehouse);
      await tapText('Principal');
      await tapText(l10n.selectProduct);
      await tester.tap(find.textContaining('Harissa ·').last);
      await tester.pumpAndSettle();
      expect(find.text(l10n.inStockN(10)), findsOneWidget);
      expect(find.text(l10n.inStockN(13)), findsNothing);
      await tester.enterText(find.widgetWithText(TextField, '1').first, '5');
      await tester.pumpAndSettle();
      await tapText(l10n.addAction);
      expect(find.text(l10n.inStockN(10)), findsOneWidget);

      await tapText('Principal');
      await tapText('Sakiet');
      expect(find.text(l10n.inStockN(10)), findsNothing);
      expect(find.text(l10n.onlyNInStock(3)), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Not held there at all: marked, although the shop has some.
      await tapText(l10n.selectProduct);
      expect(find.text('Thon · ${l10n.statusOutOfStock}'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [1280.0, 412.0]) {
    for (final locale in ['en', 'fr']) {
      group('stock movement, ${width.toInt()} px, $locale:', () {
        late _Server server;
        late AppLocalizations l10n;

        Future<void> open(WidgetTester tester) async {
          tester.view.physicalSize = Size(width, 1500);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          server = _Server();
          l10n = await AppLocalizations.delegate.load(Locale(locale));
          await tester.pumpWidget(
            _app(const StockMovementPage(initialProductId: 'p1'), [
              apiClientProvider.overrideWithValue(server.client),
            ], locale),
          );
          await tester.pumpAndSettle();
        }

        Future<void> choose(WidgetTester tester, int field, String name) async {
          await tester.tap(
            find.byType(DropdownButtonFormField<String>).at(field),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(name).last);
          await tester.pumpAndSettle();
        }

        Future<void> type(WidgetTester tester, int field, String text) async {
          await tester.enterText(find.byType(EditableText).at(field), text);
          await tester.pumpAndSettle();
        }

        Future<void> record(WidgetTester tester) async {
          await tester.tap(find.text(l10n.recordMovement).last);
          await tester.pumpAndSettle(const Duration(milliseconds: 100));
        }

        testWidgets('a transfer names both warehouses and stops above the '
            'source stock', (tester) async {
          await open(tester);
          await tester.tap(find.text(l10n.transfer).first);
          await tester.pumpAndSettle();
          await choose(tester, 1, 'Principal');
          await type(tester, 0, '11');
          await choose(tester, 2, 'Sakiet');
          expect(find.text(l10n.onlyInThisWarehouse(10)), findsOneWidget);
          await record(tester);
          expect(server.sent, isEmpty, reason: 'more than the source holds');

          await type(tester, 0, '4');
          expect(find.text(l10n.inThisWarehouse(10)), findsOneWidget);
          await record(tester);
          expect(server.sent.single, {
            'product_id': 'p1',
            'warehouse_id': 'w1',
            'type': 'transfer',
            'quantity': 4,
            'to_warehouse_id': 'w2',
            'note': null,
          });
          expect(
            find.text(l10n.transferRecorded('Principal', 'Sakiet', 6, 4)),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await tester.pump(const Duration(seconds: 10));
        });

        testWidgets('a correction shows its effect and needs a reason', (
          tester,
        ) async {
          await open(tester);
          await tester.tap(find.text(l10n.correction).first);
          await tester.pumpAndSettle();
          await choose(tester, 1, 'Principal');
          await type(tester, 0, '10');
          expect(find.text(l10n.correctionNoChange), findsOneWidget);
          await type(tester, 0, '7');
          expect(
            find.text(l10n.correctionPreview(10, 7, '−3')),
            findsOneWidget,
          );
          await record(tester);
          expect(server.sent, isEmpty, reason: 'no reason yet');
          await type(tester, 1, 'Casse');
          await record(tester);
          expect(server.sent.single, {
            'product_id': 'p1',
            'warehouse_id': 'w1',
            'type': 'correction',
            'counted': 7,
            'note': 'Casse',
          });
          await tester.pump(const Duration(seconds: 10));
        });

        testWidgets('+ and − send a signed change', (tester) async {
          await open(tester);
          await tester.tap(find.text(l10n.correction).first);
          await tester.pumpAndSettle();
          await choose(tester, 1, 'Principal');
          await tester.tap(find.text(l10n.correctionRemove));
          await tester.pumpAndSettle();
          await type(tester, 1, 'Perte');
          await type(tester, 0, '11');
          expect(find.text(l10n.onlyInThisWarehouse(10)), findsOneWidget);
          await record(tester);
          expect(server.sent, isEmpty);
          await type(tester, 0, '2');
          expect(
            find.text(l10n.correctionPreview(10, 8, '−2')),
            findsOneWidget,
          );
          await record(tester);
          expect(server.sent.single['change'], -2);
          await type(tester, 1, 'Retrouvé');
          await tester.tap(find.text(l10n.correctionAdd));
          await tester.pumpAndSettle();
          await type(tester, 0, '5');
          await record(tester);
          expect(server.sent.last['change'], 5);
          expect(server.sent.last.containsKey('counted'), isFalse);
          await tester.pump(const Duration(seconds: 10));
        });

        testWidgets('the history says where a transfer went', (tester) async {
          await open(tester);
          expect(
            find.textContaining(l10n.transferTo('Sakiet')),
            findsOneWidget,
          );
          expect(
            find.textContaining(l10n.transferFrom('Principal')),
            findsOneWidget,
          );
          expect(
            find.textContaining('${l10n.correction} · Casse'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        });
      });
    }
  }
}

/// Two warehouses: 10 units in Principal, none in Sakiet.
class _Server {
  _Server() {
    client.dio.interceptors
      ..clear()
      ..add(
        InterceptorsWrapper(
          onRequest: (o, h) =>
              h.resolve(Response(requestOptions: o, data: _answer(o))),
        ),
      );
  }

  final client = ApiClient();
  final sent = <Map<String, dynamic>>[];

  dynamic _answer(RequestOptions o) {
    if (o.method == 'POST') {
      final d = Map<String, dynamic>.from(o.data as Map);
      sent.add(d);
      return {
        'current_stock': 6,
        if (d['type'] == 'transfer') 'destination_stock': 4,
      };
    }
    Map<String, dynamic> move(
      String id,
      String type,
      String at,
      String? other, {
      String kind = 'transfer',
      String? note,
    }) => {
      'id': id,
      'type': type,
      'kind': kind,
      'quantity': 4,
      'note': note,
      'created_at': '2026-12-31 10:00:00',
      'product_name': 'Harissa',
      'warehouse_name': at,
      'other_warehouse_name': other,
    };
    return switch (o.path) {
      '/stock/warehouse' => {
        'stock': o.queryParameters['warehouse_id'] == 'w1'
            ? {'p1': 10, 'p2': 4}
            : {'p1': 3},
      },
      '/products' => [
        {
          'id': 'p1',
          'name': 'Harissa',
          'price': 1,
          'cost': 1,
          'min_threshold': 1,
          'unit': 'unit',
          'is_active': 1,
          'current_stock': 13,
          'vat_rate': 19,
        },
        {
          'id': 'p2',
          'name': 'Thon',
          'price': 1,
          'cost': 1,
          'min_threshold': 1,
          'unit': 'unit',
          'is_active': 1,
          'current_stock': 4,
          'vat_rate': 19,
        },
      ],
      '/warehouses' => [
        {'id': 'w1', 'name': 'Principal', 'is_active': 1},
        {'id': 'w2', 'name': 'Sakiet', 'is_active': 1},
      ],
      '/stock/levels' => {
        'levels': [
          {'warehouse_id': 'w1', 'stock': 10},
          {'warehouse_id': 'w2', 'stock': 0},
        ],
      },
      '/stock/movements' => {
        'movements': [
          move('1', 'out', 'Principal', 'Sakiet'),
          move('2', 'in', 'Sakiet', 'Principal'),
          move(
            '3',
            'out',
            'Principal',
            null,
            kind: 'correction',
            note: 'Casse',
          ),
        ],
      },
      '/customers' => <dynamic>[],
      _ => <String, dynamic>{},
    };
  }
}
