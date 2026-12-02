import 'dart:math' as math;

import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:foreverone/core/theme/app_colors.dart';
import 'package:foreverone/core/theme/app_theme.dart';
import 'package:foreverone/features/auth/domain/entities/user_entity.dart';
import 'package:foreverone/features/auth/domain/repositories/auth_repository.dart';
import 'package:foreverone/features/auth/domain/usecases/login_usecase.dart';
import 'package:foreverone/features/auth/presentation/providers/auth_provider.dart';
import 'package:foreverone/features/notifications/presentation/providers/notification_provider.dart';
import 'package:foreverone/l10n/app_localizations.dart';
import 'package:foreverone/l10n/app_localizations_en.dart';
import 'package:foreverone/l10n/app_localizations_fr.dart';
import 'package:foreverone/shared/widgets/app_layout.dart';
import 'package:foreverone/shared/widgets/app_logo.dart';
import 'package:foreverone/shared/widgets/app_widgets.dart';

class _MockRepo extends Mock implements AuthRepository {}

class _SignedIn extends AuthNotifier {
  _SignedIn(AuthRepository repo) : super(LoginUsecase(repo), repo) {
    state = const AuthState(
      status: AuthStatus.authenticated,
      user: UserEntity(
        id: 'u1',
        email: 'admin@demo.com',
        fullName: 'Amira Admin',
        role: 'admin',
        tenantId: 't1',
        companyName: 'Épicerie Test',
        permissions: ['view_dashboard'],
      ),
    );
  }
}

Future<void> _pump(WidgetTester tester, Widget child,
    {PreferredSizeWidget? appBar, Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = const Size(412, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authNotifierProvider.overrideWith((ref) => _SignedIn(_MockRepo())),
      // No network: the bell starts with no alerts.
      notificationProvider.overrideWith((ref) => NotificationNotifier(Dio())),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(appBar: appBar, body: child),
    ),
  ));
  await tester.pump();
}

/// The pill's box decoration.
BoxDecoration _pillDecoration(WidgetTester tester, String label) {
  final box = tester.widget<Container>(find
      .ancestor(of: find.text(label), matching: find.byType(Container))
      .first);
  return box.decoration! as BoxDecoration;
}

void main() {
  group('status pills: one fixed colour per status', () {
    const expected = {
      AppStatus.paid: AppColors.successSoft,
      AppStatus.inStock: AppColors.successSoft,
      AppStatus.active: AppColors.successSoft,
      AppStatus.settled: AppColors.successSoft,
      AppStatus.unpaid: AppColors.warningSoft,
      AppStatus.toPay: AppColors.warningSoft,
      AppStatus.lowStock: AppColors.warningSoft,
      AppStatus.partiallyPaid: AppColors.infoSoft,
      AppStatus.pendingDelivery: AppColors.infoSoft,
      AppStatus.overdue: AppColors.dangerSoft,
      AppStatus.outOfStock: AppColors.dangerSoft,
      AppStatus.lateDelivery: AppColors.dangerSoft,
    };

    for (final e in expected.entries) {
      testWidgets('${e.key.name} uses the right family', (tester) async {
        await _pump(tester, Center(child: AppStatusPill(e.key)));
        final label = e.key.label(AppLocalizationsEn());
        expect(_pillDecoration(tester, label).color, e.value);
      });
    }

    test('the old AppBadge draws Partially paid in blue, like the new pill',
        () {
      expect(AppStatus.partiallyPaid.tone, AppStatusTone.info);
      expect(badgeColors(BadgeTone.info).bg, AppColors.infoSoft);
    });

    test('every status has an English and a French label', () {
      final en = AppLocalizationsEn(), fr = AppLocalizationsFr();
      for (final s in AppStatus.values) {
        expect(s.label(en), isNotEmpty);
        expect(s.label(fr), isNotEmpty);
        expect(s.label(en)[0], s.label(en)[0].toUpperCase(),
            reason: 'sentence case');
      }
      expect(AppStatus.inStock.label(fr), 'En stock');
    });

    test('API values map onto statuses', () {
      expect(AppStatus.fromApi('partial'), AppStatus.partiallyPaid);
      expect(AppStatus.fromApi('Partially paid'), AppStatus.partiallyPaid);
      expect(AppStatus.fromApi('out_of_stock'), AppStatus.outOfStock);
      expect(AppStatus.fromApi('nonsense'), isNull);
    });

    test('pill text reaches 4.5:1 on its fill', () {
      double lum(Color c) {
        double ch(double v) => v <= 0.03928
            ? v / 12.92
            : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
        return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
      }

      for (final t in AppStatusTone.values) {
        final c = statusToneColors(t);
        final a = lum(c.fg), b = lum(c.bg);
        final ratio = (b + 0.05) / (a + 0.05);
        expect(ratio, greaterThan(4.5), reason: t.name);
      }
    });
  });

  group('top bars', () {
    testWidgets('main bar: menu on the left, logo and company, one bell, '
        'no account button', (tester) async {
      await _pump(tester, const SizedBox(), appBar: const AppMainTopBar());
      final menu = find.byTooltip('Open menu');
      expect(menu, findsOneWidget);
      expect(find.byType(AppLogo), findsOneWidget);
      expect(find.text('Forever One'), findsOneWidget);
      expect(find.text('Épicerie Test'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsNothing);
      expect(find.byIcon(Icons.account_circle_outlined), findsNothing);
      expect(tester.getCenter(menu).dx,
          lessThan(tester.getCenter(find.byType(AppLogo)).dx));
    });

    testWidgets('detail bar: back arrow and the title', (tester) async {
      await _pump(tester, const SizedBox(),
          appBar: const AppDetailTopBar(title: 'Customer details'));
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.text('Customer details'), findsOneWidget);
    });

    testWidgets('detail bar for a form: ×, closes', (tester) async {
      await _pump(tester, Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => const Scaffold(
                appBar: AppDetailTopBar(title: 'New customer')),
          )),
          child: const Text('open'),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('New customer'), findsNothing);
    });
  });

  group('lists', () {
    testWidgets('filter chips show counts and report the choice',
        (tester) async {
      String? chosen;
      await _pump(
        tester,
        AppFilterChips<String>(
          options: const [
            AppFilterOption(value: 'all', label: 'All', count: 7),
            AppFilterOption(value: 'unpaid', label: 'Unpaid', count: 6),
          ],
          selected: 'all',
          onSelected: (v) => chosen = v,
        ),
      );
      expect(find.text('All (7)'), findsOneWidget);
      await tester.tap(find.text('Unpaid (6)'));
      expect(chosen, 'unpaid');
      expect(tester.getSize(find.text('Unpaid (6)')).height, lessThan(44));
    });

    testWidgets('list row: initials, title, value and pill', (tester) async {
      var tapped = false;
      await _pump(
        tester,
        Padding(
          padding: const EdgeInsets.all(16),
          child: AppListRow(
            leading: const AppInitialsAvatar('Café Majestic'),
            title: 'Café Majestic',
            subtitle: '74 225 880',
            value: '270.75 DT',
            status: const AppStatusPill(AppStatus.unpaid),
            onTap: () => tapped = true,
          ),
        ),
      );
      expect(find.text('CM'), findsOneWidget);
      expect(find.text('Unpaid'), findsOneWidget);
      await tester.tap(find.text('Café Majestic'));
      expect(tapped, isTrue);
    });

    testWidgets('search field: scan button only when asked, clear once typed',
        (tester) async {
      var scans = 0;
      final typed = <String>[];
      await _pump(
        tester,
        AppSearchField(
            hint: 'Search', onChanged: typed.add, onScan: () => scans++),
      );
      await tester.tap(find.byTooltip('Scan a code'));
      expect(scans, 1);
      expect(find.byTooltip('Clear search'), findsNothing);
      await tester.enterText(find.byType(TextField), 'sem');
      await tester.pump();
      await tester.tap(find.byTooltip('Clear search'));
      expect(typed.last, '');
    });

    testWidgets('summary cards: status tone tints the card', (tester) async {
      await _pump(
        tester,
        const AppSummaryGrid(cards: [
          AppSummaryCard(label: 'Products', value: '17'),
          AppSummaryCard(
              label: 'Low stock', value: '3', tone: AppStatusTone.warning),
        ]),
      );
      final low = tester.widget<Container>(find
          .ancestor(of: find.text('Low stock'), matching: find.byType(Container))
          .last);
      expect((low.decoration! as BoxDecoration).color, AppColors.warningSoft);
    });

    test('the floating button leaves room for the last row', () {
      expect(AppSpacing.fabClearance, greaterThanOrEqualTo(56 + 16));
    });
  });

  group('type and brand', () {
    test('every style is Inter, figures tabular, no other family', () {
      for (final s in [
        AppTheme.headlineLg,
        AppTheme.pageTitle,
        AppTheme.kpi,
        AppTheme.money,
        AppTheme.currencyRow,
        AppTheme.heading(),
      ]) {
        expect(s.fontFamily, 'Inter');
      }
      expect(AppTheme.light.textTheme.bodyMedium!.fontFamily, 'Inter');
      expect(AppTheme.currencyDisplay.fontFeatures,
          contains(const FontFeature.tabularFigures()));
    });

    test('primary is navy, the page neutral', () {
      expect(AppColors.primary, const Color(0xFF0F294A));
      expect(AppColors.canvas, const Color(0xFFF8FAFC));
    });

    testWidgets('the logo renders from its asset', (tester) async {
      await _pump(tester, const Center(child: AppLogo(size: 48)));
      expect(find.bySemanticsLabel('Forever One'), findsOneWidget);
      expect(tester.getSize(find.byType(AppLogo)), const Size(48, 48));
    });
  });

  testWidgets('fixed action button: full width, spinner while saving',
      (tester) async {
    await _pump(
      tester,
      const SizedBox(),
    );
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        bottomNavigationBar:
            AppFixedActionButton(label: 'Save', onPressed: () {}, loading: true),
      ),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    expect(tester.getSize(find.byType(FilledButton)).width, 412 - 32);
  });
}
