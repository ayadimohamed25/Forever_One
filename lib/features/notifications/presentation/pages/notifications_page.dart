import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../customers/presentation/pages/customer_detail_page.dart';
import '../../../finance/presentation/pages/payment_page.dart';
import '../../../purchases/presentation/pages/create_purchase_page.dart';
import '../../../stock/presentation/pages/product_detail_page.dart';
import '../providers/notification_provider.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../core/router/screen_routes.dart';
import '../../../../core/router/app_destinations.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Opens the Notifications screen.
Future<void> openNotifications(BuildContext context) =>
    openScreen(context, '/notifications', (_) => const NotificationsPage());

String _qty(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// The second line: what is wrong, in words.
String notificationDetail(NotificationItem n, AppLocalizations l10n) {
  switch (n.type) {
    case NotificationType.outOfStock:
    case NotificationType.lowStock:
      return l10n.notifStockLeft(_qty(n.value), _qty(n.threshold ?? 0));
    case NotificationType.overduePayment:
      return l10n.notifInvoicesOverdue(n.invoices);
    case NotificationType.creditExceeded:
      return l10n.notifOverLimit(formatDT(n.threshold ?? 0));
    case NotificationType.supplierPaymentDue:
      final d = n.days ?? 0;
      if (d < 0) return l10n.notifDaysOverdue(-d);
      if (d == 0) return l10n.notifDueToday;
      return l10n.notifDueInDays(d);
    case NotificationType.pendingDelivery:
      final d = n.days;
      if (d == null) return l10n.notifNoDate;
      if (d < 0) {
        final expected = DateUtils.dateOnly(
          DateTime.now(),
        ).add(Duration(days: d));
        return l10n.notifExpectedLate(formatDate(expected), -d);
      }
      return l10n.notifExpectedInDays(d);
  }
}

/// The right-hand figure: a quantity for stock, an amount otherwise.
String notificationFigure(NotificationItem n) {
  switch (n.type) {
    case NotificationType.outOfStock:
    case NotificationType.lowStock:
      return _qty(n.value);
    default:
      return formatDT(n.value);
  }
}

/// Opens the record a notification is about (product, customer, sale or
/// purchase). Returns after the user comes back.
Future<void> openNotificationItem(
  BuildContext context,
  NotificationItem n,
  AppLocalizations l10n,
) async {
  final Widget page;
  final String location;
  switch (n.entity) {
    case 'product':
      location = '/products/${n.entityId}';
      page = ProductDetailPage(productId: n.entityId);
    case 'customer':
      location = '/customers/${n.entityId}';
      page = CustomerDetailPage(customerId: n.entityId);
    case 'sale':
      location = '/sales/${n.entityId}/payment';
      page = PaymentPage(
        saleId: n.entityId,
        party: n.title,
        // An overdue payment knows how late it is.
        dueDate: n.type == NotificationType.overduePayment && n.days != null
            ? DateUtils.dateOnly(
                DateTime.now(),
              ).subtract(Duration(days: n.days!))
            : null,
      );
    case 'purchase':
      location = n.type == NotificationType.pendingDelivery
          ? '/purchases/${n.entityId}/edit'
          : '/purchases/${n.entityId}/payment';
      page = n.type == NotificationType.pendingDelivery
          ? CreatePurchasePage(existingPurchaseId: n.entityId)
          : PaymentPage(purchaseId: n.entityId, party: n.title);
    default:
      return;
  }
  // Never open a page the role cannot use (the server already leaves such
  // alerts out; this keeps a stale one from landing on a refusal).
  final need = permissionFor(location);
  final user = ProviderScope.containerOf(context).read(authNotifierProvider).user;
  if (need != null && !(user?.can(need) ?? false)) return;
  await openScreen<void>(context, location, (_) => page);
}

/// One group on the Notifications screen.
class NotificationGroup {
  const NotificationGroup(this.title, this.tone, this.items);
  final String title;
  final AppStatusTone tone;
  final List<NotificationItem> items;
}

/// Stitch "Notifications": Out of stock, Low stock, Overdue customer
/// payments, Late deliveries, in that order; then the kinds the mock-up
/// doesn't show (credit limit, supplier bills due, deliveries not yet late)
/// so no alert the bell counts is hidden. Empty groups are left out.
List<NotificationGroup> notificationGroups(
  List<NotificationItem> items,
  AppLocalizations l10n,
) {
  List<NotificationItem> of(bool Function(NotificationItem) test) =>
      items.where(test).toList();
  bool late(NotificationItem i) =>
      i.type == NotificationType.pendingDelivery && (i.days ?? 0) < 0;
  final groups = [
    NotificationGroup(
      l10n.notifOutOfStock,
      AppStatusTone.danger,
      of((i) => i.type == NotificationType.outOfStock),
    ),
    NotificationGroup(
      l10n.notifLowStock,
      AppStatusTone.warning,
      of((i) => i.type == NotificationType.lowStock),
    ),
    NotificationGroup(
      l10n.notifOverduePayments,
      AppStatusTone.danger,
      of((i) => i.type == NotificationType.overduePayment),
    ),
    NotificationGroup(l10n.notifLateDeliveries, AppStatusTone.danger, of(late)),
    NotificationGroup(
      l10n.notifCreditExceeded,
      AppStatusTone.danger,
      of((i) => i.type == NotificationType.creditExceeded),
    ),
    NotificationGroup(
      l10n.notifSupplierPaymentsDue,
      AppStatusTone.warning,
      of((i) => i.type == NotificationType.supplierPaymentDue),
    ),
    NotificationGroup(
      l10n.notifPendingDeliveries,
      AppStatusTone.info,
      of((i) => i.type == NotificationType.pendingDelivery && !late(i)),
    ),
  ];
  return [
    for (final g in groups)
      if (g.items.isNotEmpty) g,
  ];
}

/// All active alerts, grouped. Each line opens the record it is about.
/// In-app only: nothing is pushed to the device.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(notificationProvider.notifier).load());
  }

  Future<void> _open(NotificationItem n, AppLocalizations l10n) async {
    await openNotificationItem(context, n, l10n);
    if (mounted) ref.read(notificationProvider.notifier).load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(notificationProvider);

    final Widget body;
    if (state.isLoading && state.items.isEmpty) {
      body = AppSkeletonList(semanticLabel: l10n.loading);
    } else if (state.error != null && state.items.isEmpty) {
      body = AppErrorState(
        title: l10n.loadFailedTitle,
        message: l10n.serverUnreachable,
        retryLabel: l10n.retry,
        onRetry: () => ref.read(notificationProvider.notifier).load(),
      );
    } else if (state.items.isEmpty) {
      body = AppEmptyState(
        icon: Icons.notifications_none_outlined,
        title: l10n.noNotifications,
        subtitle: l10n.noNotificationsHint,
      );
    } else {
      body = isDesktopLayout(context)
          ? _web(state.items, l10n)
          : RefreshIndicator(
              onRefresh: () => ref.read(notificationProvider.notifier).load(),
              child: AppContentFrame(
                maxWidth: 840,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    8,
                    AppSpacing.page,
                    24,
                  ),
                  children: [
                    for (final g in notificationGroups(state.items, l10n)) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
                        child: Semantics(
                          header: true,
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  g.title,
                                  style: AppTheme.titleMd.copyWith(
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              AppPillBox(
                                label: '${g.items.length}',
                                tone: g.tone,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.sheet),
                          border: Border.all(color: AppColors.border),
                          boxShadow: AppColors.cardShadow,
                        ),
                        clipBehavior: Clip.antiAlias,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final n in g.items) _row(n, g.tone, l10n),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(
        title: l10n.notifications,
        subtitle: state.items.isEmpty ? null : l10n.alertsBanner(state.count),
      ),
      body: body,
    );
  }

  /// Web (Stitch): one card per kind, its name and count on top, one line
  /// per alert.
  Widget _web(List<NotificationItem> items, AppLocalizations l10n) => WebPage(
    maxWidth: 848,
    main: [
      for (final g in notificationGroups(items, l10n))
        WebCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          g.title,
                          style: AppTheme.font(
                            size: 15,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    Text('${g.items.length}', style: AppTheme.label),
                  ],
                ),
              ),
              for (final n in g.items) ...[
                const Divider(height: 1, color: AppColors.border),
                _webRow(n, g.tone, l10n),
              ],
            ],
          ),
        ),
    ],
  );

  Widget _webRow(
    NotificationItem n,
    AppStatusTone tone,
    AppLocalizations l10n,
  ) => InkWell(
    onTap: () => _open(n, l10n),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 14, 14),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusToneColors(tone).dot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: AppBreakpoints.isNarrowWeb(context)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.font(size: 14, weight: FontWeight.w500),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notificationDetail(n, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.label,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Flexible(
                        child: Text(
                          n.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.font(
                            size: 14,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          notificationDetail(n, l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.label,
                        ),
                      ),
                    ],
                  ),
          ),
          if (n.type != NotificationType.lowStock &&
              n.type != NotificationType.outOfStock)
            Text(
              notificationFigure(n),
              style: AppTheme.font(
                size: 14,
                weight: FontWeight.w600,
                tabularFigures: true,
              ),
            ),
          const SizedBox(width: 12),
          const Icon(Icons.chevron_right, size: 20, color: AppColors.iconMuted),
        ],
      ),
    ),
  );

  Widget _row(NotificationItem n, AppStatusTone tone, AppLocalizations l10n) {
    final stock =
        n.type == NotificationType.lowStock ||
        n.type == NotificationType.outOfStock;
    final detail = notificationDetail(n, l10n);
    return AppPressable(
      onTap: () => _open(n, l10n),
      borderRadius: BorderRadius.zero,
      semanticLabel: stock
          ? '${n.title}, $detail'
          : '${n.title}, $detail, ${notificationFigure(n)}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: statusToneColors(tone).dot,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.title,
                    style: AppTheme.titleSm.copyWith(fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: AppTheme.bodyMd.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Stock lines already say "7 left · minimum 20"; the figure on
            // the right would only repeat it.
            if (!stock) ...[
              const SizedBox(width: 12),
              Text(notificationFigure(n), style: AppTheme.currencyRow),
            ],
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              size: 22,
              color: AppColors.iconMuted,
            ),
          ],
        ),
      ),
    );
  }
}
