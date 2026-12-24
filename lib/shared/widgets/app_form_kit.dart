import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import 'app_pressable.dart';
import 'app_widgets.dart' show appFieldDecoration;

// The form pieces of the Stitch "New sale" / "New purchase" screens:
//
//   AppSectionLabel   "INVOICE DETAILS" above a card
//   AppFormCard       white card, radius 12, 16 padding
//   AppFieldLabel     a field's label ("Customer", "Warehouse")
//   AppFilledField    light navy filled input (Reference, quantity…)
//   AppFilledDropdown light navy filled dropdown ("Select a product ⌄")
//   AppQtyStepper     − 2 + on light navy
//   AppTotalsBar      subtotal, VAT, the big total and the main button,
//                     fixed at the bottom

/// "INVOICE DETAILS": the grey caps label above a form card.
class AppSectionLabel extends StatelessWidget {
  const AppSectionLabel(this.text, {super.key, this.first = false});
  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4, first ? 4 : 20, 4, 10),
      child: Semantics(
        header: true,
        child: Text(text.toUpperCase(),
            style: AppTheme.labelSm.copyWith(fontSize: 13)),
      ),
    );
  }
}

/// A white form card.
class AppFormCard extends StatelessWidget {
  const AppFormCard({super.key, required this.children, this.padding});
  final List<Widget> children;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// A field label ("Customer").
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: AppTheme.font(
                size: 14,
                weight: FontWeight.w500,
                color: AppColors.textSecondary)),
      );
}

InputDecoration _filled(String? hint, {String? suffix}) =>
    appFieldDecoration(hint: hint, suffix: suffix).copyWith(
        hintStyle: AppTheme.font(size: 17, color: AppColors.textMuted));

/// A light navy filled text field.
class AppFilledField extends StatelessWidget {
  const AppFilledField({
    super.key,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.textAlign = TextAlign.left,
    this.onChanged,
    this.maxLines = 1,
    this.digitsOnly = false,
    this.decimal = false,
    this.suffix,
  });

  /// A unit after the value ("DT"), always visible.
  final String? suffix;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final TextAlign textAlign;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final bool digitsOnly;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType ??
          (digitsOnly
              ? TextInputType.number
              : decimal
                  ? const TextInputType.numberWithOptions(decimal: true)
                  : null),
      inputFormatters: [
        if (digitsOnly) FilteringTextInputFormatter.digitsOnly,
        if (decimal) FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      ],
      textAlign: textAlign,
      maxLines: maxLines,
      onChanged: onChanged,
      style: AppTheme.font(size: 17, tabularFigures: digitsOnly || decimal),
      decoration: _filled(hint, suffix: suffix),
    );
  }
}

/// A light navy filled dropdown ("Select a product ⌄").
class AppFilledDropdown<T> extends StatelessWidget {
  const AppFilledDropdown({
    super.key,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    this.selectedLabel,
  });

  final String hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  /// The text shown in the closed field for an item, when it should be
  /// shorter than the menu's line (the name without "· 26 carton").
  final String Function(T value)? selectedLabel;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      isExpanded: true,
      selectedItemBuilder: selectedLabel == null
          ? null
          : (context) => [
                for (final item in items)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(selectedLabel!(item.value as T),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
              ],
      icon: const Icon(Icons.expand_more, color: AppColors.icon),
      style: AppTheme.font(size: 17),
      decoration: _filled(hint),
      hint: Text(hint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.font(size: 17, color: AppColors.textMuted)),
      borderRadius: BorderRadius.circular(AppRadius.card),
      dropdownColor: AppColors.surface,
    );
  }
}

/// − quantity + on light navy, 48 high.
class AppQtyStepper extends StatelessWidget {
  const AppQtyStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget button(IconData icon, String tip, VoidCallback? onTap) => SizedBox(
          width: 48,
          height: 48,
          child: IconButton(
            tooltip: tip,
            onPressed: onTap,
            icon: Icon(icon, size: 22),
            color: AppColors.textPrimary,
            disabledColor: AppColors.textMuted,
          ),
        );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove, l10n.decrease,
              value > min ? () => onChanged(value - 1) : null),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 32),
            child: Text('$value',
                textAlign: TextAlign.center,
                style: AppTheme.font(
                    size: 18, weight: FontWeight.w600, tabularFigures: true)),
          ),
          button(Icons.add, l10n.increase, () => onChanged(value + 1)),
        ],
      ),
    );
  }
}

/// The fixed bottom of an invoice form: subtotal excl. VAT, VAT, the big
/// total incl. VAT, then the main button (spinner while saving).
class AppTotalsBar extends StatelessWidget {
  const AppTotalsBar({
    super.key,
    required this.subtotal,
    required this.vat,
    this.stampDuty = 0,
    required this.total,
    required this.buttonLabel,
    required this.onPressed,
    this.loading = false,
  });

  final double subtotal;
  final double vat;

  /// Timbre fiscal (sales), already inside [total]; 0 hides the row.
  final double stampDuty;
  final double total;
  final String buttonLabel;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget small(String a, double b) => Row(children: [
          Expanded(
            child: Text(a,
                style: AppTheme.font(size: 15, color: AppColors.textSecondary)),
          ),
          Text(formatDT(b),
              style: AppTheme.font(
                  size: 15,
                  tabularFigures: true,
                  color: AppColors.textSecondary)),
        ]);
    // Same 720px column as the form on wide windows.
    final side =
        ((MediaQuery.sizeOf(context).width - 720) / 2).clamp(0, double.infinity) +
            AppSpacing.page;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppColors.floatingShadow,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(side.toDouble(), 12, side.toDouble(), 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              small(l10n.subtotalHt, subtotal),
              const SizedBox(height: 4),
              small(l10n.totalVat, vat),
              if (stampDuty > 0.0005) ...[
                const SizedBox(height: 4),
                small(l10n.stampDuty, stampDuty),
              ],
              const SizedBox(height: 8),
              Row(children: [
                Text(l10n.colTotalInclVat, style: AppTheme.heading(size: 19)),
                const SizedBox(width: 12),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(formatDT(total),
                        style: AppTheme.heading(
                            size: 30, tabularFigures: true)),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: loading ? null : onPressed,
                  style: FilledButton.styleFrom(
                    textStyle: AppTheme.font(size: 17, weight: FontWeight.w600),
                    disabledBackgroundColor:
                        loading ? AppColors.primary : null,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.card)),
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: Colors.white),
                        )
                      : Text(buttonLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line of an invoice form: name, the unit price and a stock note on the
/// second line, the trash button, then the stepper and the line total.
class AppFormLineCard extends StatelessWidget {
  const AppFormLineCard({
    super.key,
    required this.name,
    required this.detail,
    this.note,
    required this.quantity,
    required this.onQuantity,
    required this.total,
    required this.onRemove,
  });

  final String name;

  /// "89.00 DT excl. VAT".
  final String detail;

  /// "22 in stock" (green text) or "Only 7 in stock" (amber pill).
  final Widget? note;
  final int quantity;
  final ValueChanged<int> onQuantity;
  final double total;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.font(size: 17, weight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Text(note == null ? detail : '$detail ·',
                          style: AppTheme.font(
                              size: 15,
                              tabularFigures: true,
                              color: AppColors.textSecondary)),
                      ?note,
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.removeLine,
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline,
                  color: AppColors.iconMuted),
            ),
          ]),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(children: [
              AppQtyStepper(value: quantity, onChanged: onQuantity),
              const Spacer(),
              Text(formatDT(total),
                  style: AppTheme.font(
                      size: 18, weight: FontWeight.w700, tabularFigures: true)),
            ]),
          ),
        ],
      ),
    );
  }
}

/// An on/off choice in a form card: its label and a short line under it on
/// the left, the switch on the right. The whole row toggles it.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.sub,
    this.switchKey,
  });

  final String label;
  final String? sub;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// For tests: the key of the switch itself.
  final Key? switchKey;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label,
                          style: AppTheme.font(
                              size: 16, weight: FontWeight.w600)),
                      if (sub != null) ...[
                        const SizedBox(height: 2),
                        Text(sub!,
                            style: AppTheme.font(
                                size: 14,
                                tabularFigures: true,
                                color: AppColors.textSecondary)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Switch(key: switchKey, value: value, onChanged: onChanged),
              ]),
            ),
          ),
        ),
      );
}

/// A tappable value row of a form card ("Warehouse / Dépôt Principal ⌄").
class AppValueRow extends StatelessWidget {
  const AppValueRow({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.action,
    this.onTap,
    this.placeholder = false,
  });

  final String label;
  final String value;

  /// [value] is a prompt ("Select a customer"), drawn in grey.
  final bool placeholder;
  final String? sub;

  /// A text action on the right ("Change").
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFieldLabel(label),
              Text(value,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: placeholder
                      ? AppTheme.font(size: 18, color: AppColors.textMuted)
                      : AppTheme.heading(size: 20, weight: FontWeight.w600)),
              if (sub != null) ...[
                const SizedBox(height: 2),
                Text(sub!,
                    style: AppTheme.font(
                        size: 15,
                        tabularFigures: true,
                        color: AppColors.textSecondary)),
              ],
            ],
          ),
        ),
        if (action != null)
          Text(action!,
              style: AppTheme.font(
                  size: 16,
                  weight: FontWeight.w600,
                  color: AppColors.primary)),
      ]),
    );
    if (onTap == null) return content;
    return AppPressable(
      onTap: onTap,
      semanticLabel: '$label $value ${action ?? ''}',
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: content,
    );
  }
}

/// Picks one item in a bottom sheet (customer, warehouse…).
Future<T?> showAppPicker<T>({
  required BuildContext context,
  required String title,
  required List<(T value, String label, String? sub)> items,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (sheet) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(title, style: AppTheme.heading(size: 20)),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final (v, label, sub) in items)
                    ListTile(
                      minTileHeight: 56,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 24),
                      title: Text(label,
                          style: AppTheme.font(
                              size: 16,
                              weight: v == selected
                                  ? FontWeight.w600
                                  : FontWeight.w400)),
                      subtitle: sub == null
                          ? null
                          : Text(sub,
                              style: AppTheme.font(
                                  size: 14, color: AppColors.textSecondary)),
                      trailing: v == selected
                          ? const Icon(Icons.check, color: AppColors.primary)
                          : null,
                      onTap: () => Navigator.of(sheet).pop(v),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
