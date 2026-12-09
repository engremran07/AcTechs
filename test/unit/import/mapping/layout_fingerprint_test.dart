import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/import/mapping/column_matcher.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';
import 'package:ac_techs/features/import/mapping/layout_fingerprint.dart';

import '../fixtures.dart';

List<String> _headers(List<List<String>> rows) =>
    const HeaderScanner().scan('S', rows)!.headers;

void main() {
  group('LayoutFingerprint', () {
    test('ignores case, punctuation, spacing and digit script', () {
      final a = LayoutFingerprint.of(['Invoice No.', 'Date', 'Qty ٢']);
      final b = LayoutFingerprint.of(['  invoice  no', 'DATE', 'qty 2']);

      expect(a.hash, b.hash);
      expect(a.hash, hasLength(16));
      expect(a.compare(b), LayoutMatch.identical);
      expect(a.similarity(b), 1);
    });

    test(
      'same headers in another order are reordered with a different hash',
      () {
        final a = LayoutFingerprint.of(_headers(companyASheet()));
        final b = LayoutFingerprint.of(_headers(companyAReorderedSheet()));

        expect(a.compare(b), LayoutMatch.reordered);
        expect(a.hash, isNot(b.hash));
        expect(a.similarity(b), 0.95);
      },
    );

    test('a shared majority is partial; unrelated layouts are different', () {
      final base = LayoutFingerprint.of(['Date', 'Invoice', 'Client', 'Split']);
      final extra = LayoutFingerprint.of([
        'Date',
        'Invoice',
        'Client',
        'Split',
        'Window',
      ]);
      final other = LayoutFingerprint.of(_headers(companyBSheet()));

      expect(base.compare(extra), LayoutMatch.partial);
      expect(base.similarity(extra), closeTo(0.8, 0.001));
      expect(base.compare(other), LayoutMatch.different);
      expect(base.similarity(other), 0);
    });
  });

  group('preset comparison', () {
    final headersA = _headers(companyASheet());
    final preset = ImportPreset(
      id: 'p1',
      companyId: 'a',
      fingerprint: LayoutFingerprint.hashOf(headersA),
      mappings: {
        ImportField.date.key: 'Date',
        ImportField.invoiceNumber.key: 'Invoice No.',
        ImportField.splitUnits.key: 'Split',
      },
    );

    test('identical stored hash', () {
      expect(
        LayoutFingerprint.compareToPreset(preset, headersA),
        LayoutMatch.identical,
      );
    });

    test('reordered file with every mapped header still present', () {
      expect(
        LayoutFingerprint.compareToPreset(
          preset,
          _headers(companyAReorderedSheet()),
        ),
        LayoutMatch.reordered,
      );
    });

    test('some mapped headers missing is partial, none is different', () {
      expect(
        LayoutFingerprint.compareToPreset(preset, ['Date', 'Invoice No.', 'X']),
        LayoutMatch.partial,
      );
      expect(
        LayoutFingerprint.compareToPreset(preset, ['A', 'B', 'C']),
        LayoutMatch.different,
      );
    });

    test('bestPreset prefers identical, then the most recently used', () {
      final older = preset.copyWith(
        id: 'old',
        fingerprint: '',
        lastUsedAt: DateTime(2026, 1, 1),
      );
      final newer = preset.copyWith(
        id: 'new',
        fingerprint: '',
        lastUsedAt: DateTime(2026, 6, 1),
      );
      final reordered = _headers(companyAReorderedSheet());

      expect(
        LayoutFingerprint.bestPreset([older, newer], reordered)!.id,
        'new',
      );
      expect(
        LayoutFingerprint.bestPreset([older, newer, preset], headersA)!.id,
        'p1',
      );
      expect(LayoutFingerprint.bestPreset([preset], ['Q', 'R']), isNull);
    });

    test(
      'a preset built from a confirmed mapping reapplies to the next file',
      () {
        final headers = headersA;
        final mapping = ColumnMatcher.toMapping(
          const ColumnMatcher().suggest(headers),
        );
        final saved = ImportPreset(
          fingerprint: LayoutFingerprint.hashOf(headers),
          mappings: ColumnMatcher.presetMappings(headers, mapping),
        );
        final next = _headers(companyAReorderedSheet());

        final reused = ColumnMatcher.toMapping(
          const ColumnMatcher().suggest(next, preset: saved),
        );

        expect(reused[0], ImportField.invoiceNumber);
        expect(reused[1], ImportField.date);
        expect(
          const ColumnMatcher()
              .suggest(next, preset: saved)
              .values
              .where((s) => s.fromPreset),
          hasLength(11),
        );
      },
    );
  });
}
