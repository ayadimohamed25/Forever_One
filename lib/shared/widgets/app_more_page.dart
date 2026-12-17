import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/locale_provider.dart';
import '../../core/router/app_destinations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../l10n/app_localizations.dart';
import 'app_drawer.dart' show confirmLogout, navGroupLabel, roleLabelFor;
import 'app_layout.dart';
import 'app_motion.dart';
import 'app_pressable.dart';

/// The phone's More tab (Stitch "More"): the main top bar, the "More" title,
/// the account card, then everything that is not a bottom-bar tab, grouped
/// like the drawer (Purchasing, Inventory, Intelligence, Administration), and
/// Settings (language, logout). Built from [appDestinations], so a user only
/// sees what they may open, and every row opens its real screen (pushed on
/// top of the tabs, with Back).
class AppMorePage extends ConsumerWidget {
  const AppMorePage({super.key});

  static const _groups = [
    NavGroup.sales,
    NavGroup.purchasing,
    NavGroup.inventory,
    NavGroup.intelligence,
    NavGroup.admin,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authNotifierProvider.select((s) => s.user));

    final sections = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
        child: Semantics(
          header: true,
          child: Text(l10n.moreShort,
              style: AppTheme.heading(size: 30, height: 1.2)),
        ),
      ),
      if (user != null)
        _AccountCard(
          initials: user.initials,
          name: user.displayName,
          detail: [
            roleLabelFor(user.role, l10n),
            if (user.companyName.isNotEmpty) user.companyName,
          ].join(' · '),
          onTap: () => context.push('/profile'),
          semanticLabel: l10n.openProfile,
        ),
      for (final g in _groups)
        if (navItems(g, user).where((d) => !visibleTabs(user).contains(d.route))
            case final items when items.isNotEmpty)
          _Group(
            label: navGroupLabel(g, l10n),
            children: [
              for (final d in items)
                _Item(
                  icon: d.icon,
                  label: d.sidebarLabel(l10n),
                  onTap: () => context.push(d.route),
                ),
            ],
          ),
      _Group(
        label: l10n.settings,
        children: [
          _Item(
            icon: Icons.language_outlined,
            label: l10n.language,
            trailing: const _LanguageSwitch(),
          ),
          _Item(
            icon: Icons.logout,
            label: l10n.logout,
            color: AppColors.dangerText,
            onTap: () => confirmLogout(context, ref, l10n),
          ),
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: const AppMainTopBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (var i = 0; i < sections.length; i++)
            AppEntrance(index: i, child: sections[i]),
        ],
      ),
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.sheet),
      border: Border.all(color: AppColors.border),
      boxShadow: AppColors.cardShadow,
    );

/// White card: navy initials tile, name, role · company. Opens My profile.
class _AccountCard extends StatelessWidget {
  final String initials;
  final String name;
  final String detail;
  final VoidCallback onTap;
  final String semanticLabel;

  const _AccountCard({
    required this.initials,
    required this.name,
    required this.detail,
    required this.onTap,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _cardDecoration(),
      child: AppPressable(
        onTap: onTap,
        semanticLabel: '$semanticLabel: $name, $detail',
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        hoverColor: AppColors.surfaceAlt,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.sidebar,
                borderRadius: BorderRadius.circular(AppRadius.sheet),
              ),
              child: Text(initials,
                  style: AppTheme.heading(size: 20, color: Colors.white)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.titleMd.copyWith(fontSize: 19)),
                  const SizedBox(height: 2),
                  Text(detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.bodyMd
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// A labelled card of rows ("PURCHASING" over Purchases, Suppliers).
class _Group extends StatelessWidget {
  final String label;
  final List<Widget> children;
  const _Group({required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
          child: Semantics(
            header: true,
            child: Text(label.toUpperCase(), style: AppTheme.labelSm),
          ),
        ),
        Container(
          decoration: _cardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                const Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: AppColors.border),
              children[i],
            ],
          ]),
        ),
      ],
    );
  }
}

/// One row: plain icon, label, chevron (red for Logout).
class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _Item({
    required this.icon,
    required this.label,
    this.color,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = color ?? AppColors.textPrimary;
    final row = Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
      child: Row(children: [
        Icon(icon, size: 24, color: color ?? AppColors.textPrimary),
        const SizedBox(width: 16),
        Expanded(
          child: Text(label, style: AppTheme.bodyLg.copyWith(color: fg)),
        ),
        if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
        Icon(Icons.chevron_right,
            size: 22, color: color ?? AppColors.iconMuted),
      ]),
    );
    if (onTap == null) return row;
    return AppPressable(
      onTap: onTap,
      semanticLabel: label,
      borderRadius: BorderRadius.zero,
      hoverColor: AppColors.surfaceAlt,
      child: row,
    );
  }
}

/// EN / FR: the current language on navy.
class _LanguageSwitch extends ConsumerWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(localeProvider).languageCode;
    Widget segment(String code, String label) {
      final selected = current == code;
      return AppPressable(
        onTap: () => ref.read(localeProvider.notifier).setLocale(Locale(code)),
        selected: selected,
        semanticLabel: '${l10n.language}: $label',
        color: selected ? AppColors.sidebar : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: SizedBox(
          width: 52,
          height: 44,
          child: Center(
            child: Text(label,
                style: AppTheme.font(
                    size: 15,
                    weight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.textSecondary)),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [segment('en', 'EN'), segment('fr', 'FR')],
      ),
    );
  }
}
