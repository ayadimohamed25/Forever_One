import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_destinations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../l10n/app_localizations.dart';
import 'app_layout.dart';

/// Shown when a signed-in user opens, by its address, a page their role does
/// not include. The menus already hide such pages; this is the clean answer
/// for a typed or bookmarked URL, instead of a bounce or a raw error.
class NoAccessPage extends ConsumerWidget {
  const NoAccessPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final home = homeFor(ref.watch(authNotifierProvider).user);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: const AppMainTopBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline,
                    size: 40, color: AppColors.iconMuted),
                const SizedBox(height: 24),
                Text(
                  l10n.noAccessTitle,
                  textAlign: TextAlign.center,
                  style: AppTheme.font(size: 18, weight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.noAccessBody,
                  textAlign: TextAlign.center,
                  style: AppTheme.font(
                      size: 14, height: 1.45, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => context.go(home),
                  icon: const Icon(Icons.home_outlined, size: 20),
                  label: Text(l10n.backToHome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
