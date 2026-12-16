import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/locale_provider.dart';
import '../../../core/router/app_destinations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../app_drawer.dart';
import '../app_logo.dart';
import '../app_pressable.dart';
import '../app_shell.dart';

/// Less padding in the narrow sidebar, so long French labels fit.
double _inset(BuildContext context) =>
    MediaQuery.sizeOf(context).width < AppBreakpoints.wideSidebar ? 8 : 12;

/// The one sidebar of the web layout (from 840px): the logo and the company,
/// the sections and icons of the phone drawer, and at the foot the user, the
/// language and Logout, always in the same place. Only the sections scroll.
class WebSidebar extends ConsumerWidget {
  final String location;
  final double width;
  const WebSidebar({super.key, required this.location, this.width = wide});

  static const double wide = 264;
  static const double narrow = 236;

  static const _groups = [
    NavGroup.overview,
    NavGroup.sales,
    NavGroup.purchasing,
    NavGroup.inventory,
    NavGroup.intelligence,
    NavGroup.admin,
  ];

  /// Closes the pages opened over the sections (a detail, a form) so the
  /// chosen section is what shows. Leaving a form asks first. False when the
  /// user stays.
  Future<bool> _closePushed(BuildContext context) async {
    var onForm = false;
    for (final key in sectionNavigatorKeys) {
      key.currentState?.popUntil((r) {
        if (r is PageRoute && r.fullscreenDialog) onForm = true;
        return true;
      });
    }
    if (onForm) {
      final l10n = AppLocalizations.of(context)!;
      final leave = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l10n.leavePageTitle),
          content: Text(l10n.leavePageBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(l10n.leavePage),
            ),
          ],
        ),
      );
      if (leave != true) return false;
    }
    for (final key in sectionNavigatorKeys) {
      key.currentState?.popUntil((r) => r.settings is Page);
    }
    return true;
  }

  Future<void> _open(BuildContext context, String route) async {
    if (!await _closePushed(context)) return;
    if (context.mounted && route != location) context.go(route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authNotifierProvider).user;
    final language = ref.watch(localeProvider).languageCode;
    final current = destinationFor(location)?.route;
    // The city is not part of the company's name here.
    final company = (user?.companyName ?? '').split(' · ').first;

    final nav = <Widget>[];
    for (final group in _groups) {
      final items = navItems(group, user);
      if (items.isEmpty) continue;
      final label = navGroupLabel(group, l10n);
      if (label.isNotEmpty) {
        nav.add(
          Semantics(
            header: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Text(
                label.toUpperCase(),
                style: AppTheme.labelSm.copyWith(
                  color: AppColors.sidebarTextMuted,
                ),
              ),
            ),
          ),
        );
      }
      for (final d in items) {
        nav.add(
          _Item(
            icon: d.icon,
            label: d.sidebarLabel(l10n),
            selected: d.route == current,
            onTap: () => _open(context, d.route),
          ),
        );
      }
    }

    return Container(
      width: width,
      color: AppColors.sidebar,
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 16, 12),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.sidebarActiveBorder),
                    ),
                    child: const AppLogo(size: 34, semanticLabel: null),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Forever One',
                          style: AppTheme.heading(
                            size: 17,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        if (company.isNotEmpty)
                          Text(
                            company,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.font(
                              size: 12,
                              color: AppColors.sidebarText,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(
              height: 1,
              indent: 12,
              endIndent: 12,
              color: AppColors.sidebarRule,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: _inset(context),
                  vertical: 8,
                ),
                children: nav,
              ),
            ),
            const Divider(
              height: 1,
              indent: 12,
              endIndent: 12,
              color: AppColors.sidebarRule,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Item(
                    icon: Icons.person_outline,
                    label: user?.displayName ?? '',
                    detail: roleLabelFor(user?.role ?? '', l10n),
                    selected: location == '/profile',
                    onTap: () => _open(context, '/profile'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: _inset(context)),
                    child: SizedBox(
                      height: 34,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.language_outlined,
                            size: 20,
                            color: AppColors.sidebarText,
                          ),
                          const SizedBox(width: 12),
                          for (final code in const ['en', 'fr'])
                            AppPressable(
                              onTap: () => ref
                                  .read(localeProvider.notifier)
                                  .setLocale(Locale(code)),
                              selected: language == code,
                              semanticLabel:
                                  '${l10n.language}: ${code.toUpperCase()}',
                              hoverColor: AppColors.sidebarHover,
                              color: language == code
                                  ? AppColors.sidebarActive
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              child: SizedBox(
                                width: 36,
                                height: 30,
                                child: Center(
                                  child: Text(
                                    code.toUpperCase(),
                                    style: AppTheme.font(
                                      size: 13,
                                      weight: language == code
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: language == code
                                          ? Colors.white
                                          : AppColors.sidebarText,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  _Item(
                    icon: Icons.logout,
                    label: l10n.logout,
                    selected: false,
                    onTap: () => confirmLogout(context, ref, l10n),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One sidebar row; the current page is filled and outlined. With [detail]
/// (the signed-in user) it has a second line.
class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  const _Item({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: AppPressable(
        onTap: onTap,
        selected: selected,
        semanticLabel: detail == null ? label : '$label, $detail',
        color: selected ? AppColors.sidebarActive : Colors.transparent,
        hoverColor: AppColors.sidebarHover,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: detail == null ? 34 : 42,
          padding: EdgeInsets.symmetric(horizontal: _inset(context)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? AppColors.sidebarActiveBorder
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? Colors.white : AppColors.sidebarText,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.font(
                        size: 14,
                        weight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected || detail != null
                            ? Colors.white
                            : AppColors.sidebarText,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.font(
                          size: 12,
                          color: AppColors.sidebarTextMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
