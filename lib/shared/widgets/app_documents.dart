import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// A PDF of an invoice (the invoice itself, or its credit note) and what the
/// user can do with it.
class AppDocument {
  /// "Invoice" / "Credit note".
  final String label;

  /// FAC-2026-0029 / AV-2026-0001.
  final String number;
  final VoidCallback onOpen;
  final VoidCallback onDownload;
  final VoidCallback onShare;

  const AppDocument({
    required this.label,
    required this.number,
    required this.onOpen,
    required this.onDownload,
    required this.onShare,
  });
}

/// The documents of an invoice, one row each: the PDF icon, what it is and
/// its number, then Open, Download and Share as labelled buttons (no
/// icon-only buttons: each says what it does).
class AppDocumentList extends StatelessWidget {
  final List<AppDocument> documents;

  /// Phones: larger type and buttons that fill the row.
  final bool phone;

  const AppDocumentList({super.key, required this.documents, this.phone = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < documents.length; i++)
          Container(
            padding: EdgeInsets.symmetric(vertical: phone ? 12 : 10),
            decoration: BoxDecoration(
              border: i == documents.length - 1
                  ? null
                  : const Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: _row(l10n, documents[i]),
          ),
      ],
    );
  }

  Widget _row(AppLocalizations l10n, AppDocument d) {
    final title = Row(
      children: [
        Container(
          width: phone ? 40 : 34,
          height: phone ? 40 : 34,
          decoration: BoxDecoration(
            color: AppColors.dangerSoft,
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: Icon(
            Icons.picture_as_pdf_outlined,
            size: phone ? 22 : 18,
            color: AppColors.dangerText,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                d.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.font(
                  size: phone ? 16 : 14,
                  weight: FontWeight.w600,
                ),
              ),
              Text(
                '${d.number}.pdf',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.font(
                  size: phone ? 14 : 12,
                  color: AppColors.textSecondary,
                  tabularFigures: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    // Icon above the label: a third of a phone row is too narrow for
    // "Download" / "Télécharger" beside an icon. The label still shrinks
    // rather than clips on the narrowest screens.
    Widget button(IconData icon, String text, VoidCallback onTap, String key) =>
        OutlinedButton(
          key: ValueKey('doc-$key-${d.number}'),
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            minimumSize: Size(0, phone ? 64 : 56),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: phone ? 22 : 20),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text,
                  maxLines: 1,
                  style: AppTheme.font(
                    size: phone ? 14 : 13,
                    weight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        );
    final buttons = [
      button(Icons.open_in_new, l10n.docOpen, d.onOpen, 'open'),
      button(Icons.download_outlined, l10n.docDownload, d.onDownload, 'download'),
      button(Icons.share_outlined, l10n.docShare, d.onShare, 'share'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        SizedBox(height: phone ? 12 : 10),
        Row(
          children: [
            for (var i = 0; i < buttons.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: buttons[i]),
            ],
          ],
        ),
      ],
    );
  }
}
