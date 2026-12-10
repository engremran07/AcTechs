import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/core/models/invoice_sequence.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/phone_input_field.dart';
import 'package:ac_techs/core/widgets/shell_insets.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/invoices/domain/invoice_numbering.dart';
import 'package:ac_techs/features/invoices/domain/vat_number_validator.dart';
import 'package:ac_techs/features/invoices/presentation/billing/setup_invoice_sequence_store.dart';
import 'package:ac_techs/features/invoices/presentation/billing/setup_profile_widgets.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// The configurable invoice header (`/billing/setup`): seller identity,
/// VAT settings, address, footer, document numbering and a live preview.
class InvoiceProfileScreen extends ConsumerStatefulWidget {
  const InvoiceProfileScreen({super.key});

  @override
  ConsumerState<InvoiceProfileScreen> createState() =>
      _InvoiceProfileScreenState();
}

class _InvoiceProfileScreenState extends ConsumerState<InvoiceProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameEn = TextEditingController();
  final _nameAr = TextEditingController();
  final _vat = TextEditingController();
  final _cr = TextEditingController();
  final _vatRate = TextEditingController();
  final _street = TextEditingController();
  final _streetAr = TextEditingController();
  final _building = TextEditingController();
  final _district = TextEditingController();
  final _districtAr = TextEditingController();
  final _city = TextEditingController();
  final _cityAr = TextEditingController();
  final _postal = TextEditingController();
  final _country = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _footerEn = TextEditingController();
  final _footerAr = TextEditingController();
  final _bank = TextEditingController();
  final _iban = TextEditingController();
  final _termsEn = TextEditingController();
  final _termsAr = TextEditingController();
  final _invoicePrefix = TextEditingController();
  final _receiptPrefix = TextEditingController();
  final _creditPrefix = TextEditingController();
  final _debitPrefix = TextEditingController();
  final _invoiceNext = TextEditingController();
  final _receiptNext = TextEditingController();
  final _creditNext = TextEditingController();
  final _debitNext = TextEditingController();

  bool _initialized = false;
  bool _saving = false;
  bool _vatRegistered = false;
  InvoiceProfile _loaded = const InvoiceProfile();
  InvoiceSequence _sequence = const InvoiceSequence();

  List<TextEditingController> get _controllers => [
    _nameEn,
    _nameAr,
    _vat,
    _cr,
    _vatRate,
    _street,
    _streetAr,
    _building,
    _district,
    _districtAr,
    _city,
    _cityAr,
    _postal,
    _country,
    _phone,
    _email,
    _footerEn,
    _footerAr,
    _bank,
    _iban,
    _termsEn,
    _termsAr,
    _invoicePrefix,
    _receiptPrefix,
    _creditPrefix,
    _debitPrefix,
    _invoiceNext,
    _receiptNext,
    _creditNext,
    _debitNext,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  static String _formatRate(double rate) =>
      rate % 1 == 0 ? rate.toStringAsFixed(0) : rate.toString();

  void _initFrom(InvoiceProfile profile, InvoiceSequence sequence) {
    _initialized = true;
    _loaded = profile;
    _sequence = sequence;
    _vatRegistered = profile.vatRegistered;
    _nameEn.text = profile.sellerNameEn;
    _nameAr.text = profile.sellerNameAr;
    _vat.text = profile.vatNumber;
    _cr.text = profile.crNumber;
    _vatRate.text = _formatRate(profile.defaultVatRate);
    _street.text = profile.streetEn;
    _streetAr.text = profile.streetAr;
    _building.text = profile.buildingNumber;
    _district.text = profile.districtEn;
    _districtAr.text = profile.districtAr;
    _city.text = profile.cityEn;
    _cityAr.text = profile.cityAr;
    _postal.text = profile.postalCode;
    _country.text = profile.country;
    _phone.text = profile.phone;
    _email.text = profile.email;
    _footerEn.text = profile.footerEn;
    _footerAr.text = profile.footerAr;
    _bank.text = profile.bankName;
    _iban.text = profile.iban;
    _termsEn.text = profile.termsEn;
    _termsAr.text = profile.termsAr;
    _invoicePrefix.text = profile.invoicePrefix;
    _receiptPrefix.text = profile.receiptPrefix;
    _creditPrefix.text = profile.creditPrefix;
    _debitPrefix.text = profile.debitPrefix;
    _invoiceNext.text = '${sequence.invoiceNext}';
    _receiptNext.text = '${sequence.receiptNext}';
    _creditNext.text = '${sequence.creditNext}';
    _debitNext.text = '${sequence.debitNext}';
  }

  int _nextOf(TextEditingController controller, int fallback) =>
      int.tryParse(controller.text.trim()) ?? fallback;

  InvoiceProfile _draft() => _loaded.copyWith(
    sellerNameEn: _nameEn.text.trim(),
    sellerNameAr: _nameAr.text.trim(),
    vatNumber: VatNumberValidator.normalize(_vat.text.trim()),
    vatRegistered: _vatRegistered,
    crNumber: _cr.text.trim(),
    defaultVatRate:
        double.tryParse(_vatRate.text.trim()) ?? _loaded.defaultVatRate,
    streetEn: _street.text.trim(),
    streetAr: _streetAr.text.trim(),
    buildingNumber: _building.text.trim(),
    districtEn: _district.text.trim(),
    districtAr: _districtAr.text.trim(),
    cityEn: _city.text.trim(),
    cityAr: _cityAr.text.trim(),
    postalCode: _postal.text.trim(),
    country: _country.text.trim().toUpperCase(),
    phone: _phone.text.trim(),
    email: _email.text.trim(),
    footerEn: _footerEn.text.trim(),
    footerAr: _footerAr.text.trim(),
    bankName: _bank.text.trim(),
    iban: _iban.text.trim(),
    termsEn: _termsEn.text.trim(),
    termsAr: _termsAr.text.trim(),
    invoicePrefix: _invoicePrefix.text.trim(),
    receiptPrefix: _receiptPrefix.text.trim(),
    creditPrefix: _creditPrefix.text.trim(),
    debitPrefix: _debitPrefix.text.trim(),
  );

  String _nextInvoiceNumber() {
    final prefix = _invoicePrefix.text.trim();
    return InvoiceNumbering.format(
      prefix.isEmpty ? _loaded.invoicePrefix : prefix,
      DateTime.now().year,
      _nextOf(_invoiceNext, _sequence.invoiceNext),
    );
  }

  String? _validateBusinessName(String? _) {
    if (_nameEn.text.trim().isEmpty && _nameAr.text.trim().isEmpty) {
      return context.l10n.billingSetupBusinessNameRequired;
    }
    return null;
  }

  String? _validateVat(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty && !_vatRegistered) return null;
    return VatNumberValidator.isValid(text)
        ? null
        : context.l10n.billingSetupVatInvalid;
  }

  String? _validateDigits(String? value, int length, String message) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    return RegExp('^\\d{$length}\$').hasMatch(text) ? null : message;
  }

  String? _validateRate(String? value) {
    final rate = double.tryParse(value?.trim() ?? '');
    if (rate == null || !rate.isFinite || rate < 0 || rate > 100) {
      return context.l10n.billingSetupVatRateInvalid;
    }
    return null;
  }

  String? _validatePrefix(String? value) => (value?.trim() ?? '').isEmpty
      ? context.l10n.billingSetupPrefixRequired
      : null;

  String? _validateNext(String? value) {
    final next = int.tryParse(value?.trim() ?? '');
    if (next == null || next < 1) {
      return context.l10n.billingSetupNextNumberInvalid;
    }
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    setState(() => _saving = true);
    try {
      _loaded = await ref.read(invoiceProfileRepositoryProvider).save(_draft());
      final invoiceNext = _nextOf(_invoiceNext, _sequence.invoiceNext);
      final receiptNext = _nextOf(_receiptNext, _sequence.receiptNext);
      final creditNext = _nextOf(_creditNext, _sequence.creditNext);
      final debitNext = _nextOf(_debitNext, _sequence.debitNext);
      if (invoiceNext != _sequence.invoiceNext ||
          receiptNext != _sequence.receiptNext ||
          creditNext != _sequence.creditNext ||
          debitNext != _sequence.debitNext) {
        await ref
            .read(invoiceSequenceStoreProvider)
            .saveNextNumbers(
              invoiceNext: invoiceNext,
              receiptNext: receiptNext,
              creditNext: creditNext,
              debitNext: debitNext,
            );
        _sequence = _sequence.copyWith(
          invoiceNext: invoiceNext,
          receiptNext: receiptNext,
          creditNext: creditNext,
          debitNext: debitNext,
        );
      }
      ref.invalidate(invoiceProfileProvider);
      ref.invalidate(invoiceSequenceProvider);
      if (!mounted) return;
      AppFeedback.success(context, message: l.billingSetupProfileSaved);
    } on AppException catch (error) {
      if (!mounted) return;
      AppFeedback.error(context, message: error.message(locale));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(
    TextEditingController controller, {
    required String label,
    String? Function(String?)? validator,
    List<TextInputFormatter>? formatters,
    TextInputType? keyboardType,
    int? maxLength,
    int maxLines = 1,
    bool ltr = false,
  }) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ArcticSpacing.md),
      child: TextFormField(
        controller: controller,
        validator: validator,
        inputFormatters: formatters,
        keyboardType: keyboardType,
        maxLength: maxLength,
        maxLines: maxLines,
        textDirection: ltr ? TextDirection.ltr : null,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: label, counterText: ''),
      ),
    );
  }

  Widget _numberingRow(
    TextEditingController prefix,
    TextEditingController next, {
    required String prefixLabel,
  }) {
    final l = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: _field(
            prefix,
            label: prefixLabel,
            validator: _validatePrefix,
            ltr: true,
          ),
        ),
        const SizedBox(width: ArcticSpacing.md),
        Expanded(
          child: _field(
            next,
            label: l.billingSetupNextNumberLabel,
            validator: _validateNext,
            formatters: [
              const WesternDigitsInputFormatter(),
              FilteringTextInputFormatter.digitsOnly,
            ],
            keyboardType: TextInputType.number,
            ltr: true,
          ),
        ),
      ],
    );
  }

  Widget _form() {
    final l = context.l10n;
    final digitsFormatters = [
      const WesternDigitsInputFormatter(),
      FilteringTextInputFormatter.digitsOnly,
    ];
    return Form(
      key: _formKey,
      child: ListView(
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.fromLTRB(
            ArcticSpacing.lg,
            0,
            ArcticSpacing.lg,
            ArcticSpacing.lg,
          ),
        ),
        children: [
          SetupSectionHeader(l.billingSetupBusinessSection),
          _field(
            _nameEn,
            label: l.billingSetupBusinessNameEnLabel,
            validator: _validateBusinessName,
          ),
          _field(_nameAr, label: l.billingSetupBusinessNameArLabel),
          SetupSectionHeader(l.billingSetupVatSection),
          SwitchListTile(
            value: _vatRegistered,
            onChanged: (value) => setState(() => _vatRegistered = value),
            contentPadding: EdgeInsets.zero,
            title: Text(l.billingSetupVatRegistered),
            subtitle: Text(l.billingSetupVatRegisteredHint),
          ),
          const SizedBox(height: ArcticSpacing.sm),
          _field(
            _vat,
            label: l.billingSetupVatNumberLabel,
            validator: _validateVat,
            formatters: digitsFormatters,
            keyboardType: TextInputType.number,
            maxLength: 15,
            ltr: true,
          ),
          _field(
            _vatRate,
            label: l.billingSetupVatRateLabel,
            validator: _validateRate,
            formatters: [const WesternDigitsInputFormatter()],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ltr: true,
          ),
          _field(
            _cr,
            label: l.billingSetupCrNumberLabel,
            formatters: digitsFormatters,
            keyboardType: TextInputType.number,
            ltr: true,
          ),
          SetupSectionHeader(l.billingSetupAddressSection),
          _field(_street, label: l.billingSetupStreetLabel),
          _field(_streetAr, label: l.billingSetupStreetArLabel),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field(
                  _building,
                  label: l.billingSetupBuildingLabel,
                  validator: (v) =>
                      _validateDigits(v, 4, l.billingSetupBuildingInvalid),
                  formatters: digitsFormatters,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  ltr: true,
                ),
              ),
              const SizedBox(width: ArcticSpacing.md),
              Expanded(
                child: _field(
                  _postal,
                  label: l.billingSetupPostalLabel,
                  validator: (v) =>
                      _validateDigits(v, 5, l.billingSetupPostalInvalid),
                  formatters: digitsFormatters,
                  keyboardType: TextInputType.number,
                  maxLength: 5,
                  ltr: true,
                ),
              ),
            ],
          ),
          _field(_district, label: l.billingSetupDistrictLabel),
          _field(_districtAr, label: l.billingSetupDistrictArLabel),
          _field(_city, label: l.billingSetupCityLabel),
          _field(_cityAr, label: l.billingSetupCityArLabel),
          _field(
            _country,
            label: l.customerInvoiceCountryCode,
            maxLength: 2,
            ltr: true,
          ),
          SetupSectionHeader(l.billingSetupContactSection),
          _invoicePhoneField(),
          _field(
            _email,
            label: l.email,
            keyboardType: TextInputType.emailAddress,
            ltr: true,
          ),
          SetupSectionHeader(l.billingSetupFooterSection),
          _field(_bank, label: l.customerInvoiceBankName),
          _field(
            _iban,
            label: l.customerInvoiceIban,
            ltr: true,
            formatters: [const WesternDigitsInputFormatter()],
          ),
          _field(
            _termsEn,
            label: l.customerInvoiceTermsEnglish,
            maxLines: 3,
            maxLength: 2000,
          ),
          _field(
            _termsAr,
            label: l.customerInvoiceTermsArabic,
            maxLines: 3,
            maxLength: 2000,
          ),
          _field(
            _footerEn,
            label: l.billingSetupFooterEnLabel,
            maxLines: 2,
            maxLength: 1000,
          ),
          _field(
            _footerAr,
            label: l.billingSetupFooterArLabel,
            maxLines: 2,
            maxLength: 1000,
          ),
          const SetupLogoNote(),
          SetupSectionHeader(l.billingSetupNumberingSection),
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: ArcticSpacing.md),
            child: Text(
              l.billingSetupNumberingHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          _numberingRow(
            _invoicePrefix,
            _invoiceNext,
            prefixLabel: l.billingSetupInvoicePrefixLabel,
          ),
          SetupSectionHeader(l.billingSetupPreviewSection),
          SetupProfilePreview(
            profile: _draft(),
            nextInvoiceNumber: _nextInvoiceNumber(),
          ),
        ],
      ),
    );
  }

  Widget _invoicePhoneField() {
    final preference = ref.watch(defaultPhoneCountryProvider);
    final defaultCountry = preference.value ?? PhoneNormalizer.pakistan;
    final error = preference.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (preference.hasError)
          ErrorCard(
            exception: error is AppException
                ? error
                : NetworkException.syncFailed(),
            locale: Localizations.localeOf(context).languageCode,
            onRetry: () => ref.invalidate(defaultPhoneCountryProvider),
          ),
        PhoneInputField(
          initialValue: _phone.text.trim().isEmpty
              ? null
              : TechnicianPhone(e164: _phone.text.trim()),
          defaultCountry: defaultCountry,
          labelText: context.l10n.phone,
          onChanged: (phone) => _phone.text = phone?.e164 ?? '',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final profileAsync = ref.watch(invoiceProfileProvider);
    final sequenceAsync = ref.watch(invoiceSequenceProvider);
    final profile = profileAsync.value;
    final sequence = sequenceAsync.value;
    final error = profileAsync.error ?? sequenceAsync.error;

    final Widget body;
    if (error != null && !_initialized) {
      body = SingleChildScrollView(
        padding: AppScaffoldBody.listPadding(context),
        child: ErrorCard(
          exception: error is AppException
              ? error
              : InvoiceException.loadFailed(),
          locale: locale,
          onRetry: () {
            ref.invalidate(invoiceProfileProvider);
            ref.invalidate(invoiceSequenceProvider);
          },
        ),
      );
    } else if (!_initialized && (profile == null || sequence == null)) {
      body = const Padding(
        padding: EdgeInsets.all(ArcticSpacing.lg),
        child: ArcticShimmer(count: 5),
      );
    } else {
      if (!_initialized) _initFrom(profile!, sequence!);
      final form = _form();
      body = MediaQuery.disableAnimationsOf(context)
          ? form
          : form.animate().fadeIn(duration: 200.ms);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.billingSetupProfileTitle)),
      body: body,
      bottomNavigationBar: _initialized
          ? Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                ArcticSpacing.lg,
                ArcticSpacing.sm,
                ArcticSpacing.lg,
                ArcticSpacing.sm + ShellInsets.of(context).bottomInset,
              ),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l.save),
              ),
            )
          : null,
    );
  }
}
