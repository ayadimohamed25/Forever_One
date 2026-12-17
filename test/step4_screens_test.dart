import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:foreverone/l10n/app_localizations.dart';
import 'package:foreverone/l10n/app_localizations_en.dart';
import 'package:foreverone/l10n/app_localizations_fr.dart';
import 'package:foreverone/shared/widgets/app_data_table.dart';
import 'package:foreverone/shared/widgets/app_layout.dart';
import 'package:foreverone/shared/widgets/app_widgets.dart';

typedef _Row = ({String name, bool active});

const _rows = <_Row>[
  (name: 'Dépôt Principal', active: true),
  (name: 'Dépôt Sakiet Ezzit', active: false),
];

Future<void> _pumpTable(WidgetTester tester, {required bool tabChips}) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: AppDataTable<_Row>(
        rows: _rows,
        initialSortColumn: 0,
        phoneTabChips: tabChips,
        tabs: AppTableFilter(label: 'Status', options: [
          AppFilterOption('All'),
          AppFilterOption('Active', (r) => r.active),
        ]),
        columns: [
          AppTableColumn(
            label: 'Warehouse',
            sortValue: (r) => r.name,
            cell: (r) => AppCellText(r.name, strong: true),
          ),
        ],
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  final en = AppLocalizationsEn();
  final fr = AppLocalizationsFr();

  group('Step 4 wording', () {
    test('EN and FR for the new strings', () {
      expect(en.minimumN(15), 'Minimum 15');
      expect(en.unitsOf('palette', 20), 'palette of 20');
      expect(en.productsCount(1), '1 product');
      expect(en.productsCount(17), '17 products');
      expect(en.noSupplier, 'No supplier');
      expect(fr.noSupplier, 'Aucun fournisseur');
      expect(en.hintCategoryName, 'e.g. Canned food');
      expect(fr.hintCategoryName, 'ex. Conserves');
      expect(fr.hintNotes, 'Notes supplémentaires…');
    });
  });

  group('Form field style', () {
    testWidgets('the DT suffix shows on an empty field', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TextField(
              decoration: appFieldDecoration(hint: '0.00', suffix: 'DT')),
        ),
      ));
      expect(find.text('DT'), findsOneWidget);
      expect(find.text('0.00'), findsOneWidget);
    });
  });

  group('Phone list tab chips', () {
    testWidgets('shown by default', (tester) async {
      await _pumpTable(tester, tabChips: true);
      expect(find.textContaining('Active ('), findsOneWidget);
    });

    testWidgets('hidden when the page has its own chips', (tester) async {
      await _pumpTable(tester, tabChips: false);
      expect(find.textContaining('Active ('), findsNothing);
      expect(find.text('Dépôt Sakiet Ezzit'), findsOneWidget);
    });
  });

  group('Detail top bar back', () {
    testWidgets('with nothing to pop, back goes to its parent route',
        (tester) async {
      final router = GoRouter(
        initialLocation: '/categories',
        routes: [
          GoRoute(
              path: '/products',
              builder: (_, _) => const Scaffold(body: Text('Stock page'))),
          GoRoute(
            path: '/categories',
            builder: (_, _) => const Scaffold(
              appBar: AppDetailTopBar(
                  title: 'Categories', backRoute: '/products'),
            ),
          ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Stock page'), findsOneWidget);
    });
  });
}
