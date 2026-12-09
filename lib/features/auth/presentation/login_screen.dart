import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/providers/locale_provider.dart';
import 'package:ac_techs/core/providers/theme_provider.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/auth/presentation/widgets/auth_form_widgets.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();
  bool _rememberMe = false;
  bool _capsLockOn = false;

  @override
  void initState() {
    super.initState();
    _passwordFocusNode.addListener(_refreshCapsLockState);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _loadSavedCredentials(),
    );
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool(AppConstants.rememberMeKey) ?? false;
    if (saved) {
      final email = prefs.getString(AppConstants.rememberEmailKey) ?? '';
      if (mounted) {
        setState(() {
          _rememberMe = true;
          _emailController.text = email;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode
      ..removeListener(_refreshCapsLockState)
      ..dispose();
    super.dispose();
  }

  void _refreshCapsLockState() {
    final shouldShow =
        _passwordFocusNode.hasFocus &&
        HardwareKeyboard.instance.lockModesEnabled.contains(
          KeyboardLockMode.capsLock,
        );

    if (!mounted || _capsLockOn == shouldShow) {
      return;
    }

    setState(() => _capsLockOn = shouldShow);
  }

  KeyEventResult _handlePasswordKeyEvent(FocusNode _, KeyEvent event) {
    _refreshCapsLockState();
    return KeyEventResult.ignored;
  }

  Future<void> _submit() async {
    if (ref.read(signInProvider).isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim();
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setBool(AppConstants.rememberMeKey, true);
      await prefs.setString(AppConstants.rememberEmailKey, email);
    } else {
      await prefs.remove(AppConstants.rememberMeKey);
      await prefs.remove(AppConstants.rememberEmailKey);
    }

    try {
      await ref
          .read(signInProvider.notifier)
          .signIn(email, _passwordController.text);
      TextInput.finishAutofillContext(shouldSave: true);
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(
        context,
        message: e.message(Localizations.localeOf(context).languageCode),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(appLocaleProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    final loading = ref.watch(signInProvider).isLoading;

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
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthEntrance(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            PopupMenuButton<String>(
                              onSelected: (code) => ref
                                  .read(appLocaleProvider.notifier)
                                  .setLocale(code),
                              icon: const Icon(Icons.language_rounded),
                              tooltip: l10n.language,
                              itemBuilder: (_) => [
                                _localeMenuItem('en', l10n.english, locale),
                                _localeMenuItem('ur', l10n.urdu, locale),
                                _localeMenuItem('ar', l10n.arabic, locale),
                              ],
                            ),
                            const SizedBox(width: ArcticSpacing.sm),
                            PopupMenuButton<AppThemeMode>(
                              onSelected: (mode) => ref
                                  .read(appThemeModeProvider.notifier)
                                  .setMode(mode),
                              icon: Icon(_themeIcon(themeMode)),
                              tooltip: l10n.theme,
                              itemBuilder: (_) => [
                                _themeMenuItem(
                                  AppThemeMode.auto,
                                  Icons.brightness_auto_rounded,
                                  l10n.themeAuto,
                                  themeMode,
                                ),
                                _themeMenuItem(
                                  AppThemeMode.dark,
                                  Icons.dark_mode_rounded,
                                  l10n.themeDark,
                                  themeMode,
                                ),
                                _themeMenuItem(
                                  AppThemeMode.light,
                                  Icons.light_mode_rounded,
                                  l10n.themeLight,
                                  themeMode,
                                ),
                                _themeMenuItem(
                                  AppThemeMode.highContrast,
                                  Icons.contrast_rounded,
                                  l10n.themeHighContrast,
                                  themeMode,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.xl),
                      AuthEntrance(
                        delayMs: 40,
                        child: AuthHeader(
                          title: l10n.appName,
                          subtitle: l10n.authLoginSubtitle,
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.xxl),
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
                        child: Focus(
                          onKeyEvent: _handlePasswordKeyEvent,
                          child: AuthPasswordField(
                            controller: _passwordController,
                            focusNode: _passwordFocusNode,
                            label: l10n.password,
                            autofillHints: const [AutofillHints.password],
                            enabled: !loading,
                            validator: (value) =>
                                (value == null || value.isEmpty)
                                ? l10n.enterPassword
                                : null,
                            onSubmitted: (_) => _submit(),
                          ),
                        ),
                      ),
                      if (_capsLockOn)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: ArcticSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.keyboard_capslock_rounded,
                                size: 18,
                                color: theme.colorScheme.error,
                              ),
                              const SizedBox(width: ArcticSpacing.sm),
                              Expanded(
                                child: Text(
                                  l10n.capsLockWarning,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: ArcticSpacing.sm),
                      AuthEntrance(
                        delayMs: 160,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: (v) =>
                                    setState(() => _rememberMe = v ?? false),
                              ),
                            ),
                            const SizedBox(width: ArcticSpacing.sm),
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _rememberMe = !_rememberMe),
                                child: Text(
                                  l10n.rememberMe,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: loading
                                  ? null
                                  : () => context.push('/forgot-password'),
                              child: Text(l10n.authForgotPasswordLink),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.lg),
                      AuthEntrance(
                        delayMs: 200,
                        child: AuthSubmitButton(
                          label: l10n.signIn,
                          loading: loading,
                          onPressed: _submit,
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.md),
                      AuthEntrance(
                        delayMs: 240,
                        child: AuthSwitchLink(
                          prompt: l10n.authNoAccountPrompt,
                          actionLabel: l10n.authCreateAccount,
                          onPressed: loading
                              ? null
                              : () => context.push('/register'),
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

  PopupMenuItem<String> _localeMenuItem(
    String code,
    String label,
    String current,
  ) {
    final selected = code == current;
    return PopupMenuItem(
      value: code,
      child: Row(
        children: [
          if (selected) ...[
            Icon(
              Icons.check,
              size: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: ArcticSpacing.sm),
          ],
          Text(label),
        ],
      ),
    );
  }

  IconData _themeIcon(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.auto:
        return Icons.brightness_auto_rounded;
      case AppThemeMode.dark:
        return Icons.dark_mode_rounded;
      case AppThemeMode.light:
        return Icons.light_mode_rounded;
      case AppThemeMode.highContrast:
        return Icons.contrast_rounded;
    }
  }

  PopupMenuItem<AppThemeMode> _themeMenuItem(
    AppThemeMode mode,
    IconData icon,
    String label,
    AppThemeMode current,
  ) {
    final selected = mode == current;
    return PopupMenuItem(
      value: mode,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: selected ? Theme.of(context).colorScheme.primary : null,
          ),
          const SizedBox(width: 8),
          Text(label),
          if (selected) ...[
            const Spacer(),
            Icon(
              Icons.check,
              size: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ],
      ),
    );
  }
}
