import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/auth/presentation/widgets/auth_form_widgets.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Creates the single private owner account (name, email, password) and
/// hands over to the verify-email step.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  static const _minPasswordLength = 6;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(registerProvider).isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    try {
      await ref
          .read(registerProvider.notifier)
          .register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      if (!mounted) return;
      context.go('/verify-email');
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(
        context,
        message: e.message(Localizations.localeOf(context).languageCode),
      );
    }
  }

  void _backToSignIn() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final loading = ref.watch(registerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAuthFormMaxWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: ArcticSpacing.xl,
                vertical: ArcticSpacing.xl,
              ),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthEntrance(
                        child: AuthHeader(
                          title: l10n.authRegisterTitle,
                          subtitle: l10n.authRegisterSubtitle,
                          icon: Icons.person_add_alt_1_rounded,
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.xxl),
                      AuthEntrance(
                        delayMs: 40,
                        child: TextFormField(
                          controller: _nameController,
                          enabled: !loading,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          decoration: InputDecoration(
                            labelText: l10n.name,
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? l10n.nameRequired
                              : null,
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.lg),
                      AuthEntrance(
                        delayMs: 80,
                        child: AuthEmailField(
                          controller: _emailController,
                          enabled: !loading,
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.lg),
                      AuthEntrance(
                        delayMs: 120,
                        child: AuthPasswordField(
                          controller: _passwordController,
                          label: l10n.password,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                          enabled: !loading,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.enterPassword;
                            }
                            if (value.length < _minPasswordLength) {
                              return l10n.minChars(_minPasswordLength);
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.lg),
                      AuthEntrance(
                        delayMs: 160,
                        child: AuthPasswordField(
                          controller: _confirmController,
                          label: l10n.confirmPassword,
                          autofillHints: const [AutofillHints.newPassword],
                          enabled: !loading,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.authConfirmPasswordRequired;
                            }
                            if (value != _passwordController.text) {
                              return l10n.passwordsDoNotMatch;
                            }
                            return null;
                          },
                          onSubmitted: (_) => _submit(),
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.xl),
                      AuthEntrance(
                        delayMs: 200,
                        child: AuthSubmitButton(
                          label: l10n.authCreateAccount,
                          loading: loading,
                          onPressed: _submit,
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.md),
                      AuthEntrance(
                        delayMs: 240,
                        child: Text(
                          l10n.authTermsNote,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.sm),
                      AuthEntrance(
                        delayMs: 280,
                        child: AuthSwitchLink(
                          prompt: l10n.authHaveAccountPrompt,
                          actionLabel: l10n.signIn,
                          onPressed: loading ? null : _backToSignIn,
                        ),
                      ),
                    ],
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
