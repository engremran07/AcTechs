import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import 'package:ac_techs/core/services/invoice_ocr_parser.dart';

/// Where the invoice photo comes from.
enum InvoiceImageSource { camera, gallery }

/// Outcome of an OCR scan attempt.
enum InvoiceOcrStatus {
  /// Text recognised and at least one field extracted.
  success,

  /// The user cancelled image selection.
  cancelled,

  /// An image was captured but no usable text/fields were found.
  noText,

  /// OCR is not available on this platform (web / desktop).
  unsupported,

  /// A recoverable error occurred (camera denied, decode failure, etc.).
  error,
}

/// Combined scan outcome handed back to the UI.
class InvoiceScanOutcome {
  const InvoiceScanOutcome(this.status, [this.result, this.errorMessage]);

  final InvoiceOcrStatus status;
  final InvoiceOcrResult? result;
  final String? errorMessage;

  bool get isSuccess => status == InvoiceOcrStatus.success && result != null;
}

/// On-device invoice OCR service.
///
/// Uses Google ML Kit text recognition (free, offline, no Cloud Functions and
/// no API key) plus [ImagePicker] to capture or select an invoice photo. It is
/// Android/iOS only — [isSupported] returns false on web/desktop so callers can
/// hide the scan UI and the web build keeps working.
///
/// ML Kit's default Latin recogniser reliably reads Western digits (invoice
/// numbers, Saudi mobile numbers) and Latin names, but does not read Arabic
/// script; the [InvoiceOcrParser] handles that gracefully and the technician
/// confirms the Arabic client name after the scan pre-fills the form.
///
/// Scans are serialized: at most one is in flight, later calls queue behind it,
/// and [dispose] waits for the running scan before closing the recogniser.
/// Native objects are created lazily, so unsupported platforms never touch a
/// platform channel.
class InvoiceOcrService {
  InvoiceOcrService({ImagePicker? picker, TextRecognizer? recognizer})
    : _picker = picker,
      _recognizer = recognizer;

  /// Longest image side, in pixels, handed to the recogniser.
  static const double maxImageSide = 1600;

  ImagePicker? _picker;
  TextRecognizer? _recognizer;
  Future<void> _tail = Future<void>.value();
  bool _disposed = false;

  /// True only where on-device OCR is available (Android/iOS, not web).
  static bool get isSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Capture/select an invoice image and extract the three identity fields.
  ///
  /// [companyHint] is the company name currently selected on the form; it
  /// biases company-pattern detection when the OCR text is ambiguous.
  Future<InvoiceScanOutcome> scan({
    required InvoiceImageSource source,
    String? companyHint,
  }) {
    if (!isSupported) {
      return Future.value(
        const InvoiceScanOutcome(InvoiceOcrStatus.unsupported),
      );
    }

    final run = _tail.then((_) => _scanNow(source, companyHint));
    _tail = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  Future<InvoiceScanOutcome> _scanNow(
    InvoiceImageSource source,
    String? companyHint,
  ) async {
    if (_disposed) {
      return const InvoiceScanOutcome(
        InvoiceOcrStatus.error,
        null,
        'OCR service disposed',
      );
    }

    try {
      final picker = _picker ??= ImagePicker();
      final XFile? file = await picker.pickImage(
        source: source == InvoiceImageSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        imageQuality: 100,
        maxWidth: maxImageSide,
        maxHeight: maxImageSide,
      );
      if (file == null) {
        return const InvoiceScanOutcome(InvoiceOcrStatus.cancelled);
      }

      final inputImage = InputImage.fromFilePath(file.path);
      final recognizer = _recognizer ??= TextRecognizer(
        script: TextRecognitionScript.latin,
      );
      final recognized = await recognizer.processImage(inputImage);
      final rawText = recognized.text;

      if (rawText.trim().isEmpty) {
        return const InvoiceScanOutcome(InvoiceOcrStatus.noText);
      }

      final result = InvoiceOcrParser.parse(rawText, companyHint: companyHint);
      if (!result.hasAnyField) {
        return InvoiceScanOutcome(InvoiceOcrStatus.noText, result);
      }
      return InvoiceScanOutcome(InvoiceOcrStatus.success, result);
    } catch (e) {
      return InvoiceScanOutcome(InvoiceOcrStatus.error, null, e.toString());
    }
  }

  /// Release native ML Kit resources once any scan in flight has finished.
  /// Call from the owning widget's dispose; safe to call more than once.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _tail;
    final recognizer = _recognizer;
    _recognizer = null;
    if (!isSupported || recognizer == null) return;
    await recognizer.close();
  }
}
