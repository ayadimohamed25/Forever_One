import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Every status the app shows as a pill. The colour belongs to the status,
/// not to the screen, so "Partially paid" is blue on Sales, on an invoice and
/// on a customer alike.
enum AppStatus {
  // Green.
  paid,
  inStock,
  active,
  settled,
  upToDate,
  // Amber.
  unpaid,
  toPay,
  lowStock,
  // Blue.
  partiallyPaid,
  pendingDelivery,
  // Red.
  overdue,
  outOfStock,
  lateDelivery,
  // Grey: information without a status.
  delivered,
  received,
  inactive,
  cancelled;

  AppStatusTone get tone => switch (this) {
        paid || inStock || active || settled || upToDate =>
          AppStatusTone.success,
        unpaid || toPay || lowStock => AppStatusTone.warning,
        partiallyPaid || pendingDelivery => AppStatusTone.info,
        overdue || outOfStock || lateDelivery => AppStatusTone.danger,
        delivered || received || inactive || cancelled => AppStatusTone.neutral,
      };

  String label(AppLocalizations l10n) => switch (this) {
        paid => l10n.paid,
        inStock => l10n.statusInStock,
        active => l10n.active,
        settled => l10n.statusNoBalance,
        upToDate => l10n.statusUpToDate,
        unpaid => l10n.unpaid,
        toPay => l10n.statusToPay,
        lowStock => l10n.statusLowStock,
        partiallyPaid => l10n.partiallyPaid,
        pendingDelivery => l10n.statusPendingDelivery,
        overdue => l10n.overdue,
        outOfStock => l10n.statusOutOfStock,
        lateDelivery => l10n.statusLateDelivery,
        delivered => l10n.statusDelivered,
        received => l10n.received,
        inactive => l10n.inactive,
        cancelled => l10n.cancelled,
      };

  /// The status for a value sent by the API ("paid", "partial",
  /// "partially_paid", "out_of_stock"…), or null when it is not a known one.
  static AppStatus? fromApi(String? raw) {
    final key = (raw ?? '').trim().toLowerCase().replaceAll(RegExp(r'[\s-]'), '_');
    return switch (key) {
      'paid' => paid,
      'in_stock' || 'ok' || 'normal' => inStock,
      'active' => active,
      'settled' || 'no_balance' => settled,
      'up_to_date' => upToDate,
      'unpaid' => unpaid,
      'to_pay' => toPay,
      'low' || 'low_stock' => lowStock,
      'partial' || 'partially_paid' => partiallyPaid,
      'pending' || 'pending_delivery' || 'ordered' => pendingDelivery,
      'overdue' => overdue,
      'out' || 'out_of_stock' || 'rupture' => outOfStock,
      'late' || 'late_delivery' => lateDelivery,
      'delivered' => delivered,
      'received' => received,
      'inactive' || 'disabled' => inactive,
      'cancelled' || 'canceled' => cancelled,
      _ => null,
    };
  }
}

/// The five pill colour families.
enum AppStatusTone { success, warning, info, danger, neutral }

/// Text, fill and border of a tone (Stitch: dark text on a soft tint with a
/// 1px stroke). Every pair reaches 4.5:1.
({Color fg, Color bg, Color border, Color dot}) statusToneColors(
    AppStatusTone tone) {
  switch (tone) {
    case AppStatusTone.success:
      return (
        fg: AppColors.successText,
        bg: AppColors.successSoft,
        border: AppColors.successBorder,
        dot: AppColors.success,
      );
    case AppStatusTone.warning:
      return (
        fg: AppColors.warningText,
        bg: AppColors.warningSoft,
        border: AppColors.warningBorder,
        dot: AppColors.warning,
      );
    case AppStatusTone.info:
      return (
        fg: AppColors.infoText,
        bg: AppColors.infoSoft,
        border: AppColors.infoBorder,
        dot: AppColors.info,
      );
    case AppStatusTone.danger:
      return (
        fg: AppColors.dangerText,
        bg: AppColors.dangerSoft,
        border: AppColors.dangerBorder,
        dot: AppColors.danger,
      );
    case AppStatusTone.neutral:
      return (
        fg: AppColors.neutralText,
        bg: AppColors.neutralSoft,
        border: AppColors.neutralBorder,
        dot: AppColors.iconMuted,
      );
  }
}

/// The status pill: 12px medium text, 2×8 padding, radius 4, tinted fill
/// and 1px border in the status colour. The one pill of the app.
class AppStatusPill extends StatelessWidget {
  const AppStatusPill(this.status, {super.key, this.dot = false});

  final AppStatus status;

  /// A leading dot in the status colour (Stock list).
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppPillBox(label: status.label(l10n), tone: status.tone, dot: dot);
  }
}

/// The pill drawing, shared by [AppStatusPill] and the older AppBadge.
class AppPillBox extends StatelessWidget {
  const AppPillBox({
    super.key,
    required this.label,
    required this.tone,
    this.dot = false,
    this.icon,
  });

  final String label;
  final AppStatusTone tone;
  final bool dot;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = statusToneColors(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: c.fg),
            const SizedBox(width: 4),
          ] else if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: c.dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          // Shrinks with an ellipsis instead of overflowing when space is
          // short (large accessibility text, a long translated label).
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.font(
                  size: 12, weight: FontWeight.w500, height: 16 / 12, color: c.fg),
            ),
          ),
        ],
      ),
    );
  }
}
