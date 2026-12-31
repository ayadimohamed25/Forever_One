import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/app_localizations.dart';
import 'app_documents.dart';
import 'app_motion.dart';
import 'app_layout.dart';
import 'app_side_panel.dart';
import 'app_shell.dart';
import 'web/web_layout.dart';

/// One line of an invoice shown in a panel.
class AppInvoiceLine {
  final String name;
  final int quantity;
  final double amount; // excl. VAT
  const AppInvoiceLine(this.name, this.quantity, this.amount);
}

/// The content of a sale or purchase side panel: who, status and dates,
/// totals, lines and actions. Sales and purchases share it so both panels
/// read the same way.
class AppInvoicePanel extends StatelessWidget {
  final String party;
  final String? reference;
  final Widget status;
  final String dates;
  final double subtotal;
  final double vat;

  /// Timbre fiscal, already inside [total] (sales only; 0 hides the row).
  final double stampDuty;
  final double total;
  final double paid;
  final List<AppInvoiceLine> lines;
  final List<Widget> actions;

  /// A cancelled invoice: its credit note and the reason, under the dates.
  final String? notice;

  /// A cancelled invoice owes nothing, whatever was left unpaid.
  final bool cancelled;

  /// Full-screen phone invoice: the total is the hero, with a paid / left
  /// bar under it (actions live in the page's bottom bar instead).
  final bool phone;

  /// Web side panel: opens the invoice as a full page from its number.
  final VoidCallback? onOpen;

  /// The document's notes: the only thing a confirmed invoice or a received
  /// purchase still lets you change, through [onEditNotes] (null: read-only).
  final String? notes;
  final VoidCallback? onEditNotes;

  /// The PDFs of this invoice (the invoice, and its credit note once
  /// cancelled), each with Open, Download and Share, under the buttons on
  /// web. Phones show them through [AppInvoicePage.documents] instead, under
  /// the page's buttons. Empty: no section.
  final List<AppDocument> documents;

  const AppInvoicePanel({
    super.key,
    required this.party,
    required this.reference,
    required this.status,
    required this.dates,
    required this.subtotal,
    required this.vat,
    this.stampDuty = 0,
    required this.total,
    required this.paid,
    required this.lines,
    required this.actions,
    this.notice,
    this.cancelled = false,
    this.phone = false,
    this.onOpen,
    this.notes,
    this.onEditNotes,
    this.documents = const [],
  });

  bool get _hasStamp => stampDuty > 0.0005;

  bool get _hasNotes => (notes ?? '').trim().isNotEmpty;
  bool get _showNotes => _hasNotes || onEditNotes != null;

  Widget _notesText(AppLocalizations l10n, {double size = 15}) => Text(
    _hasNotes ? notes!.trim() : l10n.noNotes,
    style: AppTheme.font(
      size: size,
      color: _hasNotes ? AppColors.textPrimary : AppColors.textSecondary,
    ),
  );

  Widget? _notesButton(AppLocalizations l10n) => onEditNotes == null
      ? null
      : TextButton.icon(
          onPressed: onEditNotes,
          icon: const Icon(Icons.edit_note_outlined, size: 20),
          label: Text(l10n.editNotes),
        );

  double get _left => cancelled || total - paid <= 0.009 ? 0.0 : total - paid;

  static BoxDecoration get _card => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.sheet),
    border: Border.all(color: AppColors.border),
    boxShadow: AppColors.cardShadow,
  );

  Widget _notice() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.neutralSoft,
      borderRadius: BorderRadius.circular(AppRadius.control),
      border: Border.all(color: AppColors.neutralBorder),
    ),
    child: Text(
      notice!,
      style: AppTheme.font(size: 14, color: AppColors.neutralText),
    ),
  );

  /// Phones (Stitch "Invoice"): who + status, the total with its progress,
  /// the line items, then the totals, each in its own white card.
  Widget _phone(BuildContext context, AppLocalizations l10n) {
    final left = _left;
    Widget card(List<Widget> children) => Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.gap),
      padding: const EdgeInsets.all(20),
      decoration: _card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: AppTheme.labelSm.copyWith(fontSize: 13),
      ),
    );
    Widget sum(String a, String b, {bool strong = false, bool dark = false}) =>
        Padding(
          padding: EdgeInsets.symmetric(vertical: strong ? 4 : 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  a,
                  style: strong
                      ? AppTheme.heading(size: 20)
                      : AppTheme.font(
                          size: 16,
                          color: dark
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                ),
              ),
              Text(
                b,
                style: strong
                    ? AppTheme.heading(size: 20, tabularFigures: true)
                    : AppTheme.font(size: 16, tabularFigures: true),
              ),
            ],
          ),
        );

    final sections = <Widget>[
      card([
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                party,
                maxLines: 2,
                style: AppTheme.heading(size: 22),
              ),
            ),
            const SizedBox(width: 12),
            Padding(padding: const EdgeInsets.only(top: 3), child: status),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          dates,
          style: AppTheme.font(size: 15, color: AppColors.textSecondary),
        ),
        if (notice != null) ...[const SizedBox(height: 10), _notice()],
      ]),
      card([
        label(l10n.totalAmount),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatDT(total),
            style: AppTheme.heading(
              size: 34,
              height: 1.15,
              tabularFigures: true,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: total <= 0 ? 1 : (paid / total).clamp(0, 1).toDouble(),
            minHeight: 8,
            backgroundColor: AppColors.primarySoft,
            valueColor: AlwaysStoppedAnimation(
              left <= 0 ? AppColors.success : AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                '${l10n.paid} ${formatDT(paid)}',
                style: AppTheme.font(
                  size: 15,
                  tabularFigures: true,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              '${l10n.colBalance} ${formatDT(left)}',
              style: AppTheme.font(
                size: 16,
                weight: FontWeight.w700,
                tabularFigures: true,
              ),
            ),
          ],
        ),
      ]),
      if (lines.isNotEmpty)
        card([
          // Line amounts are before VAT; the totals below add it.
          label('${l10n.lineItems} · ${l10n.exclVatShort}'),
          for (var i = 0; i < lines.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: i == lines.length - 1
                    ? null
                    : const Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${lines[i].name}\u00A0×\u00A0${lines[i].quantity}',
                      maxLines: 2,
                      style: AppTheme.font(size: 16),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatDT(lines[i].amount),
                    style: AppTheme.font(
                      size: 16,
                      weight: FontWeight.w700,
                      tabularFigures: true,
                    ),
                  ),
                ],
              ),
            ),
        ]),
      card([
        sum(l10n.subtotalHt, formatDT(subtotal)),
        sum(l10n.totalVat, formatDT(vat)),
        if (_hasStamp) sum(l10n.stampDuty, formatDT(stampDuty)),
        sum(l10n.colTotalInclVat, formatDT(total), dark: true),
        sum(l10n.paid, formatDT(paid)),
        const Divider(height: 20),
        sum(l10n.colBalance, formatDT(left), strong: true),
      ]),
      if (_showNotes)
        card([
          // The label sits on the button's centre line, not above it.
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.notes.toUpperCase(),
                  style: AppTheme.labelSm.copyWith(fontSize: 13),
                ),
              ),
              ?_notesButton(l10n),
            ],
          ),
          const SizedBox(height: 4),
          _notesText(l10n, size: 16),
        ]),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++)
          AppEntrance(index: i, stagger: AppMotion.stagger, child: sections[i]),
      ],
    );
  }

  /// The web buttons: the main one takes the free width. Three don't fit one
  /// row of the panel, so they stack.
  Widget _actionRow() => actions.length > 2
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              actions[i],
            ],
          ],
        )
      : Row(
          children: [
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              if (i == 0) Expanded(child: actions[i]) else actions[i],
            ],
          ],
        );

  List<Widget> _totalRows(AppLocalizations l10n) {
    final left = _left;
    return [
      WebAmountRow(l10n.subtotalHt, formatDT(subtotal)),
      WebAmountRow(l10n.totalVat, formatDT(vat)),
      if (_hasStamp) WebAmountRow(l10n.stampDuty, formatDT(stampDuty)),
      const Divider(height: 16),
      WebAmountRow(l10n.colTotalInclVat, formatDT(total), strong: true),
      WebAmountRow(l10n.paid, formatDT(paid)),
      const Divider(height: 16),
      WebAmountRow(l10n.colBalance, formatDT(left), strong: true),
    ];
  }

  /// Web side panel: who and when, the lines, the totals, the buttons.
  Widget _webPanel(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if ((reference ?? '').isNotEmpty)
        Row(
          children: [
            Text(
              reference!,
              style: AppTheme.font(
                size: 12,
                weight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            if (onOpen != null)
              IconButton(
                tooltip: l10n.openInvoice,
                onPressed: onOpen,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.open_in_full,
                  size: 14,
                  color: AppColors.iconMuted,
                ),
              ),
          ],
        ),
      Padding(
        padding: const EdgeInsets.only(right: 32, top: 2),
        child: Text(
          party,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.heading(size: 18),
        ),
      ),
      const SizedBox(height: 4),
      Text(dates, style: AppTheme.label),
      const SizedBox(height: 10),
      Align(alignment: Alignment.centerLeft, child: status),
      if (notice != null) ...[const SizedBox(height: 10), _notice()],
      AppPanelSection(
        title: l10n.lineItems,
        child: Column(
          children: [
            for (final line in lines)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${line.name}\u00A0×\u00A0${line.quantity}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formatDT(line.amount),
                      style: AppTheme.font(size: 14, tabularFigures: true),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      ..._totalRows(l10n),
      if (_showNotes)
        AppPanelSection(
          title: l10n.notes,
          trailing: _notesButton(l10n),
          child: _notesText(l10n, size: 14),
        ),
      if (actions.isNotEmpty) ...[const SizedBox(height: 18), _actionRow()],
      // After the buttons, so Record payment stays where it was.
      if (documents.isNotEmpty)
        AppPanelSection(
          title: l10n.documents,
          child: AppDocumentList(documents: documents),
        ),
    ],
  );

  /// Web invoice page: party and lines on the left, amounts and buttons on
  /// the right.
  Widget _webPage(BuildContext context, AppLocalizations l10n) {
    final left = _left;
    final head = [
      WebCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(party, style: AppTheme.heading(size: 18)),
                status,
              ],
            ),
            const SizedBox(height: 6),
            Text(
              dates,
              style: AppTheme.font(size: 14, color: AppColors.textSecondary),
            ),
            if (notice != null) ...[const SizedBox(height: 12), _notice()],
          ],
        ),
      ),
      const SizedBox(height: 20),
      WebCard(
        title: l10n.lineItems,
        padding: EdgeInsets.zero,
        child: WebLineTable(
          headers: [
            l10n.product,
            l10n.qtyShort,
            '${l10n.price} ${l10n.exclVatShort}',
            '${l10n.total} ${l10n.exclVatShort}',
          ],
          widths: AppBreakpoints.isNarrowWeb(context)
              ? const [56, 100, 100]
              : const [80, 150, 150],
          rows: [
            for (final line in lines)
              [
                Text(
                  line.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body,
                ),
                Text(
                  '${line.quantity}',
                  style: AppTheme.font(size: 14, tabularFigures: true),
                ),
                Text(
                  formatAmount(
                    line.quantity == 0 ? 0 : line.amount / line.quantity,
                  ),
                  style: AppTheme.font(
                    size: 14,
                    tabularFigures: true,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  formatAmount(line.amount),
                  style: AppTheme.font(
                    size: 14,
                    weight: FontWeight.w600,
                    tabularFigures: true,
                  ),
                ),
              ],
          ],
        ),
      ),
      if (_showNotes) ...[
        const SizedBox(height: 20),
        WebCard(
          title: l10n.notes,
          trailing: _notesButton(l10n),
          child: Align(
            alignment: Alignment.centerLeft,
            child: _notesText(l10n, size: 14),
          ),
        ),
      ],
    ];
    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WebCard(
          title: l10n.totalAmount,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                formatDT(total),
                style: AppTheme.heading(size: 30, tabularFigures: true),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: total <= 0 ? 1 : (paid / total).clamp(0, 1).toDouble(),
                  minHeight: 8,
                  backgroundColor: AppColors.primarySoft,
                  valueColor: AlwaysStoppedAnimation(
                    left <= 0 ? AppColors.success : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l10n.paid} ${formatDT(paid)}',
                      style: AppTheme.label,
                    ),
                  ),
                  Text(
                    '${l10n.colBalance} ${formatDT(left)}',
                    style: AppTheme.font(
                      size: 13,
                      weight: FontWeight.w700,
                      tabularFigures: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        WebCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _totalRows(l10n),
          ),
        ),
        if (actions.isNotEmpty) ...[const SizedBox(height: 20), _actionRow()],
        if (documents.isNotEmpty) ...[
          const SizedBox(height: 20),
          WebCard(
            title: l10n.documents,
            child: AppDocumentList(documents: documents),
          ),
        ],
      ],
    );
    return WebPage.columns(context, main: head, side: side);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (isDesktopLayout(context)) {
      return phone ? _webPage(context, l10n) : _webPanel(l10n);
    }
    return _phone(context, l10n);
  }
}

/// Phones: an invoice on its own screen (Stitch "Invoice"): the invoice
/// number as the title, the cards, then [primary] (Record payment) and
/// [secondary] (Edit) full width under them.
class AppInvoicePage extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? primary;
  final Widget? secondary;

  /// A last, quiet action (Cancel the sale).
  final Widget? tertiary;

  /// The invoice's PDFs, in a card under the buttons (phones).
  final List<AppDocument> documents;

  const AppInvoicePage({
    super.key,
    required this.title,
    required this.body,
    this.primary,
    this.secondary,
    this.tertiary,
    this.documents = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(title: title),
      // The web body lays out its own two columns, buttons included.
      body: isDesktopLayout(context)
          ? WebPage(main: [body])
          : ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                body,
                if (primary != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(height: 56, child: primary),
                ],
                if (secondary != null) ...[
                  const SizedBox(height: AppSpacing.gap),
                  SizedBox(height: 56, child: secondary),
                ],
                if (tertiary != null) ...[
                  const SizedBox(height: AppSpacing.gap),
                  SizedBox(height: 56, child: tertiary),
                ],
                if (documents.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.gap),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    decoration: AppInvoicePanel._card,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.documents.toUpperCase(),
                          style: AppTheme.labelSm.copyWith(fontSize: 13),
                        ),
                        AppDocumentList(documents: documents, phone: true),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
