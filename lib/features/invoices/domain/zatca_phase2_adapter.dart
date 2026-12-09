import 'package:ac_techs/features/invoices/domain/zatca_xml_builder.dart';

/// Outcome of a Phase 2 submission attempt. Cleared/reported outcomes are
/// deliberately not representable: this app never claims ZATCA acceptance.
enum ZatcaSubmitOutcome { notEnabled, failed }

class ZatcaSubmitResult {
  const ZatcaSubmitResult._(this.outcome, this.message);

  /// Phase 2 integration is not available in this build.
  const ZatcaSubmitResult.notEnabled()
    : this._(
        ZatcaSubmitOutcome.notEnabled,
        'ZATCA Phase 2 (clearance/reporting) is not enabled. This app produces '
        'Phase 1 level documents only and is not a ZATCA-certified solution.',
      );

  const ZatcaSubmitResult.failed(String message)
    : this._(ZatcaSubmitOutcome.failed, message);

  final ZatcaSubmitOutcome outcome;
  final String message;

  bool get isSuccess => false;
}

/// Seam for a future ZATCA Phase 2 integration (XAdES signing, QR tags 6-9,
/// CSID onboarding, clearance and reporting). Nothing here is implemented.
abstract class ZatcaPhase2Adapter {
  bool get isEnabled;

  Future<ZatcaSubmitResult> submit(InvoiceXmlInput input);
}

/// The only adapter shipped: never contacts ZATCA, never reports success.
class DisabledZatcaPhase2Adapter implements ZatcaPhase2Adapter {
  const DisabledZatcaPhase2Adapter();

  @override
  bool get isEnabled => false;

  @override
  Future<ZatcaSubmitResult> submit(InvoiceXmlInput input) async =>
      const ZatcaSubmitResult.notEnabled();
}
