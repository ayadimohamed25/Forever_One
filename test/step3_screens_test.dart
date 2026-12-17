import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/l10n/app_localizations.dart';
import 'package:foreverone/l10n/app_localizations_en.dart';
import 'package:foreverone/l10n/app_localizations_fr.dart';
import 'package:foreverone/shared/widgets/app_data_table.dart';
import 'package:foreverone/shared/widgets/app_form_kit.dart';

Widget _app(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

typedef _Row = ({String name, double total, DateTime date});

void main() {
  final en = AppLocalizationsEn();
  final fr = AppLocalizationsFr();

  group('Step 3 wording', () {
    test('EN and FR for the new strings', () {
      expect(en.recordThePayment, 'Record payment');
      expect(en.salesCount(1), '1 sale');
      expect(en.salesCount(67), '67 sales');
      expect(en.overdueDays(12), 'Overdue · 12 days');
      expect(fr.overdueDays(12), 'En retard · 12 jours');
      expect(en.onlyNInStock(7), 'Only 7 in stock');
      expect(fr.onlyNInStock(7), 'Plus que 7 en stock');
      expect(en.inStockN(22), '22 in stock');
      expect(fr.customerOwes('5 DT'), 'Doit 5 DT');
      expect(fr.sortNewestFirst, "plus récent d'abord");
    });
  });

  group('Form kit (New sale / New purchase)', () {
    testWidgets('stepper: minus stops at 1, plus adds one', (tester) async {
      var value = 1;
      await tester.pumpWidget(_app(StatefulBuilder(
        builder: (context, set) => AppQtyStepper(
            value: value, onChanged: (v) => set(() => value = v)),
      )));
      await tester.tap(find.byTooltip('Decrease'));
      await tester.pump();
      expect(value, 1);
      await tester.tap(find.byTooltip('Increase'));
      await tester.pump();
      expect(value, 2);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('totals bar: three figures and the button', (tester) async {
      var pressed = false;
      await tester.pumpWidget(_app(Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AppTotalsBar(
            subtotal: 116.7,
            vat: 22.17,
            total: 138.87,
            buttonLabel: 'Confirm sale',
            onPressed: () => pressed = true,
          ),
        ],
      )));
      expect(find.textContaining('116.70'), findsOneWidget);
      expect(find.textContaining('22.17'), findsOneWidget);
      expect(find.textContaining('138.87'), findsOneWidget);
      await tester.tap(find.text('Confirm sale'));
      expect(pressed, isTrue);
    });

    testWidgets('totals bar shows a spinner while saving', (tester) async {
      await tester.pumpWidget(_app(const Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AppTotalsBar(
            subtotal: 0,
            vat: 0,
            total: 0,
            buttonLabel: 'Confirm sale',
            onPressed: null,
            loading: true,
          ),
        ],
      )));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Confirm sale'), findsNothing);
    });

    testWidgets('line card: stepper and remove', (tester) async {
      var qty = 5;
      var removed = false;
      await tester.pumpWidget(_app(StatefulBuilder(
        builder: (context, set) => AppFormLineCard(
          name: 'Concentré de tomate 800 g',
          detail: '4.90 DT excl. VAT',
          quantity: qty,
          onQuantity: (v) => set(() => qty = v),
          total: 29.16,
          onRemove: () => removed = true,
        ),
      )));
      await tester.tap(find.byTooltip('Increase'));
      await tester.pump();
      expect(qty, 6);
      await tester.tap(find.byTooltip('Remove line'));
      expect(removed, isTrue);
    });
  });

  group('Phone list header', () {
    final rows = <_Row>[
      (name: 'Snack Chez Ali', total: 151.63, date: DateTime(2026, 12, 2)),
      (name: 'Café Majestic', total: 38.99, date: DateTime(2026, 12, 1)),
    ];

    testWidgets('title with a count pill, and the sort line', (tester) async {
      tester.view.physicalSize = const Size(412, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(AppDataTable<_Row>(
        rows: rows,
        phoneTitle: 'Sales',
        phoneCount: en.salesCount(rows.length),
        initialSortColumn: 1,
        columns: [
          AppTableColumn(
            label: 'Customer',
            sortValue: (r) => r.name,
            cell: (r) => AppCellText(r.name, strong: true),
          ),
          AppTableColumn(
            label: 'Date',
            sortValue: (r) => r.date,
            cell: (r) => AppCellText('${r.date.day}'),
          ),
        ],
      )));
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsOneWidget);
      expect(find.text('2 sales'), findsOneWidget);
      expect(find.textContaining('Date'), findsWidgets);
    });
  });
}
