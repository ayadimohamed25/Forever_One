import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_shell.dart';

// Shared by Login and Sign up (Stitch "Login — Forever One" and "Sign up"):
// the brand, the white card holding the form, the EN / FR switch.

/// The logo with "Forever One": side by side on Login, stacked on Sign up.
class AuthBrand extends StatelessWidget {
  const AuthBrand({super.key, this.stacked = false, this.tagline});

  final bool stacked;
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final web = AppBreakpoints.isDesktopWindow(context);
    final name = Text(l10n.appTitle,
        style: AppTheme.heading(
            size: web ? 26 : (stacked ? 24 : 28), height: 1.2));
    final mark = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.floatingShadow,
      ),
      child: AppLogo(size: web ? 48 : 56, semanticLabel: null),
    );
    return Semantics(
      header: true,
      label: l10n.appTitle,
      excludeSemantics: tagline == null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stacked) ...[
            mark,
            const SizedBox(height: 12),
            name,
          ] else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [mark, const SizedBox(width: 12), Flexible(child: name)],
            ),
          if (tagline != null) ...[
            const SizedBox(height: 10),
            Text(tagline!,
                textAlign: TextAlign.center,
                style: AppTheme.bodyLg.copyWith(color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}

/// The white card the form sits in.
class AuthCard extends StatelessWidget {
  const AuthCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppBreakpoints.isDesktopWindow(context)
          ? const EdgeInsets.all(32)
          : const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: child,
    );
  }
}

/// Title and subtitle at the top of the card ("Login", "Access your
/// management space").
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title,
              style: AppTheme.heading(
                  size: AppBreakpoints.isDesktopWindow(context) ? 24 : 30,
                  height: 1.2)),
        ),
        const SizedBox(height: 6),
        Text(subtitle,
            style: AppTheme.bodyLg.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}

/// EN / FR: a tinted track, the current language on a white segment.
class AuthLanguageSwitch extends ConsumerWidget {
  const AuthLanguageSwitch({super.key});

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
        color: selected ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: SizedBox(
          width: 56,
          height: 40,
          child: Center(
            child: Text(label,
                style: AppTheme.font(
                  size: 15,
                  weight: FontWeight.w700,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                )),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [segment('en', 'EN'), segment('fr', 'FR')],
      ),
    );
  }
}

/// "ForeverSoftware © 2026".
class AuthFooter extends StatelessWidget {
  const AuthFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(AppLocalizations.of(context)!.copyright,
        textAlign: TextAlign.center,
        style: AppTheme.bodyMd.copyWith(color: AppColors.textSecondary));
  }
}

/// The tinted, borderless field of the Login card, with a leading icon.
InputDecoration authFilledDecoration({
  required IconData icon,
  String? hint,
  Widget? suffix,
}) {
  final none = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.card),
    borderSide: BorderSide.none,
  );
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: AppColors.primarySoft,
    constraints: const BoxConstraints(minHeight: 56),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    prefixIcon: Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Icon(icon, color: AppColors.icon),
    ),
    suffixIcon: suffix,
    border: none,
    enabledBorder: none,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
  );
}
