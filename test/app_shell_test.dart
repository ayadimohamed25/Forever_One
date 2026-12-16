import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:foreverone/features/auth/domain/entities/user_entity.dart';
import 'package:foreverone/features/auth/domain/repositories/auth_repository.dart';
import 'package:foreverone/features/auth/domain/usecases/login_usecase.dart';
import 'package:foreverone/features/auth/presentation/providers/auth_provider.dart';
import 'package:foreverone/core/theme/app_colors.dart';
import 'package:foreverone/l10n/app_localizations.dart';
import 'package:foreverone/shared/widgets/app_drawer.dart';
import 'package:foreverone/shared/widgets/app_page_header.dart';
import 'package:foreverone/shared/widgets/app_shell.dart';
import 'package:foreverone/shared/widgets/web/web_sidebar.dart';
import 'package:foreverone/shared/widgets/web/web_top_bar.dart';

class _MockRepo extends Mock implements AuthRepository {}

/// A signed-in admin, without touching the network or secure storage.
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
        permissions: ['view_dashboard', 'view_products', 'manage_users'],
      ),
    );
  }
}

Future<void> _pumpShell(WidgetTester tester, double width,
    {bool tabRoot = false}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final repo = _MockRepo();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authNotifierProvider.overrideWith((ref) => _SignedIn(repo)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: AppShell(
          location: '/products',
          child: AppTabRootScope(
            active: tabRoot,
            child: Scaffold(
              appBar: const AppPageHeader(
                title: 'Products',
                icon: Icons.inventory_2_outlined,
                color: AppColors.stock,
              ),
              body: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('phone tab screens (large title) keep the menu button; the '
      'drawer shows the user on top and logout at the bottom', (tester) async {
    await _pumpShell(tester, 412, tabRoot: true);
    final menu = find.byTooltip('Open menu');
    expect(menu, findsOneWidget);
    // The button sits left of the large title.
    expect(tester.getCenter(menu).dx,
        lessThan(tester.getTopLeft(find.text('Products')).dx));

    await tester.tap(menu);
    await tester.pumpAndSettle();
    final user = tester.getTopLeft(find.text('Amira Admin')).dy;
    // The first drawer entry is "Home" (the bottom bar may say it too).
    final overview = tester.getTopLeft(find.text('Home').first).dy;
    final logout = tester.getTopLeft(find.text('Logout')).dy;
    expect(user, lessThan(overview));
    expect(logout, greaterThan(overview));
    // Language switch (EN / FR) above the logout button.
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('FR'), findsOneWidget);
    expect(tester.getTopLeft(find.text('EN')).dy, lessThan(logout));
  });

  testWidgets('phones get a menu button and a drawer, no sidebar',
      (tester) async {
    await _pumpShell(tester, 400);
    expect(find.byType(AppSidebar), findsNothing);
    expect(find.byTooltip('Open menu'), findsOneWidget);

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(find.byType(AppDrawer), findsOneWidget);
    // Phone drawer (Stitch): every group open, as an uppercase section
    // label over its items. Only what the user may open is listed, and a
    // group with nothing permitted is hidden.
    expect(find.text('INVENTORY'), findsOneWidget);
    expect(find.text('ADMINISTRATION'), findsOneWidget);
    expect(find.text('PURCHASING'), findsNothing);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Users'), findsOneWidget);
    expect(find.text('Audit log'), findsNothing);
    // Sections keep the sidebar order: Inventory above Administration.
    expect(tester.getTopLeft(find.text('INVENTORY')).dy,
        lessThan(tester.getTopLeft(find.text('ADMINISTRATION')).dy));

    // × in the drawer header closes it.
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('INVENTORY'), findsNothing);
  });

  testWidgets('from 840px the sidebar is permanent and the menu button goes',
      (tester) async {
    await _pumpShell(tester, 1000);
    expect(find.byType(AppSidebar), findsOneWidget);
    expect(find.byTooltip('Open menu'), findsNothing);
    expect(tester.getSize(find.byType(AppSidebar)).width, 248);
  });

  testWidgets('from 1024px the web layout: one fixed sidebar, every section '
      'open, user, language and logout at the foot, one top bar',
      (tester) async {
    await _pumpShell(tester, 1280);
    expect(find.byType(AppSidebar), findsNothing);
    expect(tester.getSize(find.byType(WebSidebar)).width, 264);
    expect(find.byType(WebTopBar), findsOneWidget);
    expect(find.text('INVENTORY'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    // Nothing collapses, and nothing the user may not open is listed.
    expect(find.byTooltip('Collapse sidebar'), findsNothing);
    expect(find.text('PURCHASING'), findsNothing);
    final role = tester.getTopLeft(find.text('Administrator')).dy;
    final language = tester.getTopLeft(find.text('EN')).dy;
    final logout = tester.getTopLeft(find.text('Logout')).dy;
    expect(role, lessThan(language));
    expect(language, lessThan(logout));
    expect(logout, greaterThan(830));
  });

  testWidgets('the sidebar collapses to a 72px rail and back', (tester) async {
    await _pumpShell(tester, 1000);
    await tester.tap(find.byTooltip('Collapse sidebar'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AppSidebar)).width, 72);

    await tester.tap(find.byTooltip('Expand sidebar'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AppSidebar)).width, 248);
  });
}
