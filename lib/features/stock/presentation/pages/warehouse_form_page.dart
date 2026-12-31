import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../domain/entities/warehouse_entity.dart';
import '../../domain/repositories/warehouse_repository.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../shared/widgets/unsaved_changes.dart';

/// Full-page warehouse form. Pops with a [WarehouseInput] on save.
class WarehouseFormPage extends StatefulWidget {
  final WarehouseEntity? existing;

  const WarehouseFormPage({super.key, this.existing});

  @override
  State<WarehouseFormPage> createState() => _WarehouseFormPageState();
}

class _WarehouseFormPageState extends State<WarehouseFormPage>
    with UnsavedChanges<WarehouseFormPage> {
  late final TextEditingController nameController;
  late final TextEditingController codeController;
  late final TextEditingController locationController;
  late final TextEditingController addressController;
  late final TextEditingController managerController;
  late final TextEditingController phoneController;
  late final TextEditingController notesController;
  bool isActive = true;

  bool get isEdit => widget.existing != null;
  bool get canSave => nameController.text.trim().isNotEmpty;

  @override
  List<Object?> get formValues => [
    isActive,
    nameController.text,
    codeController.text,
    locationController.text,
    addressController.text,
    managerController.text,
    phoneController.text,
    notesController.text,
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    nameController = TextEditingController(text: e?.name ?? '')
      ..addListener(() => setState(() {}));
    codeController = TextEditingController(text: e?.code ?? '');
    locationController = TextEditingController(text: e?.location ?? '');
    addressController = TextEditingController(text: e?.address ?? '');
    managerController = TextEditingController(text: e?.managerName ?? '');
    phoneController = TextEditingController(text: e?.phone ?? '');
    notesController = TextEditingController(text: e?.notes ?? '');
    isActive = e?.isActive ?? true;
    markClean();
  }

  @override
  void dispose() {
    for (final c in [
      nameController,
      codeController,
      locationController,
      addressController,
      managerController,
      phoneController,
      notesController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _orNull(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  void _save() {
    if (!canSave) return;
    Navigator.of(context).pop(
      WarehouseInput(
        code: _orNull(codeController),
        name: nameController.text.trim(),
        location: _orNull(locationController),
        address: _orNull(addressController),
        managerName: _orNull(managerController),
        phone: _orNull(phoneController),
        isActive: isActive,
        notes: _orNull(notesController),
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
        title: isEdit ? l10n.editWarehouse : l10n.newWarehouse,
        subtitle: isEdit ? widget.existing!.name : null,
        close: true,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              AppFormSection(
                title: l10n.generalInfo,
                children: [
                  AppTextField(
                    controller: nameController,
                    label: l10n.name,
                    required: true,
                    icon: Icons.label_outline,
                    hint: l10n.hintWarehouseName,
                    autofocus: !isEdit,
                  ),
                  ...webFieldRow(context, [
                    AppTextField(
                      controller: codeController,
                      label: l10n.code,
                      icon: Icons.tag,
                      hint: l10n.hintWarehouseCode,
                    ),
                    AppTextField(
                      controller: locationController,
                      label: l10n.location,
                      icon: Icons.place_outlined,
                      hint: l10n.hintLocation,
                    ),
                  ]),
                ],
              ),
              AppFormSection(
                title: l10n.contact,
                children: [
                  AppTextField(
                    controller: addressController,
                    label: l10n.address,
                    icon: Icons.map_outlined,
                    hint: l10n.hintAddress,
                    maxLines: 2,
                  ),
                  ...webFieldRow(context, [
                    AppTextField(
                      controller: managerController,
                      label: l10n.manager,
                      icon: Icons.person_outline,
                      hint: l10n.hintManager,
                    ),
                    AppTextField(
                      controller: phoneController,
                      label: l10n.phone,
                      icon: Icons.phone_outlined,
                      hint: l10n.hintPhone,
                      keyboardType: TextInputType.phone,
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
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isActive,
                    title: Text(
                      l10n.warehouseActive,
                      style: AppTheme.font(size: 16, weight: FontWeight.w500),
                    ),
                    onChanged: (v) => setState(() => isActive = v),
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
