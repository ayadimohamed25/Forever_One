import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_widgets.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_snack.dart';
import '../../../../core/errors/error_text.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    ref.read(authNotifierProvider.notifier).login(
      emailController.text.trim(),
      passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(authNotifierProvider, (previous, next) {
      // After a successful sign-in the router guard redirects (to where the
      // user was headed, or their home screen).
      if (next.error != null) {
        AppSnack.error(context, errorText(next.error, l10n));
      }
    });

    // The web design has plain outlined fields; phones keep the tinted ones
    // with a leading icon.
    final web = AppBreakpoints.isDesktopWindow(context);
    final label = AppTheme.titleSm.copyWith(fontSize: web ? 14 : 15);

    final eye = IconButton(
      tooltip: obscurePassword ? l10n.showPassword : l10n.hidePassword,
      icon: Icon(obscurePassword
          ? Icons.visibility_outlined
          : Icons.visibility_off_outlined),
      onPressed: () => setState(() => obscurePassword = !obscurePassword),
    );

    // Stitch "Login": centred on the canvas, the brand and tagline, the form
    // in a white card, then EN / FR and the copyright. The fields start
    // EMPTY (placeholders only).
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity)),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: web ? 400 : 440),
                  child: AutofillGroup(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthBrand(tagline: l10n.appTagline),
                        const SizedBox(height: 24),
                        AuthCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AuthHeading(
                                  title: l10n.login,
                                  subtitle: l10n.loginSubtitle),
                              if (authState.restoreFailedOffline) ...[
                                const SizedBox(height: 20),
                                _OfflineBanner(
                                  message: l10n.serverUnreachable,
                                  retryLabel: l10n.retry,
                                  onRetry: () => ref
                                      .read(authNotifierProvider.notifier)
                                      .restore(),
                                ),
                              ],
                              const SizedBox(height: 24),
                              Text(l10n.emailAddress, style: label),
                              const SizedBox(height: 8),
                              TextField(
                                controller: emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                style: AppTheme.bodyLg,
                                // Example placeholder: shown while empty,
                                // gone as soon as you type.
                                decoration: web
                                    ? const InputDecoration(
                                        hintText: 'name@company.tn')
                                    : authFilledDecoration(
                                        icon: Icons.mail_outline,
                                        hint: 'name@company.tn',
                                      ),
                              ),
                              const SizedBox(height: 18),
                              Text(l10n.password, style: label),
                              const SizedBox(height: 8),
                              TextField(
                                controller: passwordController,
                                obscureText: obscurePassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                onSubmitted: (_) => _submit(),
                                style: AppTheme.bodyLg,
                                decoration: web
                                    ? InputDecoration(suffixIcon: eye)
                                    : authFilledDecoration(
                                        icon: Icons.lock_outline,
                                        hint: l10n.password,
                                        suffix: eye,
                                      ),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                height: web ? 44 : 56,
                                child: FilledButton(
                                  onPressed:
                                      authState.isLoading ? null : _submit,
                                  style: FilledButton.styleFrom(
                                    disabledBackgroundColor: AppColors.primary,
                                    textStyle: AppTheme.font(
                                        size: web ? 15 : 17,
                                        weight: FontWeight.w600),
                                  ),
                                  child: authState.isLoading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: Colors.white),
                                        )
                                      : web
                                          ? Text(l10n.signIn)
                                          : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(l10n.signIn),
                                            const SizedBox(width: 10),
                                            const Icon(Icons.arrow_forward,
                                                size: 22),
                                          ],
                                        ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(l10n.noAccountYet,
                                      style: AppTheme.bodyLg.copyWith(
                                          color: AppColors.textSecondary)),
                                  TextButton(
                                    onPressed: () => context.push('/signup'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.textPrimary,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      textStyle: AppTheme.font(
                                          size: 16, weight: FontWeight.w700),
                                    ),
                                    child: Text(l10n.signUp),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Center(child: AuthLanguageSwitch()),
                        const SizedBox(height: 20),
                        const AuthFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown when the saved session couldn't be checked because the server was
/// unreachable. The session is kept; Retry checks again.
class _OfflineBanner extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _OfflineBanner({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 20, color: AppColors.warningText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: AppTheme.font(size: 13, color: AppColors.textPrimary)),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: AppColors.accentText),
            child: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}
