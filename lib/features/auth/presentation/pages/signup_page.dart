import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_widgets.dart';

/// Stitch "Sign up": the same plain canvas as Login (no band behind the back
/// arrow), the stacked brand, then the form in a white card in two parts,
/// your company and your account. Placeholders are neutral examples, never
/// the demo shop's names.
class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final companyController = TextEditingController();
  final cityController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool obscurePassword = true;
  String? validationError;

  @override
  void dispose() {
    companyController.dispose();
    cityController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    FocusScope.of(context).unfocus();

    if (companyController.text.trim().isEmpty ||
        nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      return;
    }

    if (passwordController.text.length < 8) {
      setState(() => validationError = l10n.passwordTooShort);
      return;
    }

    if (passwordController.text != confirmController.text) {
      setState(() => validationError = l10n.passwordsDoNotMatch);
      return;
    }

    setState(() => validationError = null);

    ref
        .read(authNotifierProvider.notifier)
        .register(
          companyName: companyController.text.trim(),
          fullName: nameController.text.trim(),
          email: emailController.text.trim(),
          password: passwordController.text,
          phone: phoneController.text.trim().isEmpty
              ? null
              : phoneController.text.trim(),
          city: cityController.text.trim().isEmpty
              ? null
              : cityController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(authNotifierProvider, (previous, next) {
      if (next.user != null) {
        AppSnack.success(context, l10n.accountCreated);
        // The router guard redirects to the new user's home screen.
      }
      if (next.error != null) {
        AppSnack.error(context, errorText(next.error!, l10n));
      }
    });

    final web = AppBreakpoints.isDesktopWindow(context);

    // Two fields side by side on the web, one under the other on phones.
    Widget pair(Widget first, Widget second) => web
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              const SizedBox(width: 24),
              Expanded(child: second),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, second],
          );

    // The web design's fields have no leading icon.
    Widget? leading(IconData icon) => web ? null : Icon(icon);

    Widget section(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 4),
      child: Semantics(
        header: true,
        child: Text(text.toUpperCase(), style: AppTheme.labelSm),
      ),
    );

    Widget field(String label, Widget input) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: AppTheme.labelLg.copyWith(fontSize: 15)),
          const SizedBox(height: 8),
          input,
        ],
      ),
    );

    final eye = IconButton(
      tooltip: obscurePassword ? l10n.showPassword : l10n.hidePassword,
      icon: Icon(
        obscurePassword
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined,
      ),
      onPressed: () => setState(() => obscurePassword = !obscurePassword),
    );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                child: AppIconButton(
                  icon: Icons.arrow_back,
                  tooltip: l10n.back,
                  color: AppColors.textPrimary,
                  onTap: () => context.go('/login'),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: web ? 592 : 480),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      AuthBrand(stacked: !web),
                      const SizedBox(height: 24),
                      AuthCard(
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AuthHeading(
                                title: l10n.signUp,
                                subtitle: l10n.signUpSubtitle,
                              ),
                              section(l10n.companyInfo),
                              pair(
                                field(
                                  l10n.companyName,
                                  TextField(
                                    controller: companyController,
                                    style: AppTheme.fieldText,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.organizationName,
                                    ],
                                  ),
                                ),
                                field(
                                  '${l10n.city} (${l10n.optional})',
                                  TextField(
                                    controller: cityController,
                                    style: AppTheme.fieldText,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    textInputAction: TextInputAction.next,
                                    decoration: InputDecoration(
                                      hintText: l10n.cityHint,
                                    ),
                                  ),
                                ),
                              ),
                              section(l10n.yourAccount),
                              field(
                                l10n.yourName,
                                TextField(
                                  controller: nameController,
                                  style: AppTheme.fieldText,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.name],
                                ),
                              ),
                              pair(
                                field(
                                  l10n.email,
                                  TextField(
                                    controller: emailController,
                                    style: AppTheme.fieldText,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    decoration: InputDecoration(
                                      hintText: l10n.emailHint,
                                      prefixIcon: leading(Icons.mail_outline),
                                    ),
                                  ),
                                ),
                                field(
                                  '${l10n.phone} (${l10n.optional})',
                                  TextField(
                                    controller: phoneController,
                                    style: AppTheme.fieldText,
                                    keyboardType: TextInputType.phone,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.telephoneNumber,
                                    ],
                                    decoration: InputDecoration(
                                      hintText: l10n.phoneHint,
                                    ),
                                  ),
                                ),
                              ),
                              pair(
                                field(
                                  l10n.password,
                                  TextField(
                                    controller: passwordController,
                                    style: AppTheme.fieldText,
                                    obscureText: obscurePassword,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    decoration: InputDecoration(
                                      hintText: web ? null : l10n.password,
                                      prefixIcon: leading(Icons.lock_outline),
                                      suffixIcon: eye,
                                    ),
                                  ),
                                ),
                                field(
                                  l10n.confirmPassword,
                                  TextField(
                                    controller: confirmController,
                                    style: AppTheme.fieldText,
                                    obscureText: obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => _submit(l10n),
                                    decoration: InputDecoration(
                                      hintText: web
                                          ? null
                                          : l10n.confirmPassword,
                                      prefixIcon: leading(Icons.lock_outline),
                                      suffixIcon: eye,
                                      errorText: validationError,
                                      errorMaxLines: 2,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                l10n.signUpDisclaimer,
                                style: AppTheme.bodyMd.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                height: web ? 44 : 56,
                                child: FilledButton(
                                  onPressed: authState.isLoading
                                      ? null
                                      : () => _submit(l10n),
                                  style: FilledButton.styleFrom(
                                    disabledBackgroundColor: AppColors.primary,
                                    textStyle: AppTheme.font(
                                      size: web ? 15 : 17,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  child: authState.isLoading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(l10n.createMyAccount),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    l10n.alreadyHaveAccount,
                                    style: AppTheme.bodyLg.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => context.go('/login'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.textPrimary,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      textStyle: AppTheme.font(
                                        size: 16,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    child: Text(l10n.backToLogin),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
