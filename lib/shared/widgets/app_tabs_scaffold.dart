import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_destinations.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../l10n/app_localizations.dart';
import 'app_shell.dart';
import 'unsaved_changes.dart';

/// The main tabs (see [visibleTabs]: Home, Sales, Stock, Customers or Movements, More) as a bottom
/// navigation bar on phones. Each tab is a StatefulShellRoute branch,
/// so it keeps its state when you switch away and back. Tabs the user has no
/// permission for are left out. From 840px the sidebar does this job, so
/// the bar is hidden.
class AppTabsScaffold extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const AppTabsScaffold({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authNotifierProvider.select((s) => s.user));
    final sidebar = AppShellScope.maybeOf(context)?.desktop ??
        AppBreakpoints.isDesktopWindow(context);

    // (branch index, icon, selected icon, label) for each permitted tab.
    final tabs = <(int, IconData, IconData, String)>[];
    // Home is a house on every screen (owner's rule; Stitch drew a grid or a
    // shop). The others follow the approved Stitch bar.
    const icons = [
      (Icons.home_outlined, Icons.home),
      (Icons.point_of_sale_outlined, Icons.point_of_sale),
      (Icons.inventory_2_outlined, Icons.inventory_2),
      (Icons.groups_outlined, Icons.groups),
      (Icons.swap_horiz, Icons.swap_horiz),
      (Icons.more_horiz, Icons.more_horiz),
    ];
    final labels = [
      l10n.tabHome,
      l10n.sales,
      l10n.tabStock,
      l10n.customers,
      l10n.tabMovements,
      l10n.moreShort,
    ];
    final shown = visibleTabs(user);
    for (var i = 0; i < tabRoutes.length; i++) {
      if (shown.contains(tabRoutes[i])) {
        tabs.add((i, icons[i].$1, icons[i].$2, labels[i]));
      }
    }

    final current = tabs.indexWhere((t) => t.$1 == navigationShell.currentIndex);
    final showBar = !sidebar && tabs.length >= 2 && current >= 0;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: AppTabRootScope(active: showBar, child: navigationShell),
      bottomNavigationBar: showBar
          ? DecoratedBox(
              // Level 3 sticky bar: white, hairline on top, low shadow.
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: const Border(
                    top: BorderSide(color: AppColors.border)),
                boxShadow: AppColors.barShadow,
              ),
              child: NavigationBar(
                selectedIndex: current,
                onDestinationSelected: (i) async {
                  final branch = tabs[i].$1;
                  // Another tab: a form with changes (Movements) asks first.
                  if (branch != navigationShell.currentIndex &&
                      !await UnsavedChanges.confirmLeaveAny(context)) {
                    return;
                  }
                  // Tapping the current tab again returns it to its root.
                  navigationShell.goBranch(
                    branch,
                    initialLocation: branch == navigationShell.currentIndex,
                  );
                },
                destinations: [
                  for (final t in tabs)
                    NavigationDestination(
                      icon: Icon(t.$2),
                      selectedIcon: Icon(t.$3),
                      label: t.$4,
                      tooltip: t.$4,
                    ),
                ],
              ),
            )
          : null,
    );
  }
}
