import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverone/core/utils/formatters.dart';
import 'package:foreverone/features/auth/presentation/pages/login_page.dart';
import 'package:foreverone/features/notifications/presentation/pages/notifications_page.dart';
import 'package:foreverone/features/notifications/presentation/providers/notification_provider.dart';
import 'package:foreverone/l10n/app_localizations.dart';
import 'package:foreverone/l10n/app_localizations_en.dart';
import 'package:foreverone/l10n/app_localizations_fr.dart';
import 'package:foreverone/shared/widgets/app_status_pill.dart';

NotificationItem _n(NotificationType type,
        {String severity = 'warning', int? days, String title = 'X'}) =>
    NotificationItem(
      type: type,
      severity: severity,
      entity: 'product',
      entityId: '1',
      title: title,
      value: 10,
      threshold: 15,
      days: days,
    );

void main() {
  final en = AppLocalizationsEn();
  final fr = AppLocalizationsFr();

  group('Notifications grouping (Stitch order)', () {
    test('out of stock, low stock, overdue, late deliveries, then the rest',
        () {
      final groups = notificationGroups([
        _n(NotificationType.pendingDelivery, days: 3, title: 'upcoming'),
        _n(NotificationType.overduePayment, days: 12),
        _n(NotificationType.lowStock),
        _n(NotificationType.pendingDelivery, days: -6, title: 'late'),
        _n(NotificationType.outOfStock, severity: 'critical'),
        _n(NotificationType.supplierPaymentDue, days: 2),
      ], en);
      expect(groups.map((g) => g.title).toList(), [
        'Out of stock',
        'Low stock',
        'Overdue customer payments',
        'Late deliveries',
        en.notifSupplierPaymentsDue,
        en.notifPendingDeliveries,
      ]);
      expect(groups[3].items.single.title, 'late');
      expect(groups.last.items.single.title, 'upcoming');
    });

    test('status colours follow the fixed rule (late delivery is red)', () {
      final groups = notificationGroups([
        _n(NotificationType.outOfStock),
        _n(NotificationType.lowStock),
        _n(NotificationType.overduePayment, days: 3),
        _n(NotificationType.pendingDelivery, days: -1),
      ], en);
      expect(groups.map((g) => g.tone).toList(), [
        AppStatusTone.danger,
        AppStatusTone.warning,
        AppStatusTone.danger,
        AppStatusTone.danger,
      ]);
    });

    test('empty groups are left out', () {
      expect(notificationGroups([_n(NotificationType.lowStock)], en).length, 1);
      expect(notificationGroups(const [], en), isEmpty);
    });
  });

  group('Wording', () {
    test('a late delivery says when it was expected and how late', () {
      final expected = DateUtils.dateOnly(DateTime.now())
          .subtract(const Duration(days: 7));
      expect(
          notificationDetail(
              _n(NotificationType.pendingDelivery, days: -7), en),
          'expected ${formatDate(expected)}, 7 days late');
    });

    test('singular days and payments read correctly in both languages', () {
      expect(en.notifDaysOverdue(1), '1 day overdue');
      expect(en.notifDaysOverdue(9), '9 days overdue');
      expect(fr.notifDaysOverdue(1), '1 jour de retard');
      expect(en.overduePayments(1), '1 overdue payment');
      expect(en.overduePayments(9), '9 overdue payments');
      expect(fr.overduePayments(0), 'Aucun paiement en retard');
      expect(fr.notifStockLeft('0', '15'), 'Reste 0 · minimum 15');
    });
  });

  group('Login (Stitch)', () {
    Widget wrap(Locale locale) => ProviderScope(
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const LoginPage(),
          ),
        );

    testWidgets('brand, tagline, empty fields, EN / FR switch and footer',
        (tester) async {
      await tester.pumpWidget(wrap(const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.text('Forever One'), findsOneWidget);
      expect(find.text('AI operating system for small businesses'),
          findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
      for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
        expect(field.controller!.text, isEmpty);
      }
      expect(find.text('EN'), findsOneWidget);
      expect(find.text('FR'), findsOneWidget);
      expect(find.text('ForeverSoftware © 2026'), findsOneWidget);
    });

    testWidgets('French tagline', (tester) async {
      await tester.pumpWidget(wrap(const Locale('fr')));
      await tester.pumpAndSettle();
      expect(find.text("Le système d'exploitation IA des petites entreprises"),
          findsOneWidget);
      expect(find.text('Adresse e-mail'), findsOneWidget);
    });
  });
}
