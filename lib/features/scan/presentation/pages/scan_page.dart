import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/document_provider.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_form_kit.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../core/errors/error_text.dart';
import '../../domain/entities/document_entity.dart';
import '../../../../shared/widgets/web/web_layout.dart';

class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  Uint8List? pickedImage;
  XFile? pickedFile;
  final amountController = TextEditingController();
  final dateController = TextEditingController();
  bool showRawText = false;

  @override
  void dispose() {
    amountController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, imageQuality: 85);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      pickedImage = bytes;
      pickedFile = file;
    });
    await ref.read(scanProvider.notifier).scan(pickedFile!);
    final doc = ref.read(scanProvider).document;
    if (doc != null) {
      amountController.text = doc.extractedAmount?.toStringAsFixed(2) ?? '';
      dateController.text = doc.extractedDate ?? '';
    }
  }

  AppStatusTone _confidenceTone(int confidence) {
    if (confidence >= 70) return AppStatusTone.success;
    if (confidence >= 40) return AppStatusTone.warning;
    return AppStatusTone.danger;
  }

  String _confidenceLabel(int confidence, AppLocalizations l10n) {
    if (confidence >= 70) return l10n.extractionReliable;
    if (confidence >= 40) return l10n.verificationAdvised;
    return l10n.verificationRequired;
  }

  void _validate(String id) {
    final amount =
        double.tryParse(amountController.text.replaceAll(',', '.')) ?? 0;
    if (amount <= 0) return;
    ref
        .read(scanProvider.notifier)
        .confirm(
          id: id,
          amount: amount,
          date: dateController.text.trim().isEmpty
              ? null
              : dateController.text.trim(),
        );
  }

  /// The date as the scanner reads it (dd/mm/yyyy), picked from a calendar.
  Future<void> _pickDate() async {
    final m = RegExp(
      r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})$',
    ).firstMatch(dateController.text.trim());
    var initial = DateTime.now();
    if (m != null) {
      final y = int.parse(m[3]!);
      initial = DateTime(
        y < 100 ? 2000 + y : y,
        int.parse(m[2]!).clamp(1, 12),
        int.parse(m[1]!).clamp(1, 31),
      );
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      // The default heading is cut off in French on the web's wide picker.
      helpText: isDesktopLayout(context)
          ? AppLocalizations.of(context)!.date
          : null,
    );
    if (picked == null) return;
    String two(int v) => v.toString().padLeft(2, '0');
    setState(
      () => dateController.text =
          '${two(picked.day)}/${two(picked.month)}/${picked.year}',
    );
  }

  BoxDecoration get _card => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.sheet),
    border: Border.all(color: AppColors.border),
  );

  Widget _sourceButton(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool outlined = false,
  }) {
    if (outlined) {
      return Expanded(
        child: SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: onTap,
            icon: Icon(icon, size: 20),
            label: Text(label),
          ),
        ),
      );
    }
    return Expanded(
      child: SizedBox(
        height: 56,
        child: FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
          ),
          icon: Icon(icon, size: 22),
          label: Text(
            label,
            style: AppTheme.font(
              size: 16,
              weight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  /// Stitch "Scanner": icon, title, Camera and Gallery, three tips.
  Widget _pickCard(AppLocalizations l10n) {
    Widget tip(String text) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 20,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTheme.font(size: 15, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: _card,
      child: Column(
        children: [
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
            ),
            child: const Icon(
              Icons.document_scanner_outlined,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.photographInvoice,
            textAlign: TextAlign.center,
            style: AppTheme.font(size: 20, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.amountsExtractedAutomatically,
            textAlign: TextAlign.center,
            style: AppTheme.font(size: 15, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              _sourceButton(
                Icons.camera_alt_outlined,
                l10n.camera,
                () => _pickImage(ImageSource.camera),
              ),
              const SizedBox(width: 12),
              _sourceButton(
                Icons.photo_library_outlined,
                l10n.gallery,
                () => _pickImage(ImageSource.gallery),
                outlined: isDesktopLayout(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 4),
          tip(l10n.scanTipFlat),
          tip(l10n.scanTipLight),
          tip(l10n.scanTipTotal),
        ],
      ),
    );
  }

  /// The review, in phone order: saved notice, the photo, the values, the
  /// raw text.
  List<Widget> _review(
    DocumentEntity doc,
    ScanState state,
    AppLocalizations l10n,
  ) => [
              if (state.confirmed) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.successSoft,
                    borderRadius: BorderRadius.circular(AppRadius.sheet),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.successText,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.documentValidated,
                          style: AppTheme.font(
                            size: 15,
                            weight: FontWeight.w600,
                            color: AppColors.successText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
      _thumbCard(doc, l10n),
      const SizedBox(height: 22),
      ..._checkCard(l10n),
      const SizedBox(height: 16),
      _rawCard(doc, l10n),
  ];

  Widget _thumbCard(DocumentEntity doc, AppLocalizations l10n) =>
              Container(
                padding: const EdgeInsets.all(14),
                decoration: _card,
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: pickedImage != null
                          ? Image.memory(
                              pickedImage!,
                              width: 84,
                              height: 104,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 84,
                              height: 104,
                              color: AppColors.primarySoft,
                              child: const Icon(
                                Icons.receipt_long_outlined,
                                color: AppColors.primary,
                              ),
                            ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppPillBox(
                            label: _confidenceLabel(doc.confidence, l10n),
                            tone: _confidenceTone(doc.confidence),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.extractionConfidence(doc.confidence),
                            style: AppTheme.font(
                              size: 15,
                              color: AppColors.textSecondary,
                              tabularFigures: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () => _pickImage(ImageSource.gallery),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                l10n.scanAnother,
                                style: AppTheme.font(
                                  size: 15,
                                  weight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );

  List<Widget> _checkCard(AppLocalizations l10n) => [
              Text(
                l10n.checkAndCorrect,
                style: AppTheme.font(size: 18, weight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: _card,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppFieldLabel(l10n.amount),
                    AppFilledField(
                      controller: amountController,
                      decimal: true,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textAlign: TextAlign.right,
                      suffix: 'DT',
                    ),
                    const SizedBox(height: 16),
                    AppFieldLabel(l10n.date),
                    TextField(
                      controller: dateController,
                      style: AppTheme.font(size: 16, tabularFigures: true),
                      // Same filled look as the amount above.
                      decoration: appFieldDecoration(hint: l10n.dateFormatHint)
                          .copyWith(
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.calendar_today_outlined),
                              tooltip: l10n.date,
                              onPressed: _pickDate,
                            ),
                          ),
                    ),
                  ],
                ),
              ),
  ];

  Widget _rawCard(DocumentEntity doc, AppLocalizations l10n) =>
              Container(
                decoration: _card,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => setState(() => showRawText = !showRawText),
                      borderRadius: BorderRadius.circular(AppRadius.sheet),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.rawExtractedText,
                                style: AppTheme.font(
                                  size: 17,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              showRawText
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (showRawText)
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxHeight: 260),
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(
                            AppRadius.control,
                          ),
                        ),
                        child: SingleChildScrollView(
                          child: Text(
                            doc.rawText.isEmpty
                                ? l10n.noTextDetected
                                // OCR leaves blank lines between lines.
                                : doc.rawText
                                      .replaceAll(RegExp(r'\n\s*\n+'), '\n')
                                      .trim(),
                            style: AppTheme.font(
                              size: 14,
                              height: 1.6,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(scanProvider);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(scanProvider, (previous, next) {
      if (next.confirmed && previous?.confirmed != true) {
        AppSnack.success(context, l10n.documentValidated);
      }
      if (next.error != null) {
        AppSnack.error(context, errorText(next.error, l10n));
      }
    });

    // The provider keeps the last document: only review one picked on this
    // visit, so reopening the page starts clean.
    final doc = state.isLoading || pickedImage == null ? null : state.document;
    final wide = isDesktopLayout(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: wide
          ? AppPageHeader(
              title: l10n.scanDocument,
              icon: Icons.document_scanner_outlined,
              color: AppColors.primary,
            )
          : AppDetailTopBar(title: l10n.scanDocument) as PreferredSizeWidget,
      bottomNavigationBar:
          doc == null || state.confirmed || isDesktopLayout(context)
          ? null
          : AppFixedActionButton(
              label: l10n.validateAndSave,
              onPressed: () => _validate(doc.id),
            ),
      body: isDesktopLayout(context) && doc != null
          // Web: the photo and its text left, the values to check right.
          ? WebPage(
              main: [_thumbCard(doc, l10n), _rawCard(doc, l10n)],
              side: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._checkCard(l10n),
                    const SizedBox(height: 16),
                    state.confirmed
                        ? AppPillBox(
                            label: l10n.documentValidated,
                            tone: AppStatusTone.success,
                          )
                        : FilledButton(
                            onPressed: () => _validate(doc.id),
                            child: Text(l10n.validateAndSave),
                          ),
                  ],
                ),
              ],
            )
          : isDesktopLayout(context) && !state.isLoading
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: _pickCard(l10n),
                ),
              ),
            )
          : AppContentFrame(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            16,
            AppSpacing.page,
            24,
          ),
          children: [
            if (doc == null && !state.isLoading) _pickCard(l10n),

            if (state.isLoading) ...[
              const SizedBox(height: 36),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  l10n.analyzingDocument,
                  style: AppTheme.font(
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],

            // Stitch "Scanner review": thumbnail and confidence, the two
            // editable values, then the raw text.
            if (doc != null) ..._review(doc, state, l10n),
          ],
        ),
      ),
    );
  }
}
