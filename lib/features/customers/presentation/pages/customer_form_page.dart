import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../domain/entities/customer_entity.dart';
import '../../domain/repositories/customer_repository.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../shared/widgets/unsaved_changes.dart';

/// Full-page customer form. Pops with a [CustomerInput] on save, or null
/// when the user backs out.
class CustomerFormPage extends StatefulWidget {
  final CustomerEntity? existing;

  const CustomerFormPage({super.key, this.existing});

  @override
  State<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends State<CustomerFormPage> with UnsavedChanges<CustomerFormPage> {
  late final TextEditingController nameController;
  late final TextEditingController taxIdController;
  late final TextEditingController phoneController;
  late final TextEditingController emailController;
  late final TextEditingController addressController;
  late final TextEditingController creditLimitController;
  late final TextEditingController termsController;
  late final TextEditingController notesController;
  late CustomerType type;

  bool get isEdit => widget.existing != null;
  bool get canSave => nameController.text.trim().isNotEmpty;

  @override
  List<Object?> get formValues => [
    type,
    nameController.text,
    taxIdController.text,
    phoneController.text,
    emailController.text,
    addressController.text,
    creditLimitController.text,
    termsController.text,
    notesController.text,
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    nameController = TextEditingController(text: e?.name ?? '')
      ..addListener(() => setState(() {}));
    taxIdController = TextEditingController(text: e?.taxId ?? '');
    phoneController = TextEditingController(text: e?.phone ?? '');
    emailController = TextEditingController(text: e?.email ?? '');
    addressController = TextEditingController(text: e?.address ?? '');
    creditLimitController = TextEditingController(
      text: e != null ? e.creditLimit.toStringAsFixed(2) : '',
    );
    termsController = TextEditingController(
      text: '${e?.paymentTermsDays ?? 0}',
    );
    notesController = TextEditingController(text: e?.notes ?? '');
    type = e?.customerType ?? CustomerType.company;
    markClean();
  }

  @override
  void dispose() {
    for (final c in [
      nameController,
      taxIdController,
      phoneController,
      emailController,
      addressController,
      creditLimitController,
      termsController,
      notesController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _orNull(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  /// Accepts "5000.5" and "5000,5" — French keyboards use a comma.
  double _decimal(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.')) ?? 0;

  void _save() {
    if (!canSave) return;
    Navigator.of(context).pop(
      CustomerInput(
        name: nameController.text.trim(),
        phone: _orNull(phoneController),
        email: _orNull(emailController),
        address: _orNull(addressController),
        taxId: _orNull(taxIdController),
        customerType: type,
        paymentTermsDays: int.tryParse(termsController.text.trim()) ?? 0,
        notes: _orNull(notesController),
        creditLimit: _decimal(creditLimitController),
      ),
    );
  }

  /// Web: a short switch at the left, not the width of the card.
  Widget _compact(BuildContext context, Widget child) =>
      !isDesktopLayout(context)
      ? child
      : Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(width: 340, child: child),
        );

  @override
  Widget build(BuildContext context) =>
      guardLeave(context, _buildForm(context));

  Widget _buildForm(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(
        title: isEdit ? l10n.editCustomer : l10n.newCustomer,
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
              // Stitch: the type toggle opens General info, then every
              // contact field in the same card.
              AppFormSection(
                title: l10n.generalInfo,
                children: [
                  _compact(
                    context,
                    AppSegmentedControl<CustomerType>(
                      options: [
                        (
                          value: CustomerType.company,
                          label: l10n.company,
                          icon: Icons.apartment_outlined,
                        ),
                        (
                          value: CustomerType.individual,
                          label: l10n.individual,
                          icon: Icons.person_outline,
                        ),
                      ],
                      selected: type,
                      onChanged: (t) => setState(() => type = t),
                    ),
                  ),
                  AppTextField(
                    controller: nameController,
                    label: l10n.name,
                    required: true,
                    hint: l10n.hintBusinessName,
                    autofocus: !isEdit,
                  ),
                  ...webFieldRow(context, [
                    AppTextField(
                      controller: phoneController,
                      label: l10n.phone,
                      hint: l10n.hintPhone,
                      keyboardType: TextInputType.phone,
                    ),
                    AppTextField(
                      controller: emailController,
                      label: l10n.email,
                      hint: l10n.hintEmail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ]),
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
                  ...webFieldRow(context, [
                    AppTextField(
                      controller: creditLimitController,
                      label: l10n.creditLimit,
                      hint: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      suffix: 'DT',
                    ),
                    AppTextField(
                      controller: termsController,
                      label: l10n.paymentTerms,
                      hint: '30',
                      keyboardType: TextInputType.number,
                      suffix: l10n.days,
                    ),
                  ]),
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
