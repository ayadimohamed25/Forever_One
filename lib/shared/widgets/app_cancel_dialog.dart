import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'app_form_kit.dart';

/// Asks why a sale or purchase is cancelled. Returns the reason (at least 3
/// characters, required) or null when the user keeps the document.
Future<String?> showCancelDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String keepLabel,
}) {
  final l10n = AppLocalizations.of(context)!;
  final reason = TextEditingController();
  String? error;
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              const SizedBox(height: 16),
              // Above the box: the theme never floats a label, and this box
              // opens focused, so a label inside it was never seen.
              ExcludeSemantics(child: AppFieldLabel(l10n.cancelReasonLabel)),
              Semantics(
                label: l10n.cancelReasonLabel,
                child: TextField(
                  controller: reason,
                  autofocus: true,
                  maxLength: 200,
                  minLines: 2,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  style: AppTheme.fieldText,
                  decoration: InputDecoration(
                    errorText: error,
                  ),
                  onChanged: (_) {
                    if (error != null) setState(() => error = null);
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(keepLabel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () {
              final text = reason.text.trim();
              if (text.length < 3) {
                setState(() => error = l10n.cancelReasonRequired);
                return;
              }
              Navigator.of(dialogContext).pop(text);
            },
            child: Text(confirmLabel),
          ),
        ],
      ),
    ),
  );
}
