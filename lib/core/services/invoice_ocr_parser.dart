import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// Result of parsing raw OCR text from an invoice photo.
///
/// All fields are best-effort. On-device ML Kit reliably reads Western digits
/// (invoice numbers, Saudi mobile numbers) but cannot read Arabic script, so
/// [clientName] may be empty even when present on the paper invoice — the
/// technician confirms / types the Arabic name after the scan pre-fills.
class InvoiceOcrResult {
  const InvoiceOcrResult({
    this.invoiceNumber = '',
    this.clientPhone = '',
    this.clientName = '',
    this.matchedCompanyPattern = '',
    this.rawText = '',
  });

  /// Extracted invoice number (Western digits, no prefix).
  final String invoiceNumber;

  /// Extracted Saudi mobile number, normalised to `05XXXXXXXX`.
  final String clientPhone;

  /// Best-effort customer name (usually Latin only — Arabic is not read).
  final String clientName;

  /// Name of the company pattern that matched (e.g. `al amoudi`), or empty.
  final String matchedCompanyPattern;

  /// Full normalised OCR text (Western digits) for debugging / fallback.
  final String rawText;

  bool get hasAnyField =>
      invoiceNumber.isNotEmpty ||
      clientPhone.isNotEmpty ||
      clientName.isNotEmpty;

  InvoiceOcrResult copyWith({
    String? invoiceNumber,
    String? clientPhone,
    String? clientName,
    String? matchedCompanyPattern,
    String? rawText,
  }) {
    return InvoiceOcrResult(
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      clientPhone: clientPhone ?? this.clientPhone,
      clientName: clientName ?? this.clientName,
      matchedCompanyPattern:
          matchedCompanyPattern ?? this.matchedCompanyPattern,
      rawText: rawText ?? this.rawText,
    );
  }
}

/// Pure, dependency-free parser that extracts the three job-identity fields
/// (invoice number, customer phone, customer name) from raw OCR text.
///
/// This class has NO Flutter / plugin imports so it is fully unit-testable.
/// The [InvoiceOcrService] feeds it the recognised text from ML Kit.
///
/// Strategy is company-aware: known companies (currently "Al Amoudi") get a
/// tuned extractor that understands their two invoice layouts (thermal receipt
/// and A4 tax invoice). Unknown companies fall back to a robust generic
/// extractor. New company patterns are added by extending [_companyPatterns].
class InvoiceOcrParser {
  const InvoiceOcrParser._();

  /// Saudi mobile number: starts with 05, 10 digits total. Also matches the
  /// `9665XXXXXXXX` international form which is normalised back to `05...`.
  static final RegExp _saudiMobile = RegExp(r'(?:00966|\+?966|0)5\d{8}');

  /// A run of 8–14 digits — candidate invoice number (Al Amoudi uses 10).
  static final RegExp _longDigitRun = RegExp(r'\d{8,14}');

  /// Keyword → label used to find an invoice number on a labelled line.
  static const List<String> _invoiceKeywords = [
    'invoice number',
    'invoice no',
    'invoice #',
    'invoice',
    'inv no',
    'inv #',
    'inv',
    'bill no',
    'رقم الفاتورة',
    'فاتورة',
  ];

  static const List<String> _phoneKeywords = [
    'phone no',
    'phone',
    'mobile',
    'tel',
    'جوال',
    'جوال العميل',
    'هاتف',
    'الجوال',
  ];

  static const List<String> _nameKeywords = [
    'customer name',
    'client name',
    'اسم العميل',
    'name',
    'customer',
    'client',
    'العميل',
    'الاسم',
  ];

  /// Tokens that follow a name keyword but are clearly NOT a customer name
  /// (e.g. "Customer Vat Inf" header on Al Amoudi thermal receipts).
  static const List<String> _nameNoiseTokens = [
    'vat',
    'inf',
    'info',
    'information',
    'number',
    'no',
    'id',
    'tax',
    'address',
    'detail',
    'details',
  ];

  /// Known company-specific invoice signatures. Order matters: first match
  /// wins. Each entry lists lowercase tokens that, if any appear in the OCR
  /// text, identify the company.
  static const Map<String, List<String>> _companyPatterns = {
    'al amoudi': [
      'alamoudi',
      'al amoudi',
      'al-amoudi',
      'amoudi',
      'العمودي',
      'محمد حسن عمر العمودي',
    ],
  };

  /// Parse [rawOcrText] into an [InvoiceOcrResult].
  ///
  /// [companyHint] — optional company name selected on the form; used to bias
  /// company pattern detection when the OCR text is ambiguous.
  static InvoiceOcrResult parse(String rawOcrText, {String? companyHint}) {
    final normalized = NumeralNormalizer.normalizeForDisplay(rawOcrText);
    if (normalized.trim().isEmpty) {
      return InvoiceOcrResult(rawText: normalized);
    }

    final lines = normalized
        .split(RegExp(r'[\r\n]+'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final company = _detectCompany(normalized, companyHint);

    final invoiceNumber = _extractInvoice(lines, normalized);
    final phone = _extractPhone(lines, normalized);
    final name = _extractName(lines);

    return InvoiceOcrResult(
      invoiceNumber: invoiceNumber,
      clientPhone: phone,
      clientName: name,
      matchedCompanyPattern: company,
      rawText: normalized,
    );
  }

  static String _detectCompany(String text, String? companyHint) {
    final lower = text.toLowerCase();
    for (final entry in _companyPatterns.entries) {
      for (final token in entry.value) {
        if (lower.contains(token.toLowerCase())) return entry.key;
      }
    }
    // Fall back to the form's selected company if its name is a known pattern.
    if (companyHint != null) {
      final hint = companyHint.toLowerCase().trim();
      for (final entry in _companyPatterns.entries) {
        if (hint.contains(entry.key)) return entry.key;
      }
    }
    return '';
  }

  /// Extract the invoice number. Prefers a labelled line ("Invoice Number …"),
  /// then a 10-digit run (Al Amoudi format), then the longest digit run.
  static String _extractInvoice(List<String> lines, String full) {
    // 1) Labelled line: take digits appearing on the same line as a keyword.
    final labelled = _digitsNearKeyword(lines, _invoiceKeywords, _longDigitRun);
    if (labelled.isNotEmpty) return labelled;

    // 2) Al Amoudi style: exactly-10-digit token (e.g. 2601011592).
    final tenDigit = RegExp(r'\b\d{10}\b').firstMatch(full);
    if (tenDigit != null) {
      final candidate = tenDigit.group(0)!;
      // Avoid mistaking a phone (05XXXXXXXX) for an invoice.
      if (!candidate.startsWith('05')) return candidate;
    }

    // 3) Longest non-phone digit run as a last resort.
    String best = '';
    for (final m in _longDigitRun.allMatches(full)) {
      final candidate = m.group(0)!;
      if (candidate.startsWith('05') && candidate.length == 10) continue;
      if (candidate.length > best.length) best = candidate;
    }
    return best;
  }

  /// Extract a Saudi mobile number, normalised to `05XXXXXXXX`.
  static String _extractPhone(List<String> lines, String full) {
    // 1) Labelled line first (Phone No: 0533133801).
    final labelledLine = _firstLineWithKeyword(lines, _phoneKeywords);
    if (labelledLine != null) {
      final m = _saudiMobile.firstMatch(labelledLine);
      if (m != null) return _normalizeSaudi(m.group(0)!);
    }
    // 2) Any Saudi mobile anywhere in the text.
    final any = _saudiMobile.firstMatch(full);
    if (any != null) return _normalizeSaudi(any.group(0)!);
    return '';
  }

  /// Best-effort customer name from a labelled line. ML Kit will not return
  /// Arabic glyphs, so this mostly recovers Latin-script names. Returns the
  /// portion after the keyword, stripped of digits and punctuation.
  static String _extractName(List<String> lines) {
    for (final keyword in _nameKeywords) {
      for (final line in lines) {
        final lower = line.toLowerCase();
        final idx = lower.indexOf(keyword);
        if (idx < 0) continue;
        var after = line.substring(idx + keyword.length);
        after = after.replaceFirst(RegExp(r'^[\s:：\-\.]+'), '');
        after = after.replaceAll(RegExp(r'\d'), '').trim();
        // Require at least two Latin letters to avoid noise.
        if (RegExp(r'[A-Za-z]{2,}').hasMatch(after) && !_isNameNoise(after)) {
          return _tidyName(after);
        }
      }
    }
    return '';
  }

  // ── helpers ──────────────────────────────────────────────────────────────

  static String _digitsNearKeyword(
    List<String> lines,
    List<String> keywords,
    RegExp digitRun,
  ) {
    for (final keyword in keywords) {
      for (var i = 0; i < lines.length; i++) {
        final lower = lines[i].toLowerCase();
        if (!lower.contains(keyword)) continue;
        // Same line.
        final sameLine = digitRun.firstMatch(lines[i]);
        if (sameLine != null && !_looksLikePhone(sameLine.group(0)!)) {
          return sameLine.group(0)!;
        }
        // Next line (labels often sit above their value).
        if (i + 1 < lines.length) {
          final nextLine = digitRun.firstMatch(lines[i + 1]);
          if (nextLine != null && !_looksLikePhone(nextLine.group(0)!)) {
            return nextLine.group(0)!;
          }
        }
      }
    }
    return '';
  }

  static String? _firstLineWithKeyword(
    List<String> lines,
    List<String> keywords,
  ) {
    for (final keyword in keywords) {
      for (final line in lines) {
        if (line.toLowerCase().contains(keyword)) return line;
      }
    }
    return null;
  }

  static bool _looksLikePhone(String digits) =>
      digits.length == 10 && digits.startsWith('05');

  static bool _isNameNoise(String candidate) {
    final lower = candidate.toLowerCase().trim();
    for (final token in _nameNoiseTokens) {
      if (lower == token || lower.startsWith('$token ')) return true;
    }
    return false;
  }

  static String _normalizeSaudi(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.startsWith('00966')) digits = digits.substring(5);
    if (digits.startsWith('966')) digits = digits.substring(3);
    if (digits.length == 9 && digits.startsWith('5')) digits = '0$digits';
    return digits;
  }

  static String _tidyName(String input) {
    final cleaned = input
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[^\w\s\u0600-\u06FF\.\-]'), '')
        .trim();
    return cleaned;
  }
}
