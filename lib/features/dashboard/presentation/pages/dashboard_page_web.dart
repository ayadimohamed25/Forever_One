part of 'dashboard_page.dart';

/// Home on the web (from 1024px), as in the "Forever One Web" design:
///
///   alert strip
///   date + greeting                                            [Copilot]
///   [New sale] [Scan] [New purchase] [New product] [Categories] [PDF report]
///   [ Revenue, 7D 30D 90D 12M, chart                                     ]
///   [ Cash position ] [ Overdue ] [ Stock value ] [ To reorder ]
///   [ Needs attention            ] [ Recent activity                     ]
///   [ Top products               ] [ Owe you most / suppliers to pay     ]
///
/// The same figures and actions as the other layouts.
extension _WebHome on _DashboardPageState {
  Widget _webBody(DashboardState state, DashboardSummaryEntity summary,
      NotificationState notifications, UserEntity? user, ReportState report,
      AppLocalizations l10n) {
    final alerts = _alertStrip(notifications, l10n);
    final cash = _cashDetails(l10n);
    final sections = <Widget>[
      // Alerts first (owner's request).
      ?alerts,
      _webGreeting(user, l10n),
      _webActions(user, report, l10n),
      if (_can(user, 'view_sales')) _webRevenue(state, summary, l10n),
      ?_webFigures(summary, user, l10n),
      WebPair(
        _webAttention(notifications, l10n),
        _webRecent(summary.recentActivity, user, l10n),
      ),
      if (_can(user, 'view_sales') || cash.isNotEmpty)
      WebPair(
        _can(user, 'view_sales')
            ? _topProducts(summary.topProducts, l10n)
            : const SizedBox.shrink(),
        cash.isEmpty
            ? const SizedBox.shrink()
            : _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.cashPosition, style: AppTheme.sectionTitle),
                    ...cash,
                  ],
                ),
              ),
      ),
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(WebTopBar.padding),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
                maxWidth: WebTopBar.maxWidth - 2 * WebTopBar.padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < sections.length; i++) ...[
                  if (i > 0) const SizedBox(height: 20),
                  AppEntrance(index: i, child: sections[i]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _webGreeting(UserEntity? user, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final name = (user?.fullName ?? '').trim().split(' ').first;
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                DateFormat('EEEE d MMMM y', locale)
                    .format(DateTime.now())
                    .toUpperCase(),
                style: AppTheme.labelSm),
            const SizedBox(height: 4),
            Semantics(
              header: true,
              child: Text(
                  name.isEmpty
                      ? _greeting(l10n)
                      : l10n.greetingWithName(_greeting(l10n), name),
                  style: AppTheme.pageTitleWide),
            ),
          ],
        ),
      ),
      if (_can(user, 'use_ai'))
        OutlinedButton.icon(
          onPressed: () => context.go('/ai'),
          icon: const Icon(Icons.auto_awesome_outlined, size: 18),
          label: Text(l10n.copilot),
        ),
    ]);
  }

  Widget _webActions(
      UserEntity? user, ReportState report, AppLocalizations l10n) {
    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Text(label),
        );
    return Wrap(spacing: 12, runSpacing: 12, children: [
      if (_can(user, 'manage_sales'))
        FilledButton.icon(
          onPressed: _newSale,
          icon: const Icon(Icons.add, size: 18),
          label: Text(l10n.newSale),
        )
      else if (_can(user, 'manage_stock'))
        // A stock manager's main action: record what came in or went out.
        FilledButton.icon(
          onPressed: () => context.go('/stock-movement'),
          icon: const Icon(Icons.swap_horiz, size: 18),
          label: Text(l10n.recordMovement),
        ),
      if (_can(user, 'scan_documents'))
        button(Icons.qr_code_scanner, l10n.scanShort,
            () => context.go('/scan')),
      if (_can(user, 'manage_purchases'))
        button(Icons.shopping_cart_outlined, l10n.newPurchase, _newPurchase),
      if (_can(user, 'manage_products'))
        button(Icons.add_box_outlined, l10n.newProduct, _addProduct),
      // Categories one click from Home (owner's request).
      if (_can(user, 'view_products'))
        button(Icons.category_outlined, l10n.categories,
            () => context.go('/categories')),
      if (_can(user, 'view_reports'))
      OutlinedButton.icon(
        onPressed: report.isLoading ? null : _downloadReport,
        icon: report.isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.picture_as_pdf_outlined, size: 18),
        label: Text(l10n.pdfReport),
      ),
    ]);
  }

  Widget _webRevenue(DashboardState state, DashboardSummaryEntity s,
      AppLocalizations l10n) {
    final growth = s.periodGrowthPercent;
    final up = (growth ?? 0) >= 0;
    return _card(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.revenue,
                      style: AppTheme.font(
                          size: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(formatDT(s.periodRevenue), style: AppTheme.hero),
                      if (growth != null)
                        AppPillBox(
                          label:
                              '${up ? '+' : '−'}${growth.abs().toStringAsFixed(1)}%',
                          tone: up
                              ? AppStatusTone.success
                              : AppStatusTone.danger,
                        ),
                    ],
                  ),
                  if (growth != null) ...[
                    const SizedBox(height: 4),
                    Text(_periodCompare(s, l10n), style: AppTheme.label),
                  ],
                ],
              ),
            ),
            _pPeriodSwitch(state.trendDays, l10n),
          ]),
          const SizedBox(height: 16),
          ..._chartBlock(state, s, l10n, height: 240),
        ],
      ),
    );
  }

  Widget? _webFigures(DashboardSummaryEntity s, UserEntity? user,
      AppLocalizations l10n) {
    final k = s.kpis;
    final (overdue, overdueSum) = _overdue(s);
    final net = k.receivables - k.payables;
    final muted = AppTheme.font(size: 13, color: AppColors.textSecondary);

    Widget figure({
      required String label,
      required String value,
      Color? color,
      required List<Widget> below,
      VoidCallback? onTap,
    }) {
      final card = _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: muted),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value,
                  style: AppTheme.heading(
                      size: 24,
                      tabularFigures: true,
                      color: color ?? AppColors.textPrimary)),
            ),
            const SizedBox(height: 4),
            ...below,
          ],
        ),
      );
      if (onTap == null) return card;
      return AppPressable(
        onTap: onTap,
        semanticLabel: '$label $value',
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: card,
      );
    }

    // A link at the foot of the card, level across the row.
    List<Widget> link(String text) => [
          const Spacer(),
          Row(children: [
            Expanded(child: Text(text, style: muted)),
            const Icon(Icons.arrow_forward,
                size: 18, color: AppColors.textSecondary),
          ]),
        ];
    Widget line(String label, double value) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(children: [
            Expanded(child: Text(label, style: muted)),
            Text(formatDT(value),
                style: AppTheme.font(
                    size: 13,
                    weight: FontWeight.w600,
                    tabularFigures: true)),
          ]),
        );
    final products = _can(user, 'view_products');

    final seeCustomers = _can(user, 'view_customers');
    final seeSuppliers = _can(user, 'view_suppliers');

    final cards = <Widget>[
      if (seeCustomers && !seeSuppliers)
        figure(
          label: l10n.toCollect,
          value: formatDT(k.receivables),
          below: link(l10n.customers),
          onTap: () => context.go('/customers'),
        ),
      if (seeSuppliers && !seeCustomers)
        figure(
          label: l10n.payables,
          value: formatDT(k.payables),
          below: link(l10n.suppliers),
          onTap: () => context.go('/suppliers'),
        ),
      if (seeCustomers && seeSuppliers)
      figure(
        label: l10n.cashPosition,
        value: '${net >= 0 ? '+' : '−'}${formatDT(net.abs())}',
        color: net >= 0 ? AppColors.successText : AppColors.dangerText,
        below: [
          Text(l10n.netPosition, style: muted),
          const Divider(height: 20),
          line(l10n.toCollect, k.receivables),
          line(l10n.statusToPay, k.payables),
        ],
      ),
      if (_can(user, 'view_sales'))
      figure(
        label: l10n.overdue,
        value: formatDT(overdueSum),
        color: overdue == 0 ? null : AppColors.dangerText,
        below: [Text(l10n.overduePayments(overdue), style: muted)],
        onTap: _can(user, 'view_sales') ? () => context.go('/sales') : null,
      ),
      if (_can(user, 'manage_products'))
      figure(
        label: l10n.stockValue,
        value: formatDT(k.stockValue),
        below: link(l10n.productsAndCategories),
        onTap: products ? () => context.go('/categories') : null,
      ),
      if (products)
      figure(
        label: l10n.toReorder,
        value: '${k.lowStockCount}',
        color: k.lowStockCount == 0 ? null : AppColors.warningText,
        below: link(l10n.lowOrOutOfStock),
        onTap: products ? () => context.go('/products') : null,
      ),
    ];
    // Four in a row, or two by two on a narrow window.
    if (cards.isEmpty) return null;
    final perRow = AppBreakpoints.isNarrowWeb(context)
        ? 2
        : (cards.length < 4 ? 4 : cards.length);
    return Column(children: [
      for (var from = 0; from < cards.length; from += perRow) ...[
        if (from > 0) const SizedBox(height: 20),
        IntrinsicHeight(
          child:
              Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = from; i < from + perRow; i++) ...[
              if (i > from) const SizedBox(width: 20),
              Expanded(
                  child: i < cards.length ? cards[i] : const SizedBox.shrink()),
            ],
          ]),
        ),
      ],
    ]);
  }

  /// A row of Needs attention and Recent activity: two lines and a pill.
  Widget _webRow({
    required String title,
    required String detail,
    String? amount,
    Color? amountColor,
    Widget? pill,
    VoidCallback? onTap,
  }) {
    final row = Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(size: 14, weight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.label),
            ],
          ),
        ),
        if (amount != null) ...[
          const SizedBox(width: 12),
          Text(amount,
              style: AppTheme.font(
                  size: 14,
                  weight: FontWeight.w600,
                  tabularFigures: true,
                  color: amountColor ?? AppColors.textPrimary)),
        ],
        if (pill != null) ...[const SizedBox(width: 12), pill],
      ]),
    );
    if (onTap == null) return row;
    return AppPressable(
      onTap: onTap,
      borderRadius: BorderRadius.zero,
      hoverColor: AppColors.surfaceAlt,
      child: row,
    );
  }

  /// The most urgent alert of each kind first, then the next ones.
  Widget _webAttention(NotificationState n, AppLocalizations l10n) {
    final firsts = [
      for (final g in notificationGroups(n.items, l10n)) g.items.first,
    ];
    final shown = [
      ...firsts,
      ...n.items.where((i) => !firsts.contains(i)),
    ].take(5).toList();
    return _listCard(
      title: l10n.needsAttention,
      action: n.count == 0
          ? null
          : TextButton(
              onPressed: () async {
                await openNotifications(context);
                if (mounted) _reload();
              },
              child: Text('${l10n.seeAll} (${n.count})')),
      emptyText: l10n.allClear,
      rows: [
        for (final item in shown)
          _webRow(
            title: item.title,
            detail: item.type == NotificationType.lowStock ||
                    item.type == NotificationType.outOfStock
                ? notificationDetail(item, l10n)
                : '${notificationDetail(item, l10n)} · ${notificationFigure(item)}',
            pill: _pAlertPill(item),
            onTap: () async {
              await openNotificationItem(context, item, l10n);
              if (mounted) _reload();
            },
          ),
      ],
    );
  }

  Widget _webRecent(List<ActivityItem> items, UserEntity? user,
      AppLocalizations l10n) {
    final seeAll = _can(user, 'view_audit')
        ? '/audit'
        : _can(user, 'view_sales')
            ? '/sales'
            : null;
    return _listCard(
      title: l10n.recentActivity,
      action: seeAll == null
          ? null
          : TextButton(
              onPressed: () => context.go(seeAll), child: Text(l10n.viewAll)),
      emptyText: l10n.noActivity,
      rows: [
        for (final item in items.take(5))
          _webRow(
            title: item.label,
            detail:
                '${item.kind == 'sale' ? l10n.sale : l10n.purchase} · ${formatDate(item.createdAt)}',
            amount:
                formatSignedDT(item.amount, incoming: item.kind == 'sale'),
            amountColor:
                item.kind == 'sale' ? AppColors.successText : null,
            pill: _activityPill(item),
          ),
      ],
    );
  }
}
