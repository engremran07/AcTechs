import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/settings/data/account_wipe_service.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Irreversible account-data wipe: the owner must type [confirmWord] and
/// re-enter the password; on success the session is signed out.
class ResetDataScreen extends ConsumerStatefulWidget {
  const ResetDataScreen({super.key});

  /// Typed exactly (Western letters) to enable the erase button; the same
  /// token is shown in every locale.
  static const String confirmWord = 'DELETE';

  @override
  ConsumerState<ResetDataScreen> createState() => _ResetDataScreenState();
}

class _ResetDataScreenState extends ConsumerState<ResetDataScreen> {
  final _confirmController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;
  WipeProgress? _progress;

  @override
  void dispose() {
    _confirmController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_busy &&
      _confirmController.text.trim() == ResetDataScreen.confirmWord &&
      _passwordController.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isWiping = ref.watch(currentUserProvider).value?.isWiping ?? false;

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(l.settingsResetDataTitle)),
        body: ListView(
          padding: AppScaffoldBody.listPadding(
            context,
            padding: const EdgeInsets.all(ArcticSpacing.lg),
          ),
          children: [
            ArcticCard(
              color: scheme.error.withValues(alpha: 0.08),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: scheme.error),
                  const SizedBox(width: ArcticSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.settingsResetDataWarningTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: ArcticSpacing.sm),
                        Text(
                          l.settingsResetDataWarningBody,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ArcticCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.settingsResetDataListTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: ArcticSpacing.md),
                  for (final name in AccountWipeService.collections)
                    Padding(
                      padding: const EdgeInsets.only(bottom: ArcticSpacing.xs),
                      child: Row(
                        children: [
                          Icon(Icons.circle, size: 6, color: scheme.error),
                          const SizedBox(width: ArcticSpacing.sm),
                          Expanded(child: Text(_collectionLabel(l, name))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (isWiping && !_busy)
              ArcticCard(
                color: scheme.error.withValues(alpha: 0.08),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.settingsResetDataResumeOffer,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: ArcticSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('resetResumeButton'),
                        style: FilledButton.styleFrom(
                          backgroundColor: scheme.error,
                          foregroundColor: scheme.onError,
                        ),
                        onPressed: _resume,
                        child: Text(l.settingsResetDataResumeAction),
                      ),
                    ),
                  ],
                ),
              ),
            ArcticCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const ValueKey('resetConfirmField'),
                    controller: _confirmController,
                    enabled: !_busy,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: l.settingsResetDataTypeLabel(
                        ResetDataScreen.confirmWord,
                      ),
                      prefixIcon: const Icon(Icons.keyboard_rounded),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: ArcticSpacing.lg),
                  TextField(
                    key: const ValueKey('resetPasswordField'),
                    controller: _passwordController,
                    enabled: !_busy,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: l.settingsWipePasswordLabel,
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: ArcticSpacing.xl),
                  if (_busy) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: ArcticSpacing.md),
                    Text(
                      l.settingsResetDataInProgress,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (_progress != null) ...[
                      const SizedBox(height: ArcticSpacing.xs),
                      Text(
                        l.settingsWipeProgress(
                          _collectionLabel(l, _progress!.collection),
                          _progress!.deleted,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: ArcticSpacing.lg),
                  ],
                  FilledButton(
                    key: const ValueKey('resetSubmitButton'),
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.error,
                      foregroundColor: scheme.onError,
                    ),
                    onPressed: _canSubmit ? _reset : null,
                    child: Text(l.settingsResetDataAction),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reset() {
    return _run(
      (service) => service.resetData(
        password: _passwordController.text,
        onProgress: _onProgress,
      ),
    );
  }

  Future<void> _resume() {
    return _run((service) => service.resumeIfNeeded(onProgress: _onProgress));
  }

  void _onProgress(WipeProgress progress) {
    if (mounted) setState(() => _progress = progress);
  }

  Future<void> _run(
    Future<void> Function(AccountWipeService service) action,
  ) async {
    final l = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    setState(() {
      _busy = true;
      _progress = null;
    });
    try {
      await action(ref.read(accountWipeServiceProvider));
      if (!mounted) return;
      AppFeedback.success(
        context,
        message: '${l.settingsWipeDone} ${l.settingsResetDataDoneBody}',
      );
      await ref.read(signInProvider.notifier).signOut();
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(context, message: error.message(languageCode));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _collectionLabel(AppLocalizations l, String name) {
    return switch (name) {
      AppConstants.jobsCollection => l.settingsWipeCollectionJobs,
      AppConstants.techniciansCollection => l.settingsWipeCollectionTechnicians,
      AppConstants.companiesCollection => l.settingsWipeCollectionCompanies,
      AppConstants.invoiceClaimsCollection =>
        l.settingsWipeCollectionInvoiceClaims,
      AppConstants.dailyInvoicesCollection =>
        l.settingsWipeCollectionDailyInvoices,
      AppConstants.acInstallsCollection => l.settingsWipeCollectionAcInstalls,
      AppConstants.expensesCollection => l.settingsWipeCollectionExpenses,
      AppConstants.earningsCollection => l.settingsWipeCollectionEarnings,
      AppConstants.invoicesCollection => l.settingsWipeCollectionInvoices,
      AppConstants.importPresetsCollection =>
        l.settingsWipeCollectionImportPresets,
      AppConstants.importBatchesCollection =>
        l.settingsWipeCollectionImportBatches,
      AppConstants.settingsCollection => l.settingsWipeCollectionSettings,
      _ => name,
    };
  }
}
