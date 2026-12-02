import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'app_data_table.dart';
import 'app_pressable.dart';

/// Phone detail pages (Stitch "Customer details", "Supplier details"):
/// one white card per subject instead of one long panel.
class AppDetailCard extends StatelessWidget {
  const AppDetailCard({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 20),
  });

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: AppTheme.heading(
                        size: 18,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  Flexible(child: trailing!),
                ],
              ],
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}

/// One action under the detail header: a soft square with its label.
typedef AppDetailAction = ({IconData icon, String label, VoidCallback onTap});

/// Centred navy avatar, name, a grey line, then the actions.
class AppDetailHeader extends StatelessWidget {
  const AppDetailHeader({
    super.key,
    required this.name,
    this.subtitle,
    this.actions = const [],
  });

  final String name;
  final String? subtitle;
  final List<AppDetailAction> actions;

  @override
  Widget build(BuildContext context) {
    return AppDetailCard(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 18),
      child: Column(
        children: [
          AppAvatar(name, size: 84, square: true, filled: true),
          const SizedBox(height: 14),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: AppTheme.heading(size: 26, weight: FontWeight.w700),
          ),
          if ((subtitle ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTheme.font(size: 16, color: AppColors.textSecondary),
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                for (final a in actions)
                  Expanded(child: _ActionTile(action: a)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.action});
  final AppDetailAction action;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: action.onTap,
      semanticLabel: action.label,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(action.icon, size: 24, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              action.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.font(
                size: 15,
                weight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A label / value line in a detail card ("Payment terms  21 days").
/// A long value goes under its label instead of squeezing it.
class AppDetailRow extends StatelessWidget {
  const AppDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.last = false,
  });

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTheme.font(size: 16, color: AppColors.textSecondary);
    final valueStyle = AppTheme.font(
      size: 16,
      weight: FontWeight.w600,
      color: AppColors.textPrimary,
    );
    final stacked = value.length > 22;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: labelStyle),
                const SizedBox(height: 4),
                Text(value, style: valueStyle),
              ],
            )
          : Row(
              children: [
                Expanded(child: Text(label, style: labelStyle)),
                const SizedBox(width: 12),
                Text(value, style: valueStyle, textAlign: TextAlign.end),
              ],
            ),
    );
  }
}

/// Label / value rows for a detail card; the last one has no divider.
List<Widget> appDetailRows(List<(String, String)> rows) => [
  for (var i = 0; i < rows.length; i++)
    AppDetailRow(
      label: rows[i].$1,
      value: rows[i].$2,
      last: i == rows.length - 1,
    ),
];
