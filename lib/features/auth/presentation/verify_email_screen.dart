import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/auth/presentation/widgets/auth_form_widgets.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Post-registration gate: the owner must open the emailed verification link
/// before the profile is created and the shell becomes reachable.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  static const _autoCheckInterval = Duration(seconds: 10);
  static const _resendCooldownSeconds = 60;

  Timer? _autoCheckTimer;
  Timer? _cooldownTimer;
  int _cooldown = 0;
  bool _checking = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _autoCheckTimer = Timer.periodic(
      _autoCheckInterval,
      (_) => _check(manual: false),
    );
  }

  @override
  void dispose() {
    _autoCheckTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  String get _email =>
      ref.read(authRepositoryProvider).currentUser?.email ?? '';

  Future<void> _check({bool manual = true}) async {
    if (_checking || _resending) return;
    setState(() => _checking = true);
    try {
      final verified = await ref
          .read(authRepositoryProvider)
          .refreshEmailVerified();
      if (verified) {
        await ref.read(authRepositoryProvider).ensureProfile();
        if (!mounted) return;
        context.go('/today');
        return;
      }
      if (manual && mounted) {
        AppFeedback.warning(context, message: context.l10n.authNotVerifiedYet);
      }
    } on AppException catch (e) {
      if (manual && mounted) {
        AppFeedback.error(
          context,
          message: e.message(Localizations.localeOf(context).languageCode),
        );
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    if (_checking || _resending || _cooldown > 0) return;
    setState(() => _resending = true);
    try {
      await ref.read(authRepositoryProvider).sendVerificationEmail();
      if (!mounted) return;
      AppFeedback.success(
        context,
        message: context.l10n.authVerificationSent(_email),
      );
      _startCooldown();
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(
        context,
        message: e.message(Localizations.localeOf(context).languageCode),
      );
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldown = _resendCooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _cooldown = _cooldown - 1);
      if (_cooldown <= 0) timer.cancel();
    });
  }

  Future<void> _useDifferentAccount() async {
    try {
      await ref.read(signInProvider.notifier).signOut();
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(
        context,
        message: e.message(Localizations.localeOf(context).languageCode),
      );
      return;
    }
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final email = ref.watch(authStateProvider).value?.email ?? _email;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAuthFormMaxWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: ArcticSpacing.xl,
                vertical: ArcticSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthEntrance(
                    child: AuthHeader(
                      title: l10n.authVerifyTitle,
                      icon: Icons.mark_email_unread_outlined,
                    ),
                  ),
                  const SizedBox(height: ArcticSpacing.lg),
                  AuthEntrance(
                    delayMs: 40,
                    child: Text(
                      l10n.authVerifyBody(email),
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: ArcticSpacing.md),
                  AuthEntrance(
                    delayMs: 80,
                    child: Text(
                      l10n.authVerifySpamHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: ArcticSpacing.xxl),
                  AuthEntrance(
                    delayMs: 120,
                    child: AuthSubmitButton(
                      label: l10n.authVerifiedButton,
                      loading: _checking,
                      onPressed: _check,
                    ),
                  ),
                  const SizedBox(height: ArcticSpacing.md),
                  AuthEntrance(
                    delayMs: 160,
                    child: OutlinedButton(
                      onPressed: (_resending || _cooldown > 0) ? null : _resend,
                      child: _resending
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _cooldown > 0
                                  ? l10n.authResendIn(_cooldown)
                                  : l10n.authResendVerification,
                            ),
                    ),
                  ),
                  const SizedBox(height: ArcticSpacing.sm),
                  AuthEntrance(
                    delayMs: 200,
                    child: Text(
                      l10n.authVerifyAutoCheck,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: ArcticSpacing.xl),
                  AuthEntrance(
                    delayMs: 240,
                    child: TextButton(
                      onPressed: _useDifferentAccount,
                      child: Text(l10n.authUseDifferentAccount),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
