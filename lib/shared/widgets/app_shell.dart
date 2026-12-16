import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_destinations.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import 'app_drawer.dart';
import 'app_motion.dart';
import 'web/web_sidebar.dart';

/// Window-size breakpoints (Material 3 window classes).
class AppBreakpoints {
  AppBreakpoints._();

  /// From here the sidebar is permanent instead of a modal drawer.
  static const double sidebar = 840;

  /// From here the web layout (the "Forever One Web" design): its own
  /// sidebar, top bar and page layouts. Below, nothing changes.
  static const double desktop = 1024;

  /// The web layout for pages outside the shell (sign in, sign up).
  static bool isDesktopWindow(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= sidebar;
}

/// Max content widths by page type, so text lines and rows stay readable on
/// wide windows instead of stretching edge to edge.
class AppContentWidth {
  AppContentWidth._();
  static const double list = 880;
  static const double detail = 760;
  static const double form = 720;
  static const double dashboard = 1200;
}

/// Lets pages inside the shell open the navigation and know whether the
/// sidebar is visible (pages hide their menu button when it is).
class AppShellScope extends InheritedWidget {
  final bool sidebarVisible;

  /// The web layout is on (see [AppBreakpoints.desktop]).
  final bool desktop;
  final VoidCallback openNavigation;

  const AppShellScope({
    super.key,
    required this.sidebarVisible,
    required this.openNavigation,
    required super.child,
    this.desktop = false,
  });

  static AppShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppShellScope>();

  @override
  bool updateShouldNotify(AppShellScope old) =>
      old.sidebarVisible != sidebarVisible || old.desktop != desktop;
}

/// Whether [context] is inside the shell's web layout. False on phones and
/// outside the shell (dialogs, tests of a single page).
bool isDesktopLayout(BuildContext context) =>
    AppShellScope.maybeOf(context)?.desktop ?? false;

/// The navigator for detail pages and forms. Phones push over everything (no
/// bottom bar); the web pushes inside the shell, so the sidebar stays.
NavigatorState screenNavigator(BuildContext context) =>
    Navigator.of(context, rootNavigator: !isDesktopLayout(context));

/// The frame around every signed-in screen.
///
///   width < 840   Scaffold(drawer: AppDrawer) + page   (phones, unchanged)
///   width ≥ 840   Row[ AppSidebar(248 | 72 rail), page ]
///   width ≥ 1024  Row[ WebSidebar(264), page ] (web layout)
///
/// Pages keep their own Scaffold and header; they no longer build a drawer.
class AppShell extends ConsumerStatefulWidget {
  final String location;
  final Widget child;

  const AppShell({super.key, required this.location, required this.child});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  /// The user's home: Dashboard for most roles, else their first allowed screen.
  String get _home => homeFor(ref.read(authNotifierProvider).user);

  bool get _onHome {
    // The More tab is not home: Back from it goes home, not out of the app.
    if (Uri.parse(widget.location).path == moreRoute) return false;
    final current = destinationFor(widget.location)?.route;
    return current == null || current == _home;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final sidebarVisible = width >= AppBreakpoints.sidebar;
      final desktop = width >= AppBreakpoints.desktop;

      final page = AppShellScope(
        sidebarVisible: sidebarVisible,
        desktop: desktop,
        openNavigation: () => _scaffoldKey.currentState?.openDrawer(),
        // The one place section navigation animates (see AppSectionSwitcher).
        child: AppSectionSwitcher(
          switchKey: destinationFor(widget.location)?.route,
          child: widget.child,
        ),
      );

      final body = sidebarVisible
          ? Row(
              children: [
                if (desktop)
                  WebSidebar(location: widget.location)
                else
                  AppSidebar(location: widget.location, width: 248),
                Expanded(child: page),
              ],
            )
          : page;

      // Android Back on a top-level screen other than home goes home
      // instead of closing the app.
      return PopScope(
        canPop: _onHome,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          final drawerOpen = _scaffoldKey.currentState?.isDrawerOpen ?? false;
          if (drawerOpen) {
            _scaffoldKey.currentState?.closeDrawer();
            return;
          }
          context.go(_home);
        },
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.canvas,
          drawer:
              sidebarVisible ? null : AppDrawer(location: widget.location),
          body: body,
        ),
      );
    });
  }
}

/// Marks the root screen of a phone tab (bottom bar visible). Its header
/// becomes a large title on the canvas instead of a white bar with a menu
/// button: navigation is the bottom bar, as on the mobile board.
class AppTabRootScope extends InheritedWidget {
  final bool active;
  const AppTabRootScope({super.key, required this.active, required super.child});

  static bool isActive(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppTabRootScope>()?.active ??
      false;

  @override
  bool updateShouldNotify(AppTabRootScope old) => old.active != active;
}

/// Centres a page body and caps its width (see [AppContentWidth]).
class AppContentFrame extends StatelessWidget {
  final double maxWidth;
  final Widget child;

  const AppContentFrame({
    super.key,
    required this.maxWidth,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
