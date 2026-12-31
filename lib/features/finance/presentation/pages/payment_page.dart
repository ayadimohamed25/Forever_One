import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/payment_provider.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/errors/error_text.dart';
import '../../../purchases/presentation/providers/purchase_provider.dart';
import '../../../sales/presentation/providers/sale_provider.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../shared/widgets/unsaved_changes.dart';

/// Records a payment on one invoice (Stitch "Payment"): title "Payment",
/// subtitle "customer · invoice number", the balance card with its progress,
/// then the amount, "Pay full amount", the method and "Record payment"
/// fixed at the bottom.
class PaymentPage extends ConsumerStatefulWidget {
  final String? saleId;
  final String? purchaseId;

  /// The customer or supplier.
  final String party;

  /// The invoice number when the caller has it; otherwise the screen looks
  /// it up (customer history and notifications don't carry it).
  final String? reference;

  /// The due date when the caller has it: an unpaid invoice past it shows
  /// "Overdue · N days" on the balance card.
  final DateTime? dueDate;

  const PaymentPage({
    super.key,
    this.saleId,
    this.purchaseId,
    required this.party,
    this.reference,
    this.dueDate,
  });

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> with UnsavedChanges<PaymentPage> {
  final amountController = TextEditingController();
  String method = 'cash';
  late String? _reference = widget.reference;
  late DateTime? _dueDate = widget.dueDate;

  /// Reads the invoice number and, for a sale, the due date from the sale /
  /// purchase detail (the same read the side panels use) when the caller
  /// didn't pass them (customer history and notifications don't carry them).
  Future<void> _loadReference() async {
    final hasRef = _reference != null && _reference!.isNotEmpty;
    final needsDue = widget.saleId != null && _dueDate == null;
    if (hasRef && !needsDue) return;
    String? found;
    if (widget.saleId != null) {
      final r = await ref
          .read(saleRepositoryProvider)
          .getSaleDetail(widget.saleId!);
      found = r.fold((_) => null, (d) => d.sale.displayNumber);
      final due = r.fold((_) => null, (d) => d.sale.dueDate);
      if (mounted && due != null && _dueDate == null) {
        setState(() => _dueDate = due);
      }
      if (hasRef) return;
    } else if (widget.purchaseId != null) {
      final r = await ref
          .read(purchaseRepositoryProvider)
          .getPurchaseDetail(widget.purchaseId!);
      found = r.fold((_) => null, (d) => d.purchase.displayNumber);
    }
    if (mounted && found != null && found.isNotEmpty) {
      setState(() => _reference = found);
    }
  }

  @override
  List<Object?> get formValues => [
    method,
    amountController.text,
  ];

  /// A payment is on its way: a second tap must not send it twice.
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (widget.saleId != null) {
        ref.read(paymentProvider.notifier).loadSaleBalance(widget.saleId!);
      } else if (widget.purchaseId != null) {
        ref
            .read(paymentProvider.notifier)
            .loadPurchaseBalance(widget.purchaseId!);
      }
      _loadReference();
    });
    markClean();
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final amount =
        double.tryParse(amountController.text.replaceAll(',', '.').trim()) ?? 0;
    if (amount <= 0 || _sending) return;
    setState(() => _sending = true);
    await ref
        .read(paymentProvider.notifier)
        .pay(
          saleId: widget.saleId,
          purchaseId: widget.purchaseId,
          amount: amount,
          method: method,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    // Refused (above the balance, no network): the amount stays to be fixed.
    if (ref.read(paymentProvider).error != null) return;
    amountController.clear();
    // Saved: leaving now loses nothing.
    markClean();
  }

  Map<String, ({String label, IconData icon})> _methods(AppLocalizations l10n) {
    return {
      'cash': (label: l10n.cash, icon: Icons.payments_outlined),
      'bank_transfer': (
        label: l10n.bankTransfer,
        icon: Icons.account_balance_outlined,
      ),
      'check': (label: l10n.check, icon: Icons.edit_note),
    };
  }

  static BoxDecoration get _card => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.sheet),
    border: Border.all(color: AppColors.border),
    boxShadow: AppColors.cardShadow,
  );

  Widget _line(
    String label,
    double value, {
    bool strong = false,
    Color? color,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: strong ? 6 : 4),
      child: Row(
        children: [
          Text(
            label,
            style: strong
                ? AppTheme.font(size: 16, weight: FontWeight.w700)
                : AppTheme.font(size: 16, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                formatDT(value),
                style: AppTheme.font(
                  size: strong ? 30 : 17,
                  weight: strong ? FontWeight.w800 : FontWeight.w600,
                  tabularFigures: true,
                  color: color ?? AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The pill on the balance card: paid, overdue (with days), partially
  /// paid or unpaid.
  Widget _status(
    AppLocalizations l10n,
    double total,
    double paid,
    double balance,
  ) {
    if (balance <= 0.009) return const AppStatusPill(AppStatus.paid);
    final due = _dueDate;
    final today = DateUtils.dateOnly(DateTime.now());
    if (due != null && DateUtils.dateOnly(due).isBefore(today)) {
      final days = today.difference(DateUtils.dateOnly(due)).inDays;
      return AppPillBox(
        label: l10n.overdueDays(days),
        tone: AppStatusTone.danger,
        dot: true,
      );
    }
    return AppStatusPill(
      paid > 0.009 ? AppStatus.partiallyPaid : AppStatus.unpaid,
    );
  }

  @override
  String leaveTitle(AppLocalizations l10n) => l10n.discardPaymentTitle;

  @override
  Widget build(BuildContext context) =>
      guardLeave(context, _buildForm(context));

  Widget _buildForm(BuildContext context) {
    final state = ref.watch(paymentProvider);
    final l10n = AppLocalizations.of(context)!;
    final methods = _methods(l10n);

    ref.listen(paymentProvider, (previous, next) {
      if (next.error != null) {
        AppSnack.error(context, errorText(next.error, l10n));
      }
    });

    final balance = state.balance;
    final isPaid = balance != null && balance.balance <= 0.009;
    final desktop = isDesktopLayout(context);
    final progress = balance != null && balance.total > 0
        ? (balance.paid / balance.total).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(
        title: l10n.payment,
        subtitle: [
          widget.party,
          if (_reference != null && _reference!.isNotEmpty) _reference!,
        ].join(' · '),
      ),
      // On the web the button sits in the form card.
      bottomNavigationBar: balance == null || isPaid || desktop
          ? null
          : AppFixedActionButton(
              label: l10n.recordThePayment,
              loading: state.isLoading || _sending,
              onPressed: _pay,
            ),
      body: state.isLoading && balance == null || balance == null
          ? const Center(child: CircularProgressIndicator())
          : Builder(
              builder: (context) {
                final balanceCard = Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              (isPaid ? l10n.paidInFull : l10n.balanceDue)
                                  .toUpperCase(),
                              style: AppTheme.labelSm.copyWith(fontSize: 13),
                            ),
                          ),
                          _status(
                            l10n,
                            balance.total,
                            balance.paid,
                            balance.balance,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.percentSettled(
                                (progress * 100).toStringAsFixed(0),
                              ),
                              style: AppTheme.font(
                                size: 15,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            '${formatAmount(balance.paid)} / ${formatDT(balance.total)}',
                            style: AppTheme.font(
                              size: 15,
                              tabularFigures: true,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: AppColors.primarySoft,
                          valueColor: AlwaysStoppedAnimation(
                            isPaid ? AppColors.success : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                        ),
                        child: Column(
                          children: [
                            _line(l10n.total, balance.total),
                            _line(l10n.alreadyPaid, balance.paid),
                            _line(
                              l10n.remainingDue,
                              balance.balance,
                              strong: true,
                              color: isPaid
                                  ? AppColors.successText
                                  : AppColors.dangerText,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
                final formCard = isPaid
                    ? null
                    : Container(
                        padding: const EdgeInsets.all(20),
                        decoration: _card,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.recordPayment,
                              style: AppTheme.heading(size: 22),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.amount,
                                    style: AppTheme.font(
                                      size: 16,
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => setState(() {
                                    amountController.text = balance.balance
                                        .toStringAsFixed(2);
                                  }),
                                  child: Text(
                                    l10n.payFullAmount,
                                    style: AppTheme.font(
                                      size: 15,
                                      weight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            TextField(
                              controller: amountController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]'),
                                ),
                              ],
                              textAlign: TextAlign.right,
                              style: AppTheme.font(
                                size: 28,
                                weight: FontWeight.w700,
                                tabularFigures: true,
                              ),
                              decoration: InputDecoration(
                                hintText: '0.00',
                                hintStyle: AppTheme.font(
                                  size: 28,
                                  weight: FontWeight.w700,
                                  color: AppColors.textMuted,
                                ),
                                fillColor: AppColors.surface,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                suffixIcon: Padding(
                                  padding: const EdgeInsets.only(right: 16),
                                  child: Align(
                                    widthFactor: 1,
                                    child: Text(
                                      'DT',
                                      style: AppTheme.font(
                                        size: 18,
                                        weight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              l10n.paymentMethod,
                              style: AppTheme.font(
                                size: 16,
                                weight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                for (final e in methods.entries) ...[
                                  if (e.key != methods.keys.first)
                                    const SizedBox(width: 10),
                                  Expanded(
                                    child: _MethodTile(
                                      label: e.value.label,
                                      icon: e.value.icon,
                                      selected: method == e.key,
                                      onTap: () =>
                                          setState(() => method = e.key),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (desktop) ...[
                              const SizedBox(height: 24),
                              SizedBox(
                                height: 44,
                                child: FilledButton(
                                  onPressed: state.isLoading || _sending ? null : _pay,
                                  child: Text(l10n.recordThePayment),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                if (desktop) {
                  return WebPage(
                    maxWidth: 1040,
                    main: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: balanceCard),
                          if (formCard != null) ...[
                            const SizedBox(width: 24),
                            Expanded(child: formCard),
                          ],
                        ],
                      ),
                    ],
                  );
                }
                return AppContentFrame(
                  maxWidth: 720,
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.page),
                    children: [
                      balanceCard,
                      if (formCard != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        formCard,
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// A payment method: navy with white text when chosen, white otherwise.
class _MethodTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _MethodTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.textPrimary;
    return AppPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
        height: 80,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.fieldBorder,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: fg),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: AppTheme.font(
                  size: 15,
                  weight: FontWeight.w500,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
