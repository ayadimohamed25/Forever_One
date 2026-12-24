import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/locale_provider.dart';
import '../../core/router/app_destinations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../l10n/app_localizations.dart';
import 'app_pressable.dart';
import 'unsaved_changes.dart';

String roleLabelFor(String role, AppLocalizations l10n) {
  switch (role) {
    case 'admin':
      return l10n.roleAdmin;
    case 'finance':
      return l10n.roleFinance;
    case 'stock':
      return l10n.roleStock;
    case 'commercial':
      return l10n.roleCommercial;
    case 'employee':
      return l10n.roleEmployee;
    case 'auditor':
      return l10n.roleAuditor;
    default:
      return role;
  }
}

Future<void> confirmLogout(
    BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.logoutConfirmTitle),
      content: Text(l10n.logoutConfirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: Text(l10n.logoutConfirmAction),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  // Clearing the auth state makes the router redirect to /login.
  await ref.read(authNotifierProvider.notifier).logout();
}

/// The groups shown as collapsible sections, in sidebar order. Overview items
/// sit above them; Account items live in the account block.
const _collapsibleGroups = [
  NavGroup.sales,
  NavGroup.purchasing,
  NavGroup.inventory,
  NavGroup.intelligence,
  NavGroup.admin,
];

String navGroupLabel(NavGroup g, AppLocalizations l10n) {
  switch (g) {
    case NavGroup.sales:
      return l10n.navGroupSales;
    case NavGroup.purchasing:
      return l10n.navGroupPurchasing;
    case NavGroup.inventory:
      return l10n.navGroupInventory;
    case NavGroup.intelligence:
      return l10n.navGroupIntelligence;
    case NavGroup.admin:
      return l10n.navGroupAdmin;
    case NavGroup.overview:
    case NavGroup.account:
      return '';
  }
}

// ═════════════════════════ Shared navigation list ═════════════════════════

/// The drawer's navigation: every group open, as a small uppercase section
/// label over icon rows (the Stitch side drawer). Built from
/// [appDestinations], the same list the router guard uses, so a user never sees
/// an item they can't open (or misses one they can); a group with nothing the
/// user may open is hidden.
class AppNavList extends ConsumerWidget {
  final String location;

  /// Called after navigating (the modal drawer closes itself here).
  final VoidCallback? onNavigated;

  const AppNavList({super.key, required this.location, this.onNavigated});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authNotifierProvider).user;
    final current = destinationFor(location)?.route;

    Future<void> go(AppDestination d) async {
      // Another section: a form with changes (Stock movement) asks first,
      // over the open menu.
      if (d.route != current &&
          !await UnsavedChanges.confirmLeaveAny(context)) {
        return;
      }
      if (!context.mounted) return;
      onNavigated?.call();
      // `go`, not `push`: switching sections replaces the page instead of
      // stacking it, so Back never walks through every screen visited.
      if (d.route != current) context.go(d.route);
    }

    Widget item(AppDestination d) => _FlatItem(
          icon: d.icon,
          label: d.sidebarLabel(l10n),
          selected: d.route == current,
          onTap: () => go(d),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      children: [
        for (final d in navItems(NavGroup.overview, user)) item(d),
        for (final g in _collapsibleGroups)
          if (navItems(g, user).isNotEmpty) ...[
            _SectionLabel(navGroupLabel(g, l10n)),
            for (final d in navItems(g, user)) item(d),
          ],
      ],
    );
  }
}

/// Drawer section label: "SALES", "PURCHASING"… (not a button).
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 12, 6),
        child: Text(label.toUpperCase(),
            style: AppTheme.labelSm.copyWith(color: AppColors.sidebarTextMuted)),
      ),
    );
  }
}

/// A drawer row: icon and label, 48 high. The current screen is outlined
/// and tinted, with a chevron.
class _FlatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FlatItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: AppPressable(
        onTap: onTap,
        selected: selected,
        semanticLabel: label,
        color: selected ? AppColors.sidebarActive : Colors.transparent,
        hoverColor: AppColors.sidebarHover,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: selected
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.sidebarActiveBorder),
                )
              : null,
          child: Row(children: [
            Icon(icon,
                size: 22,
                color: selected
                    ? AppColors.primaryBorder
                    : AppColors.sidebarText),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(
                      size: 15,
                      weight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? Colors.white : AppColors.sidebarText)),
            ),
            if (selected)
              const Icon(Icons.chevron_right,
                  size: 18, color: AppColors.sidebarTextMuted),
          ]),
        ),
      ),
    );
  }
}

// ═════════════════════════ Brand + account ═════════════════════════

class _LangChip extends ConsumerWidget {
  final String code;
  final String label;
  final String current;

  const _LangChip(
      {required this.code, required this.label, required this.current});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = current == code;
    return AppPressable(
      onTap: () => ref.read(localeProvider.notifier).setLocale(Locale(code)),
      selected: selected,
      semanticLabel: label,
      borderRadius: BorderRadius.circular(AppRadius.chip),
      color: selected ? AppColors.primary : Colors.transparent,
      child: SizedBox(
        width: 44,
        height: 32,
        child: Center(
          child: Text(
            label,
            style: AppTheme.font(
              size: 12,
              weight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.sidebarText,
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════ Phone: modal drawer ═════════════════════════

/// The navigation as a modal drawer, on phones. Same
/// ink look and groups as the web sidebar.
class AppDrawer extends StatelessWidget {
  final String location;
  const AppDrawer({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    void close() => Navigator.of(context).pop();
    // Light status bar icons over the navy drawer (dark ones vanished).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Drawer(
      // Stitch: 82% of the phone's width, so "Administrator · company"
      // fits on one line.
      width: (MediaQuery.sizeOf(context).width * 0.82).clamp(280.0, 360.0),
      backgroundColor: AppColors.sidebar,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        // Phones: who is signed in and for which company at the top, the
        // same groups as the web sidebar, then language and logout.
        child: Column(
          children: [
            _DrawerUser(onNavigated: close),
            const Divider(height: 1, color: AppColors.sidebarRule),
            Expanded(
              child: AppNavList(location: location, onNavigated: close),
            ),
            const Divider(height: 1, color: AppColors.sidebarRule),
            const _DrawerFooter(),
          ],
        ),
      ),
    ),
    );
  }
}

/// Drawer top: initials, name, role · company; opens the profile.
class _DrawerUser extends ConsumerWidget {
  final VoidCallback onNavigated;
  const _DrawerUser({required this.onNavigated});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final UserEntity? user = ref.watch(authNotifierProvider).user;
    final detail = [
      if (user != null) roleLabelFor(user.role, l10n),
      if ((user?.companyName ?? '').isNotEmpty) user!.companyName,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      child: AppPressable(
        onTap: () async {
          if (!await UnsavedChanges.confirmLeaveAny(context)) return;
          if (!context.mounted) return;
          onNavigated();
          context.go('/profile');
        },
        semanticLabel: l10n.openProfile,
        hoverColor: AppColors.sidebarHover,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.sidebarActive,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(color: AppColors.sidebarActiveBorder),
              ),
              child: Text(user?.initials ?? '?',
                  style: AppTheme.heading(size: 15, color: Colors.white)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user?.displayName ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.font(
                          size: 15,
                          weight: FontWeight.w600,
                          color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.font(
                          size: 12, color: AppColors.sidebarTextMuted)),
                ],
              ),
            ),
            IconButton(
              onPressed: onNavigated,
              tooltip: l10n.close,
              icon: const Icon(Icons.close, color: AppColors.sidebarText),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Drawer bottom: language (EN / FR) and logout.
class _DrawerFooter extends ConsumerWidget {
  const _DrawerFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    // EN / FR on the left, then Logout as a full-width outlined red button
    // (Stitch side drawer).
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              label: l10n.language,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(color: AppColors.sidebarRule),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  _LangChip(
                      code: 'en', label: 'EN', current: locale.languageCode),
                  _LangChip(
                      code: 'fr', label: 'FR', current: locale.languageCode),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => confirmLogout(context, ref, l10n),
            icon: const Icon(Icons.logout, size: 20),
            label: Text(l10n.logout),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.dangerOnInk,
              backgroundColor: AppColors.dangerOnInkSoft,
              side: const BorderSide(color: AppColors.dangerOnInkBorder),
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }
}
