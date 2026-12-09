import 'package:ac_techs/features/import/staging/technician_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

import 'staging_fixtures.dart';

void main() {
  final roster = [
    techProfile('t1', 'Muhammad Ali', phone: '+923001234567'),
    techProfile('t2', 'Ahmed Raza', phone: '+923111234567'),
    techProfile('t3', 'José Pérez'),
  ];

  group('TechnicianMatcher.match', () {
    test('phone beats a conflicting name', () {
      final m = TechnicianMatcher(
        roster,
      ).match(name: 'Ahmed Raza', phone: '0300 1234567');
      expect(m.kind, TechnicianMatchKind.phone);
      expect(m.profile!.id, 't1');
    });

    test('name match ignores case, accents and punctuation', () {
      final m = TechnicianMatcher(roster).match(name: '  JOSE   perez. ');
      expect(m.kind, TechnicianMatchKind.name);
      expect(m.profile!.id, 't3');
    });

    test('token order does not matter and near spelling still matches', () {
      final m = TechnicianMatcher(roster).match(name: 'Raza Ahmad');
      expect(m.kind, TechnicianMatchKind.name);
      expect(m.profile!.id, 't2');
    });

    test('dissimilar name is unmatched', () {
      final m = TechnicianMatcher(roster).match(name: 'Bilal Hussain');
      expect(m.kind, TechnicianMatchKind.unmatched);
      expect(m.profile, isNull);
    });

    test('shared first name is ambiguous', () {
      final matcher = TechnicianMatcher([
        techProfile('a', 'Ali Khan'),
        techProfile('b', 'Ali Raza'),
      ]);
      final m = matcher.match(name: 'Ali');
      expect(m.kind, TechnicianMatchKind.ambiguous);
      expect(m.candidates.map((p) => p.id), containsAll(['a', 'b']));
      expect(m.profile, isNull);
    });

    test('duplicate roster names are ambiguous, not silently picked', () {
      final matcher = TechnicianMatcher([
        techProfile('a', 'Bilal'),
        techProfile('b', 'Bilal'),
      ]);
      expect(matcher.match(name: 'Bilal').isAmbiguous, isTrue);
    });

    test('row with neither name nor phone is missing', () {
      expect(
        TechnicianMatcher(roster).match().kind,
        TechnicianMatchKind.missing,
      );
    });

    test('archived profiles are used only as a fallback', () {
      final matcher = TechnicianMatcher([
        techProfile('old', 'Sami Khan', archived: true),
        techProfile('new', 'Sami Khan'),
      ]);
      expect(matcher.match(name: 'Sami Khan').profile!.id, 'new');
      expect(
        TechnicianMatcher([
          techProfile('old', 'Sami Khan', archived: true),
        ]).match(name: 'Sami Khan').profile!.id,
        'old',
      );
    });

    test('Arabic letter variants normalize together', () {
      expect(
        TechnicianMatcher.normalizeName('أحمد'),
        TechnicianMatcher.normalizeName('احمد'),
      );
    });
  });

  group('TechnicianMatcher.propose', () {
    test('proposes one unconfirmed new profile per unmatched person', () {
      final matcher = TechnicianMatcher(roster);
      final matches = [
        matcher.match(name: 'Bilal Hussain', phone: '0345 1112223'),
        matcher.match(name: 'Bilal Hussain', phone: '03451112223'),
        matcher.match(name: 'Muhammad Ali'),
      ];
      final proposals = matcher.propose(matches);
      expect(proposals, hasLength(1));
      final p = proposals.single;
      expect(p.action, TechnicianResolutionAction.createNew);
      expect(p.name, 'Bilal Hussain');
      expect(p.phone, '+923451112223');
      expect(p.rowCount, 2);
      expect(p.confirmed, isFalse);
      expect(p.willCreate, isFalse);
      expect(p.copyWith(confirmed: true).willCreate, isTrue);
    });

    test(
      'name-only rows merge into the phone-keyed entry of the same name',
      () {
        final matcher = TechnicianMatcher(roster);
        final proposals = matcher.propose([
          matcher.match(name: 'Bilal', phone: '03451112223'),
          matcher.match(name: 'bilal'),
        ]);
        expect(proposals, hasLength(1));
        expect(proposals.single.rowCount, 2);
        expect(proposals.single.covers('n:bilal'), isTrue);
      },
    );

    test('ambiguous people default to unassigned with candidates', () {
      final matcher = TechnicianMatcher([
        techProfile('a', 'Ali Khan'),
        techProfile('b', 'Ali Raza'),
      ]);
      final proposals = matcher.propose([matcher.match(name: 'Ali')]);
      expect(proposals.single.action, TechnicianResolutionAction.unassigned);
      expect(proposals.single.isAmbiguous, isTrue);
    });
  });
}
