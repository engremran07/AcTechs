import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/auth/presentation/widgets/auth_form_widgets.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Sends a Firebase password-reset link to the owner's email.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _sending = false;
  String _sentTo = '';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim();
    setState(() => _sending = true);
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (!mounted) return;
      setState(() => _sentTo = email);
      AppFeedback.success(
        context,
        message: context.l10n.passwordResetSent(email),
      );
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(
        context,
        message: e.message(Localizations.localeOf(context).languageCode),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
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
    final sent = _sentTo.isNotEmpty;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthEntrance(
                      child: AuthHeader(
                        title: l10n.authForgotTitle,
                        subtitle: l10n.authForgotBody,
                        icon: Icons.lock_reset_rounded,
                      ),
                    ),
                    const SizedBox(height: ArcticSpacing.xxl),
                    AuthEntrance(
                      delayMs: 40,
                      child: AuthEmailField(
                        controller: _emailController,
                        textInputAction: TextInputAction.done,
                        enabled: !_sending,
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                    const SizedBox(height: ArcticSpacing.xl),
                    AuthEntrance(
                      delayMs: 80,
                      child: AuthSubmitButton(
                        label: sent
                            ? l10n.authResetSendAgain
                            : l10n.authSendResetLink,
                        loading: _sending,
                        onPressed: _submit,
                      ),
                    ),
                    if (sent) ...[
                      const SizedBox(height: ArcticSpacing.xl),
                      AuthEntrance(
                        child: ArcticCard(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.mark_email_read_outlined,
                                color: ArcticTheme.arcticSuccess,
                              ),
                              const SizedBox(width: ArcticSpacing.md),
                              Expanded(
                                child: Text(
                                  l10n.passwordResetSent(_sentTo),
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: ArcticSpacing.md),
                    AuthEntrance(
                      delayMs: 120,
                      child: TextButton(
                        onPressed: _sending ? null : _backToSignIn,
                        child: Text(l10n.authBackToSignIn),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
