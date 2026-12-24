import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../../shared/widgets/unsaved_changes.dart';
import '../../../../shared/widgets/web/web_layout.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/company_remote_datasource.dart';

/// Settings > Company (admin only): the seller's name, address, phone,
/// matricule fiscal and registre de commerce, printed at the top of every
/// invoice and credit note.
class CompanyPage extends ConsumerStatefulWidget {
  const CompanyPage({super.key});

  @override
  ConsumerState<CompanyPage> createState() => _CompanyPageState();
}

class _CompanyPageState extends ConsumerState<CompanyPage>
    with UnsavedChanges<CompanyPage> {
  final name = TextEditingController();
  final address = TextEditingController();
  final phone = TextEditingController();
  final taxId = TextEditingController();
  final tradeRegister = TextEditingController();
  bool loading = true;
  bool saving = false;
  String? loadError;

  @override
  List<Object?> get formValues =>
      [name.text, address.text, phone.text, taxId.text, tradeRegister.text];

  bool get canSave => name.text.trim().isNotEmpty && !saving && !loading;

  @override
  void initState() {
    super.initState();
    name.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    for (final c in [name, address, phone, taxId, tradeRegister]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(CompanyDetails c) {
    name.text = c.name;
    address.text = c.address;
    phone.text = c.phone;
    taxId.text = c.taxId;
    tradeRegister.text = c.tradeRegister;
    markClean();
  }

  static String _code(Object e) => e is DioException
      ? (e.response?.data is Map
            ? '${e.response?.data['error'] ?? 'SAVE_FAILED'}'
            : 'NETWORK_ERROR')
      : 'SAVE_FAILED';

  Future<void> _load() async {
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      _fill(await ref.read(companyDatasourceProvider).fetch());
    } catch (e) {
      loadError = _code(e);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save(AppLocalizations l10n) async {
    if (!canSave) return;
    setState(() => saving = true);
    try {
      final saved = await ref.read(companyDatasourceProvider).save(
        CompanyDetails(
          name: name.text.trim(),
          address: address.text.trim(),
          phone: phone.text.trim(),
          taxId: taxId.text.trim(),
          tradeRegister: tradeRegister.text.trim(),
        ),
      );
      _fill(saved);
      ref.read(authNotifierProvider.notifier).companyRenamed(saved.name);
      if (mounted) AppSnack.success(context, l10n.companySaved);
    } catch (e) {
      if (mounted) AppSnack.error(context, errorText(_code(e), l10n));
    }
    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) =>
      guardLeave(context, _buildForm(context));

  Widget _buildForm(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wide = isDesktopLayout(context);

    final Widget body;
    if (loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (loadError != null) {
      body = AppErrorState(
        title: l10n.loadFailedTitle,
        message: errorText(loadError, l10n),
        retryLabel: l10n.retry,
        onRetry: _load,
      );
    } else {
      body = Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? 800 : 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.page),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gap),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.companyHelp,
                        style: AppTheme.font(
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppFormSection(
                title: l10n.companyIdentity,
                children: [
                  AppTextField(
                    controller: name,
                    label: l10n.companyName,
                    required: true,
                    icon: Icons.storefront_outlined,
                    errorText: name.text.trim().isEmpty
                        ? l10n.companyNameRequired
                        : null,
                  ),
                  AppTextField(
                    controller: address,
                    label: l10n.address,
                    icon: Icons.place_outlined,
                    maxLines: 2,
                  ),
                  AppTextField(
                    controller: phone,
                    label: l10n.phone,
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap),
              AppFormSection(
                title: l10n.companyLegal,
                children: [
                  ...webFieldRow(context, [
                    AppTextField(
                      controller: taxId,
                      label: l10n.taxIdMf,
                      icon: Icons.badge_outlined,
                      hint: '1234567/A/M/000',
                    ),
                    AppTextField(
                      controller: tradeRegister,
                      label: l10n.tradeRegister,
                      icon: Icons.account_balance_outlined,
                    ),
                  ]),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: wide
          ? AppPageHeader(
              title: l10n.companySettings,
              subtitle: l10n.companySubtitle,
              icon: Icons.storefront_outlined,
              color: AppColors.primary,
            )
          : AppDetailTopBar(
                  title: l10n.companySettings,
                  subtitle: l10n.companySubtitle,
                )
                as PreferredSizeWidget,
      body: body,
      bottomNavigationBar: loading || loadError != null
          ? null
          : AppBottomActionBar(
              child: saving
                  ? const SizedBox(
                      height: 56,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : FilledButton(
                      onPressed: canSave ? () => _save(l10n) : null,
                      child: Text(l10n.save),
                    ),
            ),
    );
  }
}
