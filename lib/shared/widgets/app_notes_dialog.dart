import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Edits a document's notes: the one field a confirmed invoice or a received
/// purchase still lets you change. Returns the new text ('' clears it), or
/// null when the user closes the dialog without saving.
Future<String?> showNotesDialog(BuildContext context, {String? initial}) {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController(text: initial ?? '');
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.editNotes),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 1000,
          minLines: 3,
          maxLines: 6,
          textInputAction: TextInputAction.newline,
          style: AppTheme.fieldText,
          decoration: InputDecoration(hintText: l10n.notes),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(controller.text.trim()),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
}

/// The line at the top of a New sale / New purchase opened by Correct: which
/// document was cancelled and what to do next.
class AppCorrectionBanner extends StatelessWidget {
  const AppCorrectionBanner(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.infoSoft,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: AppColors.infoBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, size: 20, color: AppColors.infoText),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: AppTheme.font(size: 14, color: AppColors.infoText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
