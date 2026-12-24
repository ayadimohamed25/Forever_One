import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../widgets/user_roles.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../../shared/widgets/unsaved_changes.dart';

/// Full-page user form. Pops with a [UserInput] on save, or null when the
/// user backs out. The password field only appears when creating a user —
/// existing users get a password reset from the Users list instead.
class UserFormPage extends StatefulWidget {
  final UserEntity? existing;

  const UserFormPage({super.key, this.existing});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> with UnsavedChanges<UserFormPage> {
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;
  late final TextEditingController passwordController;
  late String role;
  late bool isActive;
  bool obscurePassword = true;

  bool get isEdit => widget.existing != null;

  bool get canSave =>
      emailController.text.trim().isNotEmpty &&
      (isEdit || passwordController.text.length >= 8);

  @override
  List<Object?> get formValues => [
    role,
    isActive,
    nameController.text,
    emailController.text,
    phoneController.text,
    passwordController.text,
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    nameController = TextEditingController(text: e?.fullName ?? '');
    emailController = TextEditingController(text: e?.email ?? '')
      ..addListener(() => setState(() {}));
    phoneController = TextEditingController(text: e?.phone ?? '');
    passwordController = TextEditingController()
      ..addListener(() => setState(() {}));
    role = e?.role ?? 'employee';
    isActive = e?.isActive ?? true;
    markClean();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String? _orNull(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  void _save() {
    if (!canSave) return;
    Navigator.of(context).pop(
      UserInput(
        email: emailController.text.trim(),
        fullName: _orNull(nameController),
        phone: _orNull(phoneController),
        role: role,
        isActive: isActive,
        password: isEdit ? null : passwordController.text,
      ),
    );
  }

  /// Selected role: soft navy fill, navy border, icon and text.
  Widget _roleOption(String r, AppLocalizations l10n) {
    final selected = role == r;

    return Material(
      color: selected ? AppColors.primarySoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => role = r),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(
                roleIcon(r),
                size: 20,
                color: selected ? AppColors.primary : AppColors.iconMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  roleLabel(r, l10n),
                  style: AppTheme.font(
                    size: 16,
                    weight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle,
                  size: 20,
                  color: AppColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      guardLeave(context, _buildForm(context));

  Widget _buildForm(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final password = passwordController.text;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppDetailTopBar(
        title: isEdit ? l10n.editUser : l10n.newUser,
        subtitle: isEdit ? widget.existing!.email : null,
        close: true,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktopLayout(context) ? 800 : 720,
          ),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              AppFormSection(
                title: l10n.generalInfo,
                children: [
                  AppTextField(
                    controller: nameController,
                    label: l10n.fullName,
                    hint: l10n.hintFullName,
                    autofocus: !isEdit,
                  ),
                  ...webFieldRow(context, [
AppTextField(
                    controller: emailController,
                    label: l10n.email,
                    required: true,
                    hint: l10n.hintEmail,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  AppTextField(
                    controller: phoneController,
                    label: l10n.phone,
                    hint: l10n.hintPhone,
                    keyboardType: TextInputType.phone,
                  ),
]),
                ],
              ),

              if (!isEdit) ...[
                AppFormSection(
                  title: l10n.password,
                  children: [
                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      style: AppTheme.font(size: 15),
                      // Same filled field as the rest of the form.
                      decoration:
                          appFieldDecoration(
                            hint: l10n.hintPasswordMin,
                          ).copyWith(
                            // Explains the rule as soon as it's broken, not on save.
                            errorText:
                                password.isNotEmpty && password.length < 8
                                ? l10n.passwordTooShort
                                : null,
                            suffixIcon: IconButton(
                              tooltip: obscurePassword
                                  ? l10n.showPassword
                                  : l10n.hidePassword,
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => obscurePassword = !obscurePassword,
                              ),
                            ),
                          ),
                    ),
                  ],
                ),
              ],
              AppFormSection(
                title: l10n.role,
                spacing: 8,
                children: [
                  for (final r in roleKeys) _roleOption(r, l10n),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isActive,
                    title: Text(
                      l10n.userActive,
                      style: AppTheme.font(size: 16),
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
