import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../app_notification_bell.dart';

/// The one top bar of the web layout: ← when the page was opened over
/// another, the title with its count underneath, the page's actions (the main
/// one with its icon) and the notification bell.
class WebTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// Null hides the back arrow.
  final VoidCallback? onBack;

  const WebTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.onBack,
  });

  static const double height = 64;

  /// Page content and the bar's contents share this width and side padding.
  static const double maxWidth = 1280;
  static const double padding = 24;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: EdgeInsets.only(
              left: onBack == null ? padding : padding - 12,
              right: padding - 8,
            ),
            child: Row(
              children: [
                if (onBack != null) ...[
                  IconButton(
                    tooltip: l10n.back,
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, size: 20),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.heading(size: 18, height: 1.25),
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.font(
                            size: 12,
                            height: 1.3,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                for (final a in actions) ...[const SizedBox(width: 8), a],
                const SizedBox(width: 12),
                const AppNotificationBell(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
