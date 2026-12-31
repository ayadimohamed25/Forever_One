import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../users/presentation/widgets/user_roles.dart';
import '../../domain/entities/audit_log_entity.dart';
import '../providers/audit_provider.dart';
import '../../../../shared/widgets/app_data_table.dart';

class AuditPage extends ConsumerStatefulWidget {
  const AuditPage({super.key});

  @override
  ConsumerState<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends ConsumerState<AuditPage> {
  String? selectedFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(auditProvider.notifier).load());
  }

  /// Filters match on part of the action name, so "sale" catches
  /// create_sale, update_sale and delete_sale together.
  List<({String key, String label})> _filters(AppLocalizations l10n) => [
    (key: 'sale', label: l10n.sales),
    (key: 'purchase', label: l10n.purchases),
    (key: 'payment', label: l10n.payments),
    (key: 'product', label: l10n.products),
    (key: 'stock', label: l10n.stock),
    (key: 'customer', label: l10n.customers),
    (key: 'supplier', label: l10n.suppliers),
    (key: 'user', label: l10n.users),
    (key: 'ai_', label: l10n.ai),
    (key: 'document', label: l10n.documents),
    (key: 'login', label: l10n.logins),
    (key: 'report', label: l10n.reports),
  ];

  String? _entityLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'product':
        return l10n.product;
      case 'category':
        return l10n.category;
      case 'customer':
        return l10n.customer;
      case 'supplier':
        return l10n.supplier;
      case 'warehouse':
        return l10n.warehouse;
      case 'user':
        return l10n.user;
      case 'sale':
        return l10n.sale;
      case 'purchase':
        return l10n.purchase;
      case 'profile':
        return l10n.myProfile;
      default:
        return null;
    }
  }

  /// Every action label comes from the ARB files.
  String _actionLabel(String action, AppLocalizations l10n) {
    switch (action) {
      case 'login':
        return l10n.auditSignedIn;
      case 'update_profile':
        return l10n.auditProfileUpdated;
      case 'create_sale':
        return l10n.saleCreatedAction;
      case 'cancel_sale':
        return l10n.saleCancelledAction;
      case 'cancel_purchase':
        return l10n.purchaseCancelled;
      case 'create_purchase':
        return l10n.purchaseRecordedAction;
      case 'record_payment':
        return l10n.paymentRecordedAction;
      case 'stock_movement':
        return l10n.stockMovementAction;
      case 'stock_transfer':
        return l10n.stockTransferAction;
      case 'stock_correction':
        return l10n.stockCorrectionAction;
      case 'confirm_document':
        return l10n.documentValidatedAction;
      case 'ai_query':
        return l10n.aiQueryAction;
      case 'generate_report':
        return l10n.reportGeneratedAction;
      case 'receive_purchase':
        return l10n.purchaseReceived;
      case 'reset_password':
        return l10n.passwordReset;
      case 'change_password':
        return l10n.passwordChanged;
      case 'register_company':
        return l10n.auditCreated(l10n.company);
    }

    final sep = action.indexOf('_');
    if (sep > 0) {
      final entity = _entityLabel(action.substring(sep + 1), l10n);
      if (entity != null) {
        switch (action.substring(0, sep)) {
          case 'create':
            return l10n.auditCreated(entity);
          case 'update':
            return l10n.auditUpdated(entity);
          case 'delete':
            return l10n.auditDeleted(entity);
        }
      }
    }
    return action.replaceAll('_', ' ');
  }

  IconData _icon(String action) {
    if (action.contains('sale')) return Icons.point_of_sale_outlined;
    if (action.contains('purchase')) return Icons.shopping_cart_outlined;
    if (action.contains('payment')) return Icons.payments_outlined;
    if (action.contains('product')) return Icons.inventory_2_outlined;
    if (action.contains('category')) return Icons.label_outline;
    if (action.contains('customer')) return Icons.person_outline;
    if (action.contains('supplier')) return Icons.local_shipping_outlined;
    if (action.contains('warehouse')) return Icons.warehouse_outlined;
    if (action.contains('stock')) return Icons.swap_vert_outlined;
    if (action.contains('document')) return Icons.document_scanner_outlined;
    if (action.contains('ai')) return Icons.auto_awesome_outlined;
    if (action.contains('report')) return Icons.picture_as_pdf_outlined;
    if (action.contains('password')) return Icons.key_outlined;
    if (action.contains('user') || action.contains('profile')) {
      return Icons.group_outlined;
    }
    if (action == 'login') return Icons.login;
    return Icons.history;
  }

  /// Turns the JSON details into "key: value" pills, e.g. "type: director".
  List<String> _detailPills(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        // "Harissa × 6" reads as one thing.
        if (decoded['product'] != null && decoded['quantity'] != null) {
          decoded['product'] =
              '${decoded['product']} × ${decoded['quantity']}';
          decoded.remove('quantity');
        }
        return decoded.entries
            .where((e) => '${e.value}'.trim().isNotEmpty)
            // Internal codes the owner has no use for ("local" / "ai").
            .where((e) => e.key != 'source')
            .map((e) => _detailValue('${e.key}', e.value))
            .toList();
      }
    } catch (_) {
      // Not JSON — show it as a single pill below.
    }
    return [raw];
  }

  String _detailValue(String key, dynamic value) {
    final amount = double.tryParse('$value');
    if (amount != null && (key == 'total' || key == 'amount')) {
      return formatDT(amount);
    }
    if (key == 'quantity') return '× $value';
    if (key == 'role') {
      return roleLabel('$value', AppLocalizations.of(context)!);
    }
    if (key == 'type') {
      final l10n = AppLocalizations.of(context)!;
      switch ('$value') {
        case 'in':
          return l10n.stockIn;
        case 'out':
          return l10n.stockOut;
        case 'return':
          return l10n.movementReturn;
        // Report types: words, not internal codes.
        case 'director':
          return l10n.reportTypeDirector;
      }
    }
    return '$value';
  }

  /// Day header: "TODAY", "YESTERDAY (01/12/2026)", then the date.
  String dayLabel(DateTime d, AppLocalizations l10n, [DateTime? now]) {
    final n = now ?? DateTime.now();
    final days = DateTime(
      n.year,
      n.month,
      n.day,
    ).difference(DateTime(d.year, d.month, d.day)).inDays;
    if (days <= 0) return l10n.today;
    if (days == 1) return '${l10n.yesterday} (${formatDate(d)})';
    return formatDate(d);
  }

  String _time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  /// Stitch "Audit log": icon tile, action and who; the detail (amount
  /// in bold, or a short text) and the time on the right.
  Widget _entry(AuditLogEntity log, bool last, AppLocalizations l10n) {
    final date = DateTime.tryParse(log.createdAt);
    final pills = _detailPills(log.details);
    final danger = log.action.startsWith('delete');
    final amount = pills
        .where((p) => RegExp(r'\d\s?DT$').hasMatch(p))
        .firstOrNull;
    final detail = amount ?? pills.join(' · ');

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: danger ? AppColors.dangerSoft : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Icon(
              _icon(log.action),
              size: 22,
              color: danger ? AppColors.dangerText : AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _actionLabel(log.action, l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(size: 16, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  log.userEmail ?? l10n.system,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                // Text details (an AI question, a name) get the full width
                // under the user; only amounts sit on the right.
                if (amount == null && detail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.font(size: 14),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (amount != null)
                  Text(
                    amount,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: AppTheme.font(
                      size: 16,
                      weight: FontWeight.w700,
                      tabularFigures: true,
                    ),
                  ),
                if (date != null)
                  Text(
                    _time(date),
                    style: AppTheme.font(
                      size: 14,
                      weight: amount == null
                          ? FontWeight.w400
                          : FontWeight.w600,
                      color: AppColors.textSecondary,
                      tabularFigures: true,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Entries grouped by day: a small header, then one card per day.
  List<Widget> _days(List<AuditLogEntity> logs, AppLocalizations l10n) {
    final groups = <String, List<AuditLogEntity>>{};
    for (final l in logs) {
      final d = DateTime.tryParse(l.createdAt);
      final key = d == null ? '—' : dayLabel(d, l10n);
      groups.putIfAbsent(key, () => []).add(l);
    }
    return [
      for (final g in groups.entries) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text(
            g.key.toUpperCase(),
            style: AppTheme.font(
              size: 13,
              weight: FontWeight.w600,
              color: AppColors.textSecondary,
              tabularFigures: true,
            ).copyWith(letterSpacing: 0.6),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.sheet),
          ),
          child: Column(
            children: [
              for (var i = 0; i < g.value.length; i++)
                _entry(g.value[i], i == g.value.length - 1, l10n),
            ],
          ),
        ),
      ],
    ];
  }

  /// Web (Stitch): the filters as buttons, then one table.
  Widget _web(
    List<AuditLogEntity> logs,
    List<({String key, String label})> filters,
    AppLocalizations l10n,
  ) {
    Widget filter(String key, String label) {
      final on = (selectedFilter ?? '') == key;
      void tap() => setState(() => selectedFilter = key.isEmpty ? null : key);
      const size = Size(0, 36);
      return on
          ? FilledButton(
              onPressed: tap,
              style: FilledButton.styleFrom(minimumSize: size),
              child: Text(label),
            )
          : OutlinedButton(
              onPressed: tap,
              style: OutlinedButton.styleFrom(minimumSize: size),
              child: Text(label),
            );
    }

    String detail(AuditLogEntity log) {
      final pills = _detailPills(log.details);
      return pills.isEmpty ? '—' : pills.join(' · ');
    }

    DateTime at(AuditLogEntity log) =>
        DateTime.tryParse(log.createdAt) ?? DateTime(1970);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              filter('', l10n.all),
              for (final f in filters) filter(f.key, f.label),
            ],
          ),
        ),
        Expanded(
          child: logs.isEmpty
              ? AppEmptyState(
                  icon: Icons.filter_alt_off_outlined,
                  title: l10n.noActionsOfThisType,
                  subtitle: '',
                )
              : AppDataTable<AuditLogEntity>(
                  bottomPadding: 24,
                  rows: logs,
                  initialSortColumn: 3,
                  initialAscending: false,
                  searchText: (log) =>
                      '${_actionLabel(log.action, l10n)} '
                      '${log.userEmail ?? ''} ${detail(log)}',
                  searchHint: l10n.search,
                  columns: [
                    AppTableColumn(
                      label: l10n.colAction,
                      sortValue: (log) => _actionLabel(log.action, l10n),
                      cell: (log) => Row(
                        children: [
                          Icon(
                            _icon(log.action),
                            size: 18,
                            color: log.action.startsWith('delete')
                                ? AppColors.dangerText
                                : AppColors.iconMuted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppCellText(
                              _actionLabel(log.action, l10n),
                              strong: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppTableColumn(
                      label: l10n.user,
                      showFrom: 600,
                      measure: (log) => log.userEmail ?? l10n.system,
                      sortValue: (log) => log.userEmail ?? '',
                      cell: (log) => AppCellText(
                        log.userEmail ?? l10n.system,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    AppTableColumn(
                      label: l10n.colDetails,
                      showFrom: 760,
                      // Room for "FAC-2026-0066 · AV-2026-0001 · the reason".
                      maxWidth: 460,
                      measure: detail,
                      sortValue: detail,
                      cell: (log) => AppCellText(detail(log)),
                    ),
                    AppTableColumn(
                      label: l10n.colDateTime,
                      numeric: true,
                      measure: (log) => formatDateTime(at(log)),
                      sortValue: at,
                      cell: (log) => AppCellText(
                        formatDateTime(at(log)),
                        numeric: true,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(auditProvider);
    final l10n = AppLocalizations.of(context)!;
    final filters = _filters(l10n);

    final logs = selectedFilter == null
        ? state.logs
        : state.logs.where((l) => l.action.contains(selectedFilter!)).toList();
    final subtitle = state.logs.isEmpty
        ? null
        // "25 entries", or "6 of 25 entries" while a filter is on.
        : logs.length == state.logs.length
        ? l10n.auditEntries(logs.length)
        : l10n.auditEntriesFiltered(logs.length, state.logs.length);
    final wide = isDesktopLayout(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: wide
          ? AppPageHeader(
              title: l10n.auditLog,
              subtitle: subtitle,
              icon: Icons.history,
              color: AppColors.primary,
              actions: [
                AppHeaderAction(
                  icon: Icons.refresh,
                  tooltip: l10n.refresh,
                  onTap: () => ref.read(auditProvider.notifier).load(),
                ),
              ],
            )
          : AppDetailTopBar(title: l10n.auditLog, subtitle: subtitle)
                as PreferredSizeWidget,
      body: state.isLoading
          ? AppSkeletonList(semanticLabel: l10n.loading)
          : state.error != null
          // Access is enforced by the router guard; an error here is a
          // failed load, so offer Retry rather than "restricted access".
          ? AppErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.serverUnreachable,
              retryLabel: l10n.retry,
              onRetry: () => ref.read(auditProvider.notifier).load(),
            )
          : state.logs.isEmpty
          ? AppEmptyState(
              icon: Icons.history,
              title: l10n.noActionsRecorded,
              subtitle: '',
            )
          : isDesktopLayout(context)
          ? _web(logs, filters, l10n)
          : AppContentFrame(
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  AppFilterChips<String>(
                    options: [
                      AppChipOption(value: '', label: l10n.all),
                      for (final f in filters)
                        AppChipOption(value: f.key, label: f.label),
                    ],
                    selected: selectedFilter ?? '',
                    onSelected: (k) =>
                        setState(() => selectedFilter = k.isEmpty ? null : k),
                  ),
                  Expanded(
                    child: logs.isEmpty
                        ? AppEmptyState(
                            icon: Icons.filter_alt_off_outlined,
                            title: l10n.noActionsOfThisType,
                            subtitle: '',
                          )
                        : RefreshIndicator(
                            onRefresh: () =>
                                ref.read(auditProvider.notifier).load(),
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.page,
                                0,
                                AppSpacing.page,
                                28,
                              ),
                              children: _days(logs, l10n),
                            ),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
