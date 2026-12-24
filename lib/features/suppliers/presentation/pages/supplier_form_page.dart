import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../domain/entities/supplier_entity.dart';
import '../../domain/repositories/supplier_repository.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../shared/widgets/unsaved_changes.dart';
import '../../../../core/router/screen_routes.dart';

/// Opens the supplier form as a full page (like every other form) and
/// returns what the user saved, or null if they backed out.
Future<SupplierInput?> openSupplierForm(
  BuildContext context, {
  SupplierEntity? existing,
}) {
  return openScreen<SupplierInput>(context, existing == null ? '/suppliers/new' : '/suppliers/${existing.id}/edit', (_) => SupplierFormPage(existing: existing));
}

class SupplierFormPage extends StatefulWidget {
  final SupplierEntity? existing;
  const SupplierFormPage({super.key, this.existing});

  @override
  State<SupplierFormPage> createState() => _SupplierFormPageState();
}

class _SupplierFormPageState extends State<SupplierFormPage> with UnsavedChanges<SupplierFormPage> {
  late final TextEditingController nameController;
  late final TextEditingController contactController;
  late final TextEditingController phoneController;
  late final TextEditingController emailController;
  late final TextEditingController addressController;
  late final TextEditingController taxIdController;
  late final TextEditingController bankController;
  late final TextEditingController notesController;
  late final TextEditingController leadTimeController;
  late final TextEditingController paymentTermsController;

  bool get isEdit => widget.existing != null;

  @override
  List<Object?> get formValues => [
    nameController.text,
    contactController.text,
    phoneController.text,
    emailController.text,
    addressController.text,
    taxIdController.text,
    bankController.text,
    notesController.text,
    leadTimeController.text,
    paymentTermsController.text,
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    nameController = TextEditingController(text: e?.name ?? '');
    contactController = TextEditingController(text: e?.contactPerson ?? '');
    phoneController = TextEditingController(text: e?.phone ?? '');
    emailController = TextEditingController(text: e?.email ?? '');
    addressController = TextEditingController(text: e?.address ?? '');
    taxIdController = TextEditingController(text: e?.taxId ?? '');
    bankController = TextEditingController(text: e?.bankAccount ?? '');
    notesController = TextEditingController(text: e?.notes ?? '');
    leadTimeController = TextEditingController(
      text: (e?.leadTimeDays ?? 0).toString(),
    );
    paymentTermsController = TextEditingController(
      text: (e?.paymentTermsDays ?? 0).toString(),
    );
    nameController.addListener(() => setState(() {}));
    markClean();
  }

  @override
  void dispose() {
    for (final c in [
      nameController,
      contactController,
      phoneController,
      emailController,
      addressController,
      taxIdController,
      bankController,
      notesController,
      leadTimeController,
      paymentTermsController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get canSave => nameController.text.trim().isNotEmpty;

  void _save() {
    if (!canSave) return;
    String? orNull(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    Navigator.of(context).pop(
      SupplierInput(
        name: nameController.text.trim(),
        phone: orNull(phoneController),
        email: orNull(emailController),
        address: orNull(addressController),
        taxId: orNull(taxIdController),
        contactPerson: orNull(contactController),
        paymentTermsDays: int.tryParse(paymentTermsController.text) ?? 0,
        bankAccount: orNull(bankController),
        notes: orNull(notesController),
        leadTimeDays: int.tryParse(leadTimeController.text) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      guardLeave(context, _buildForm(context));

  Widget _buildForm(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(
        title: isEdit ? l10n.editSupplier : l10n.newSupplier,
        subtitle: isEdit ? widget.existing!.name : null,
        close: true,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktopLayout(context) ? 800 : 720,
          ),
          child: ListView(
            padding: EdgeInsets.all(
              isDesktopLayout(context) ? 24 : AppSpacing.page,
            ),
            children: [
              // Same layout as New customer: every contact field in
              // General info.
              AppFormSection(
                title: l10n.generalInfo,
                children: [
                  AppTextField(
                    controller: nameController,
                    label: l10n.name,
                    required: true,
                    hint: l10n.hintSupplierName,
                    autofocus: !isEdit,
                  ),
                  ...webFieldRow(context, [
                    AppTextField(
                      controller: contactController,
                      label: l10n.contactPerson,
                      hint: l10n.hintContactPerson,
                    ),
                    AppTextField(
                      controller: phoneController,
                      label: l10n.phone,
                      hint: l10n.hintPhone,
                      keyboardType: TextInputType.phone,
                    ),
                  ]),
                  AppTextField(
                    controller: emailController,
                    label: l10n.email,
                    hint: l10n.hintEmail,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  AppTextField(
                    controller: addressController,
                    label: l10n.address,
                    hint: l10n.hintAddress,
                    maxLines: 2,
                  ),
                  AppTextField(
                    controller: taxIdController,
                    label: l10n.taxId,
                    hint: l10n.taxId,
                  ),
                ],
              ),
              AppFormSection(
                title: l10n.commercialInfo,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: leadTimeController,
                          label: l10n.leadTime,
                          hint: '3',
                          keyboardType: TextInputType.number,
                          suffix: l10n.days,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: paymentTermsController,
                          label: l10n.paymentTerms,
                          hint: '30',
                          keyboardType: TextInputType.number,
                          suffix: l10n.days,
                        ),
                      ),
                    ],
                  ),
                  AppTextField(
                    controller: bankController,
                    label: l10n.bankAccount,
                    hint: 'TN59 …',
                  ),
                ],
              ),
              AppFormSection(
                title: l10n.notes,
                children: [
                  AppTextField(
                    controller: notesController,
                    label: l10n.notes,
                    hint: l10n.hintNotes,
                    maxLines: 3,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppFixedActionButton(
        label: l10n.save,
        onPressed: canSave ? _save : null,
      ),
    );
  }
}
