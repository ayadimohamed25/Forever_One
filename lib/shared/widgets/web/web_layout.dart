import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import 'web_top_bar.dart';

// The page pieces of the web layout: a scrolling page with a side column,
// white cards, the lines table of an invoice and its totals.

/// A detail or form page: [main] on the left, [side] (totals, actions) on the
/// right. Without [side], one column [maxWidth] wide, centred.
class WebPage extends StatelessWidget {
  const WebPage({
    super.key,
    required this.main,
    this.side = const [],
    this.sideWidth = 380,
    this.maxWidth = WebTopBar.maxWidth - 2 * WebTopBar.padding,
    this.center = false,
  });

  final List<Widget> main;
  final List<Widget> side;
  final double sideWidth;
  final double maxWidth;

  /// Centre the columns in the page (narrow forms).
  final bool center;

  @override
  Widget build(BuildContext context) {
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 20),
          children[i],
        ],
      ],
    );
    return ListView(
      padding: const EdgeInsets.all(WebTopBar.padding),
      children: [
        Align(
          alignment: center ? Alignment.topCenter : Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: side.isEmpty
                ? column(main)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: column(main)),
                      const SizedBox(width: 24),
                      SizedBox(width: sideWidth, child: column(side)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// A white card with an optional caps title.
class WebCard extends StatelessWidget {
  const WebCard({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            // A card with no padding (a table) still insets its title.
            Padding(
              padding: padding == EdgeInsets.zero
                  ? const EdgeInsets.fromLTRB(24, 20, 24, 16)
                  : const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title!.toUpperCase(),
                        style: AppTheme.labelSm,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

/// A label and an amount, one line of a totals card.
class WebAmountRow extends StatelessWidget {
  const WebAmountRow(
    this.label,
    this.value, {
    super.key,
    this.strong = false,
    this.color,
  });

  final String label;
  final String value;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTheme.font(
              size: strong ? 15 : 14,
              weight: strong ? FontWeight.w600 : FontWeight.w400,
              color: strong ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: AppTheme.font(
            size: strong ? 17 : 14,
            weight: strong ? FontWeight.w700 : FontWeight.w500,
            tabularFigures: true,
            color: color ?? AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );
}

/// One cell row of a [WebLineTable]: the first column takes the free width,
/// the others have fixed widths and are right-aligned.
class WebLineTable extends StatelessWidget {
  const WebLineTable({
    super.key,
    required this.headers,
    required this.widths,
    required this.rows,
    this.left = const {},
  });

  final List<String> headers;

  /// Widths of every column after the first; null takes a share of the rest.
  final List<double?> widths;

  /// Columns after the first that hold words, not figures.
  final Set<int> left;
  final List<List<Widget>> rows;

  // A column of words stands clear of the figures before it.
  Widget _cell(int i, Widget child) => Padding(
    padding: EdgeInsets.only(left: left.contains(i) ? 24 : 0),
    child: Align(
      alignment: left.contains(i)
          ? Alignment.centerLeft
          : Alignment.centerRight,
      child: child,
    ),
  );

  Widget _row(List<Widget> cells, {Color? color, double height = 56}) =>
      Container(
        constraints: BoxConstraints(minHeight: height),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          border: const Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(child: cells.first),
            for (var i = 1; i < cells.length; i++)
              widths[i - 1] == null
                  ? Expanded(child: _cell(i, cells[i]))
                  : SizedBox(width: widths[i - 1], child: _cell(i, cells[i])),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final head = AppTheme.font(
      size: 12,
      weight: FontWeight.w600,
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _row(
          [for (final h in headers) Text(h, maxLines: 1, style: head)],
          color: AppColors.surfaceAlt,
          height: 40,
        ),
        for (final r in rows) _row(r),
      ],
    );
  }
}

/// The totals of an invoice form with its main button.
class WebTotalsCard extends StatelessWidget {
  const WebTotalsCard({
    super.key,
    required this.subtotal,
    required this.vat,
    required this.total,
    required this.buttonLabel,
    required this.onPressed,
    this.loading = false,
  });

  final double subtotal;
  final double vat;
  final double total;
  final String buttonLabel;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return WebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WebAmountRow(l10n.subtotalHt, formatDT(subtotal)),
          WebAmountRow(l10n.totalVat, formatDT(vat)),
          const Divider(height: 24),
          WebAmountRow(l10n.colTotalInclVat, formatDT(total), strong: true),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: FilledButton(
              onPressed: loading ? null : onPressed,
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Text(buttonLabel),
            ),
          ),
        ],
      ),
    );
  }
}
