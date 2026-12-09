import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Section title used across the billing setup forms.
class SetupSectionHeader extends StatelessWidget {
  const SetupSectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: ArcticSpacing.lg,
        bottom: ArcticSpacing.sm,
      ),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// Explains where the invoice logo comes from (branding settings; no cloud
/// uploads on the current plan).
class SetupLogoNote extends StatelessWidget {
  const SetupLogoNote({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ArcticCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.image_outlined, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: ArcticSpacing.md),
          Expanded(
            child: Text(
              context.l10n.billingSetupLogoNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live preview of the invoice header as the owner edits the profile.
class SetupProfilePreview extends StatelessWidget {
  const SetupProfilePreview({
    super.key,
    required this.profile,
    required this.nextInvoiceNumber,
  });

  final InvoiceProfile profile;
  final String nextInvoiceNumber;

  String get _addressLine => [
    profile.streetEn,
    profile.buildingNumber,
    profile.districtEn,
    profile.cityEn,
    profile.postalCode,
    profile.country,
  ].map((part) => part.trim()).where((part) => part.isNotEmpty).join(', ');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final nameAr = profile.sellerNameAr.trim();
    final nameEn = profile.sellerNameEn.trim();
    final vat = profile.vatNumber.trim();
    final cr = profile.crNumber.trim();
    final addressAr = [
      profile.buildingNumber,
      profile.streetAr,
      profile.districtAr,
      profile.cityAr,
      profile.postalCode,
    ].where((part) => part.trim().isNotEmpty).join('، ');
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (nameAr.isNotEmpty)
            Text(
              nameAr,
              textDirection: TextDirection.rtl,
              style: theme.textTheme.titleMedium,
            ),
          if (nameEn.isNotEmpty)
            Text(
              nameEn,
              style: nameAr.isEmpty
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
            ),
          if (_addressLine.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.xs),
            Text(_addressLine, style: muted),
          ],
          if (addressAr.isNotEmpty)
            Text(addressAr, textDirection: TextDirection.rtl, style: muted),
          if (profile.phone.trim().isNotEmpty)
            Text(
              profile.phone.trim(),
              textDirection: TextDirection.ltr,
              style: muted,
            ),
          if (profile.email.trim().isNotEmpty)
            Text(profile.email.trim(), style: muted),
          if (profile.vatRegistered && vat.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.xs),
            Text(l.billingSetupVatValue(vat), style: muted),
          ],
          if (cr.isNotEmpty) Text(l.billingSetupCrValue(cr), style: muted),
          if (profile.bankName.isNotEmpty || profile.iban.isNotEmpty) ...[
            const Divider(height: ArcticSpacing.xl),
            Text(profile.bankName, style: muted),
            Text(profile.iban, textDirection: TextDirection.ltr, style: muted),
          ],
          if (profile.termsEn.trim().isNotEmpty)
            Text(
              profile.termsEn,
              textDirection: TextDirection.ltr,
              style: muted,
            ),
          if (profile.termsAr.trim().isNotEmpty)
            Text(
              profile.termsAr,
              textDirection: TextDirection.rtl,
              style: muted,
            ),
          if (profile.footerEn.isNotEmpty || profile.footerAr.isNotEmpty) ...[
            const Divider(height: ArcticSpacing.xl),
            if (profile.footerEn.isNotEmpty)
              Text(
                profile.footerEn,
                textDirection: TextDirection.ltr,
                style: muted,
              ),
            if (profile.footerAr.isNotEmpty)
              Text(
                profile.footerAr,
                textDirection: TextDirection.rtl,
                style: muted,
              ),
          ],
          const SizedBox(height: ArcticSpacing.md),
          Text(
            l.billingSetupPreviewNextInvoice(nextInvoiceNumber),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
