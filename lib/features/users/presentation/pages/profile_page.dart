import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_data_table.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../providers/user_provider.dart';
import '../widgets/user_roles.dart';
import 'profile_edit_page.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../shared/widgets/web/web_layout.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(profileProvider.notifier).load());
  }

  void _showSnack(String message, {bool isError = false}) {
    AppSnack.show(context, message, error: isError);
  }

  Future<void> _edit(UserEntity user, AppLocalizations l10n) async {
    final changed = await screenNavigator(context).push<bool>(
      MaterialPageRoute(builder: (_) => ProfileEditPage(user: user)),
    );
    if (changed == true && mounted) _showSnack(l10n.userUpdated);
  }

  Future<void> _changePassword(AppLocalizations l10n) async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    String? localError;
    final desktop = isDesktopLayout(context);

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.changePassword),
          content: SizedBox(
            width: desktop ? 420 : double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppLabeledField(
                  label: l10n.currentPassword,
                  child: TextField(
                    controller: currentController,
                    obscureText: true,
                    autofocus: true,
                    style: AppTheme.font(size: 15),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AppLabeledField(
                  label: l10n.newPassword,
                  child: TextField(
                    controller: newController,
                    obscureText: true,
                    style: AppTheme.font(size: 15),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_reset),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AppLabeledField(
                  label: l10n.confirmPassword,
                  child: TextField(
                    controller: confirmController,
                    obscureText: true,
                    style: AppTheme.font(size: 15),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.check),
                      errorText: localError,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                if (newController.text.length < 8) {
                  setState(() => localError = l10n.passwordTooShort);
                  return;
                }
                if (newController.text != confirmController.text) {
                  setState(() => localError = l10n.passwordsDoNotMatch);
                  return;
                }
                Navigator.of(context).pop(true);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;

    final error = await ref
        .read(profileProvider.notifier)
        .changePassword(currentController.text, newController.text);
    if (!mounted) return;

    if (error == null) {
      _showSnack(l10n.passwordChanged);
    } else {
      _showSnack(errorText(error, l10n), isError: true);
    }
  }

  Widget _web(UserEntity user, AppLocalizations l10n) => WebPage(
    maxWidth: 780,
    center: true,
    main: [
      Row(
        children: [
          AppAvatar(user.displayName, size: 72, square: true, filled: true),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.heading(size: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppPillBox(
                      label: roleLabel(user.role, l10n),
                      tone: user.role == 'admin'
                          ? AppStatusTone.info
                          : AppStatusTone.neutral,
                    ),
                  ],
                ),
                Text(user.email, style: AppTheme.label),
              ],
            ),
          ),
        ],
      ),
      WebCard(
        title: l10n.generalInfo,
        child: WebInfoRows([
          (l10n.email, user.email),
          if (user.phone != null && user.phone!.trim().isNotEmpty)
            (l10n.phone, formatPhone(user.phone)),
          (l10n.company, user.companyName.isEmpty ? '—' : user.companyName),
          (l10n.accessRights, l10n.permissionsCount(user.permissions.length)),
        ]),
      ),
      WebCard(
        title: l10n.accountSecurity,
        child: InkWell(
          onTap: () => _changePassword(l10n),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.changePassword,
                    style: AppTheme.font(size: 14, weight: FontWeight.w500),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.iconMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);
    final l10n = AppLocalizations.of(context)!;
    final user = state.user;
    final desktop = isDesktopLayout(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      // Web (Stitch): back arrow and pencil, like the phone.
      appBar:
          !desktop && (AppShellScope.maybeOf(context)?.sidebarVisible ?? false)
          ? AppPageHeader(
              title: l10n.myProfile,
              subtitle: user?.email,
              icon: Icons.person_outline,
              color: AppColors.primary,
              actions: [
                if (user != null)
                  AppHeaderAction(
                    icon: Icons.edit_outlined,
                    tooltip: l10n.edit,
                    onTap: () => _edit(user, l10n),
                  ),
              ],
            )
          // Stitch: back arrow, title, pencil; no subtitle or bell.
          : AppDetailTopBar(
                  title: l10n.myProfile,
                  backRoute: '/more',
                  actions: [
                    if (user != null)
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: l10n.edit,
                        onPressed: () => _edit(user, l10n),
                      ),
                  ],
                )
                as PreferredSizeWidget,
      body: state.isLoading || user == null
          ? const Center(child: CircularProgressIndicator())
          : desktop
          ? _web(user, l10n)
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => ref.read(profileProvider.notifier).load(),
              child: AppContentFrame(
                maxWidth: 760,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    // ── Identity: centred, as in Stitch ──
                    const SizedBox(height: 12),
                    Center(
                      child: AppAvatar(
                        user.displayName,
                        size: 104,
                        square: true,
                        filled: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.displayName,
                      textAlign: TextAlign.center,
                      style: AppTheme.font(size: 24, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      textAlign: TextAlign.center,
                      style: AppTheme.font(
                        size: 15,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: AppPillBox(
                        label: roleLabel(user.role, l10n),
                        tone: user.role == 'admin'
                            ? AppStatusTone.info
                            : AppStatusTone.neutral,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Details ──
                    AppFormSection(
                      title: l10n.generalInfo,
                      spacing: 0,
                      // Same inner margin as the other detail cards.
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                      children: [
                        AppInfoRow(
                          icon: Icons.mail_outline,
                          label: l10n.email,
                          value: user.email,
                        ),
                        if (user.phone != null && user.phone!.trim().isNotEmpty)
                          AppInfoRow(
                            icon: Icons.phone_outlined,
                            label: l10n.phone,
                            value: formatPhone(user.phone),
                          ),
                        AppInfoRow(
                          icon: Icons.business_outlined,
                          label: l10n.company,
                          value: user.companyName.isEmpty
                              ? '—'
                              : user.companyName,
                        ),
                        AppInfoRow(
                          icon: Icons.verified_user_outlined,
                          label: l10n.accessRights,
                          value: l10n.permissionsCount(user.permissions.length),
                          last: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // ── Security: one card, like General info ──
                    AppFormSection(
                      title: l10n.accountSecurity,
                      spacing: 0,
                      // Same inner margin as the other detail cards.
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                      children: [
                        InkWell(
                          onTap: () => _changePassword(l10n),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lock_outline,
                                  size: 18,
                                  color: AppColors.iconMuted,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.changePassword,
                                    style: AppTheme.font(size: 15),
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 22,
                                  color: AppColors.textMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
