import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/features/purchases/presentation/widgets/purchase_status.dart';
import 'package:foreverone/l10n/app_localizations.dart';
import 'package:foreverone/l10n/app_localizations_en.dart';
import 'package:foreverone/l10n/app_localizations_fr.dart';
import 'package:foreverone/shared/widgets/app_detail_kit.dart';
import 'package:foreverone/shared/widgets/app_widgets.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  final en = AppLocalizationsEn();
  final fr = AppLocalizationsFr();
  final today = DateTime(2026, 12, 2, 15);

  group('Purchase status (one per purchase, delivery first)', () {
    AppStatus? st(String status, double total, double paid,
            [DateTime? expected]) =>
        purchaseStatusOf(
          status: status,
          total: total,
          paid: paid,
          expectedDate: expected,
          now: today,
        );

    test('not received: pending, or late once the expected day passed', () {
      expect(st('draft', 100, 0, DateTime(2026, 12, 5)),
          AppStatus.pendingDelivery);
      expect(st('draft', 100, 0, DateTime(2026, 12, 2)),
          AppStatus.pendingDelivery,
          reason: 'due today is not late yet');
      expect(st('draft', 100, 0, DateTime(2026, 11, 26)),
          AppStatus.lateDelivery);
      expect(st('draft', 100, 0), AppStatus.pendingDelivery);
    });

    test('received: to pay, partially paid, paid; cancelled has none', () {
      expect(st('received', 100, 0), AppStatus.toPay);
      expect(st('received', 100, 40), AppStatus.partiallyPaid);
      expect(st('received', 100, 100), AppStatus.paid);
      expect(st('cancelled', 100, 0), isNull);
    });

    test('colours follow the owner rules', () {
      expect(AppStatus.toPay.tone, AppStatusTone.warning);
      expect(AppStatus.partiallyPaid.tone, AppStatusTone.info);
      expect(AppStatus.pendingDelivery.tone, AppStatusTone.info);
      expect(AppStatus.lateDelivery.tone, AppStatusTone.danger);
      expect(AppStatus.paid.tone, AppStatusTone.success);
    });

    test('late sorts as the most urgent', () {
      expect(purchaseStatusRank(AppStatus.lateDelivery),
          greaterThan(purchaseStatusRank(AppStatus.pendingDelivery)));
      expect(purchaseStatusRank(AppStatus.toPay),
          greaterThan(purchaseStatusRank(AppStatus.paid)));
    });
  });

  group('Step 5 wording', () {
    test('EN and FR for the new strings', () {
      expect(en.amountOfLimit('570.05 DT', '6 000.00 DT'),
          '570.05 DT of 6 000.00 DT');
      expect(fr.amountOfLimit('1 DT', '2 DT'), '1 DT sur 2 DT');
      expect(en.purchasesPerMonth, 'Purchases per month');
      expect(fr.purchasesPerMonth, 'Achats par mois');
      expect(en.recentInvoices, 'Recent invoices');
      expect(fr.recentInvoices, 'Factures récentes');
      expect(en.selectSupplier, 'Select a supplier');
      expect(fr.delivery, 'Livraison');
      expect(en.hintBusinessName, 'Business or person name');
      expect(fr.hintSupplierName, 'Nom de la société');
      expect(en.searchCustomers, 'Search by name, phone…');
    });
  });

  group('Detail kit', () {
    testWidgets('a long value goes under its label, left aligned',
        (tester) async {
      await _pump(
        tester,
        Column(children: appDetailRows([
          ('Payment terms', '14 days'),
          ('Bank account (RIB)', 'TN59 1000 6035 0000 1234 5678'),
        ])),
      );
      final label = tester.getTopLeft(find.text('Bank account (RIB)'));
      final value =
          tester.getTopLeft(find.text('TN59 1000 6035 0000 1234 5678'));
      expect(value.dy, greaterThan(label.dy), reason: 'stacked');
      expect(value.dx, label.dx, reason: 'same left edge');
      expect(label.dx, 16, reason: 'not centred');

      final short = tester.getTopLeft(find.text('14 days'));
      final shortLabel = tester.getTopLeft(find.text('Payment terms'));
      expect(short.dy, closeTo(shortLabel.dy, 2), reason: 'same line');
    });

    test('only the last row has no divider', () {
      final rows = appDetailRows([('A', '1'), ('B', '2'), ('C', '3')])
          .cast<AppDetailRow>();
      expect(rows.map((r) => r.last), [false, false, true]);
    });
  });

  testWidgets('segmented control: selected option is navy with white text',
      (tester) async {
    var picked = 'received';
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => AppSegmentedControl<String>(
          options: [
            (value: 'received', label: 'Received', icon: null),
            (value: 'draft', label: 'Pending delivery', icon: null),
          ],
          selected: picked,
          onChanged: (v) => setState(() => picked = v),
        ),
      ),
    );
    Color? colorOf(String label) =>
        tester.widget<Text>(find.text(label)).style?.color;
    expect(colorOf('Received'), Colors.white);
    expect(colorOf('Pending delivery'), isNot(Colors.white));

    await tester.tap(find.text('Pending delivery'));
    await tester.pumpAndSettle();
    expect(picked, 'draft');
    expect(colorOf('Pending delivery'), Colors.white);
  });
}
