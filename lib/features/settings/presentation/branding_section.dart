import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/phone_input_field.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/settings/presentation/branding_logo_preview.dart';
import 'package:ac_techs/features/settings/presentation/branding_logo_processor.dart';
import 'package:ac_techs/features/settings/presentation/settings_section.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

// NOTE: intended location is presentation/widgets/branding_section.dart; this
// session could not create the subfolder. Move when a shell is available.

/// Business branding (name and phone printed on reports) with an edit dialog.
class BrandingSection extends ConsumerWidget {
  const BrandingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final branding = ref.watch(appBrandingProvider);

    return SettingsSection(
      title: l.settingsBrandingTitle,
      children: [
        branding.when(
          loading: () => const ArcticShimmer(height: 64, count: 1),
          error: (error, _) => ErrorCard(
            exception: error is AppException
                ? error
                : NetworkException.syncFailed(),
            locale: languageCode,
            onRetry: () => ref.invalidate(appBrandingProvider),
          ),
          data: (config) => ListTile(
            leading: BrandingLogoPreview(logoBase64: config.logoBase64),
            title: Text(
              config.companyName.trim().isEmpty
                  ? l.settingsBrandingNoName
                  : config.companyName,
            ),
            subtitle: Text(
              config.phoneNumber.trim().isEmpty
                  ? l.settingsBrandingSubtitle
                  : config.phoneNumber,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.edit_rounded),
              tooltip: l.settingsBrandingEdit,
              onPressed: () => _edit(context, ref, config),
            ),
            onTap: () => _edit(context, ref, config),
          ),
        ),
      ],
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    AppBrandingConfig config,
  ) async {
    final l = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final updated = await showDialog<AppBrandingConfig>(
      context: context,
      builder: (_) => _BrandingEditDialog(config: config),
    );
    if (updated == null || !context.mounted) return;
    try {
      await ref.read(saveBrandingProvider)(updated);
      if (context.mounted) {
        AppFeedback.success(context, message: l.settingsBrandingSaved);
      }
    } on AppException catch (error) {
      if (context.mounted) {
        AppFeedback.error(context, message: error.message(languageCode));
      }
    }
  }
}

class _BrandingEditDialog extends ConsumerStatefulWidget {
  const _BrandingEditDialog({required this.config});

  final AppBrandingConfig config;

  @override
  ConsumerState<_BrandingEditDialog> createState() =>
      _BrandingEditDialogState();
}

class _BrandingEditDialogState extends ConsumerState<_BrandingEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.config.companyName,
  );
  late final TextEditingController _phoneController = TextEditingController(
    text: widget.config.phoneNumber,
  );
  late String _logoBase64 = widget.config.logoBase64;
  bool _processingLogo = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final l = context.l10n;
    final pickBytes = ref.read(brandingLogoBytesPickerProvider);
    final process = ref.read(brandingLogoProcessorProvider);
    setState(() => _processingLogo = true);
    try {
      final bytes = await pickBytes();
      if (!mounted || bytes == null) return;
      switch (process(bytes)) {
        case BrandingLogoEncoded(:final base64):
          setState(() => _logoBase64 = base64);
        case BrandingLogoUnreadable():
          AppFeedback.error(context, message: l.imageStorageInvalidImage);
        case BrandingLogoTooLarge():
          AppFeedback.error(context, message: l.settingsBrandingLogoTooLarge);
      }
    } finally {
      if (mounted) setState(() => _processingLogo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final phoneCountry = ref.watch(defaultPhoneCountryProvider);
    final defaultCountry = phoneCountry.value ?? PhoneNormalizer.pakistan;
    final phoneCountryError = phoneCountry.error;
    return AlertDialog(
      title: Text(l.settingsBrandingEdit),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LogoEditor(
                logoBase64: _logoBase64,
                processing: _processingLogo,
                onPick: _pickLogo,
                onRemove: () => setState(() => _logoBase64 = ''),
              ),
              const SizedBox(height: ArcticSpacing.lg),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l.settingsBrandingNameLabel,
                ),
              ),
              const SizedBox(height: ArcticSpacing.lg),
              if (phoneCountry.hasError)
                ErrorCard(
                  exception: phoneCountryError is AppException
                      ? phoneCountryError
                      : NetworkException.syncFailed(),
                  locale: Localizations.localeOf(context).languageCode,
                  onRetry: () => ref.invalidate(defaultPhoneCountryProvider),
                ),
              PhoneInputField(
                initialValue: _phoneController.text.trim().isEmpty
                    ? null
                    : TechnicianPhone(e164: _phoneController.text.trim()),
                defaultCountry: defaultCountry,
                labelText: l.settingsBrandingPhoneLabel,
                onChanged: (phone) => _phoneController.text = phone?.e164 ?? '',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _processingLogo
              ? null
              : () {
                  if (!_formKey.currentState!.validate()) return;
                  Navigator.of(context).pop(
                    widget.config.copyWith(
                      companyName: _nameController.text.trim(),
                      phoneNumber: _phoneController.text.trim(),
                      logoBase64: _logoBase64,
                    ),
                  );
                },
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// Logo preview plus upload/replace/remove actions with a busy state while
/// the picked photo is being formatted client-side.
class _LogoEditor extends StatelessWidget {
  const _LogoEditor({
    required this.logoBase64,
    required this.processing,
    required this.onPick,
    required this.onRemove,
  });

  final String logoBase64;
  final bool processing;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.companyLogo,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: ArcticSpacing.sm),
        Row(
          children: [
            Tooltip(
              message: l.tapToUploadLogo,
              child: InkWell(
                onTap: processing ? null : onPick,
                borderRadius: BorderRadius.circular(ArcticRadius.md),
                child: BrandingLogoPreview(logoBase64: logoBase64, size: 64),
              ),
            ),
            const SizedBox(width: ArcticSpacing.md),
            Expanded(
              child: processing
                  ? Row(
                      children: [
                        const SizedBox(
                          width: ArcticSpacing.lg,
                          height: ArcticSpacing.lg,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: ArcticSpacing.sm),
                        Expanded(
                          child: Text(
                            l.imageStorageProcessing,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    )
                  : Wrap(
                      spacing: ArcticSpacing.sm,
                      children: [
                        TextButton.icon(
                          onPressed: onPick,
                          icon: const Icon(Icons.upload_rounded),
                          label: Text(
                            logoBase64.isEmpty ? l.uploadLogo : l.replaceLogo,
                          ),
                        ),
                        if (logoBase64.isNotEmpty)
                          TextButton.icon(
                            onPressed: onRemove,
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: Text(l.removeLogo),
                            style: TextButton.styleFrom(
                              foregroundColor: theme.colorScheme.error,
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ],
    );
  }
}
