import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_status_pill.dart';

/// ONE status per purchase (delivery first, then payment), shared by the
/// Purchases list, the purchase screen and Supplier details:
/// Late delivery / Pending delivery while not received, then
/// To pay / Partially paid / Paid. Null for a cancelled purchase.
AppStatus? purchaseStatusOf({
  required String status,
  required double total,
  required double paid,
  DateTime? expectedDate,
  DateTime? now,
}) {
  if (status == 'cancelled') return null;
  if (status == 'draft') {
    final today = now ?? DateTime.now();
    final late = expectedDate != null &&
        DateTime(expectedDate.year, expectedDate.month, expectedDate.day)
            .isBefore(DateTime(today.year, today.month, today.day));
    return late ? AppStatus.lateDelivery : AppStatus.pendingDelivery;
  }
  if (total - paid <= 0.009) return AppStatus.paid;
  if (paid > 0.009) return AppStatus.partiallyPaid;
  return AppStatus.toPay;
}

/// Sort rank, most urgent first when sorted descending.
int purchaseStatusRank(AppStatus? s) => switch (s) {
      null => 0,
      AppStatus.paid => 1,
      AppStatus.partiallyPaid => 2,
      AppStatus.toPay => 3,
      AppStatus.pendingDelivery => 4,
      AppStatus.lateDelivery => 5,
      _ => 0,
    };

String purchaseStatusLabel(AppStatus? s, AppLocalizations l10n) =>
    s == null ? l10n.cancelled : s.label(l10n);

class PurchaseStatusPill extends StatelessWidget {
  const PurchaseStatusPill(this.status, {super.key});
  final AppStatus? status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return status == null
        ? AppPillBox(label: l10n.cancelled, tone: AppStatusTone.neutral)
        : AppStatusPill(status!);
  }
}
