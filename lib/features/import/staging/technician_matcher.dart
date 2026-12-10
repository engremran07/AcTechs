import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';

/// How a technician named in a spreadsheet row relates to the roster.
enum TechnicianMatchKind {
  /// The row carries no technician name or phone.
  missing,

  /// The row names a technician that is not on the roster.
  unmatched,

  /// Matched by exact E.164 phone number.
  phone,

  /// Matched by name (case/diacritics-insensitive, token-set ratio).
  name,

  /// Several roster profiles fit equally well; the owner must choose.
  ambiguous,
}

/// Result of matching one row's technician against the roster.
class TechnicianMatch {
  const TechnicianMatch({
    required this.kind,
    this.key = '',
    this.profile,
    this.candidates = const <TechnicianProfile>[],
    this.score = 0,
    this.rawName = '',
    this.phoneE164 = '',
    this.invalidPhone = false,
  });

  final TechnicianMatchKind kind;

  /// Groups rows that refer to the same person; '' when [kind] is `missing`.
  /// Used to look up the owner's [TechnicianResolution].
  final String key;

  /// The roster profile for `phone` / `name` matches.
  final TechnicianProfile? profile;

  /// Roster profiles that fit for `ambiguous` matches.
  final List<TechnicianProfile> candidates;

  /// Name similarity (0-1); 1 for phone matches.
  final double score;
  final String rawName;

  /// Normalized E.164 phone from the row, or ''.
  final String phoneE164;

  /// The row had a phone value that is not a valid PK/SA mobile number.
  final bool invalidPhone;

  bool get isMatched => profile != null;
  bool get isAmbiguous => kind == TechnicianMatchKind.ambiguous;
  bool get needsResolution =>
      kind == TechnicianMatchKind.unmatched || isAmbiguous;
}

enum TechnicianResolutionAction {
  /// Assign the rows to [TechnicianResolution.existing].
  useExisting,

  /// Create a roster profile from the (editable) name and phone. Only done
  /// when [TechnicianResolution.confirmed] is true.
  createNew,

  /// Import the rows without a technician.
  unassigned,
}

/// The owner's decision for one unmatched or ambiguous technician. The UI
/// edits these (`copyWith`) before [ImportCommitService.commit]; nothing is
/// created on the roster until [confirmed] is true.
class TechnicianResolution {
  const TechnicianResolution({
    required this.key,
    required this.sourceName,
    required this.action,
    this.sourcePhone = '',
    this.name = '',
    this.phone = '',
    this.existing,
    this.candidates = const <TechnicianProfile>[],
    this.rowCount = 0,
    this.confirmed = false,
    this.aliasKeys = const <String>[],
  });

  final String key;

  /// Keys of name-only rows merged into this person (see
  /// [TechnicianMatcher.propose]).
  final List<String> aliasKeys;
  final String sourceName;

  /// E.164 phone found in the file, or ''.
  final String sourcePhone;
  final TechnicianResolutionAction action;

  /// Proposed profile name (editable).
  final String name;

  /// Proposed profile phone, any PK/SA format (editable; normalized on save).
  final String phone;
  final TechnicianProfile? existing;
  final List<TechnicianProfile> candidates;
  final int rowCount;
  final bool confirmed;

  bool get isAmbiguous => candidates.length > 1;

  bool covers(String rowKey) => rowKey == key || aliasKeys.contains(rowKey);

  bool get willCreate =>
      action == TechnicianResolutionAction.createNew &&
      confirmed &&
      name.trim().isNotEmpty;

  TechnicianResolution copyWith({
    TechnicianResolutionAction? action,
    String? name,
    String? phone,
    TechnicianProfile? existing,
    bool? confirmed,
  }) {
    return TechnicianResolution(
      key: key,
      sourceName: sourceName,
      sourcePhone: sourcePhone,
      action: action ?? this.action,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      existing: existing ?? this.existing,
      candidates: candidates,
      rowCount: rowCount,
      confirmed: confirmed ?? this.confirmed,
      aliasKeys: aliasKeys,
    );
  }
}

/// Matches spreadsheet technicians to the roster: exact E.164 phone first,
/// then normalized name with a token-set similarity of at least [threshold].
class TechnicianMatcher {
  TechnicianMatcher(
    Iterable<TechnicianProfile> roster, {
    this.threshold = defaultThreshold,
    this.ambiguityMargin = 0.05,
    this.defaultCountry = PhoneNormalizer.pakistan,
  }) : _active = roster.where((p) => !p.archived).toList(growable: false),
       _archived = roster.where((p) => p.archived).toList(growable: false);

  static const double defaultThreshold = 0.85;

  final double threshold;

  final String defaultCountry;

  /// Two name candidates closer than this are reported as ambiguous.
  final double ambiguityMargin;

  final List<TechnicianProfile> _active;
  final List<TechnicianProfile> _archived;

  TechnicianMatch match({String name = '', String phone = ''}) {
    final rawName = name.trim();
    final rawPhone = phone.trim();
    final normalizedPhone = rawPhone.isEmpty
        ? null
        : PhoneNormalizer.normalize(rawPhone, defaultCountry: defaultCountry);
    final e164 = normalizedPhone?.e164 ?? '';
    final invalidPhone = rawPhone.isNotEmpty && normalizedPhone == null;
    final nameKey = normalizeName(rawName);

    if (nameKey.isEmpty && e164.isEmpty) {
      return TechnicianMatch(
        kind: TechnicianMatchKind.missing,
        rawName: rawName,
        invalidPhone: invalidPhone,
      );
    }
    final key = resolutionKey(rawName, e164);

    if (e164.isNotEmpty) {
      final byPhone = _byPhone(_active, e164).isNotEmpty
          ? _byPhone(_active, e164)
          : _byPhone(_archived, e164);
      if (byPhone.length == 1) {
        return TechnicianMatch(
          kind: TechnicianMatchKind.phone,
          key: key,
          profile: byPhone.single,
          score: 1,
          rawName: rawName,
          phoneE164: e164,
        );
      }
      if (byPhone.length > 1) {
        return TechnicianMatch(
          kind: TechnicianMatchKind.ambiguous,
          key: key,
          candidates: byPhone,
          score: 1,
          rawName: rawName,
          phoneE164: e164,
        );
      }
    }

    if (nameKey.isNotEmpty) {
      final exact = _exactByName(_active, nameKey).isNotEmpty
          ? _exactByName(_active, nameKey)
          : _exactByName(_archived, nameKey);
      if (exact.isNotEmpty) {
        if (exact.length == 1) {
          return TechnicianMatch(
            kind: TechnicianMatchKind.name,
            key: key,
            profile: exact.single,
            score: 1,
            rawName: rawName,
            phoneE164: e164,
            invalidPhone: invalidPhone,
          );
        }
        return TechnicianMatch(
          kind: TechnicianMatchKind.ambiguous,
          key: key,
          candidates: exact,
          score: 1,
          rawName: rawName,
          phoneE164: e164,
          invalidPhone: invalidPhone,
        );
      }

      final scored = _scoreByName(_active, nameKey).isNotEmpty
          ? _scoreByName(_active, nameKey)
          : _scoreByName(_archived, nameKey);
      if (scored.isNotEmpty) {
        final top = scored.first;
        final tied = scored
            .where((c) => top.score - c.score <= ambiguityMargin)
            .toList(growable: false);
        return TechnicianMatch(
          kind: TechnicianMatchKind.ambiguous,
          key: key,
          candidates: tied.map((c) => c.profile).toList(growable: false),
          score: top.score,
          rawName: rawName,
          phoneE164: e164,
          invalidPhone: invalidPhone,
        );
      }
    }

    return TechnicianMatch(
      kind: TechnicianMatchKind.unmatched,
      key: key,
      rawName: rawName,
      phoneE164: e164,
      invalidPhone: invalidPhone,
    );
  }

  /// Builds the editable resolution list for every unmatched or ambiguous
  /// technician in [matches]. Unmatched people default to "create profile"
  /// (unconfirmed); ambiguous ones default to "unassigned" until chosen.
  /// A name-only entry merges into a phone-keyed entry with the same name.
  List<TechnicianResolution> propose(Iterable<TechnicianMatch> matches) {
    final groups = <String, _Group>{};
    for (final m in matches) {
      if (!m.needsResolution) continue;
      groups.putIfAbsent(m.key, () => _Group(m)).count++;
    }

    final phoneKeyedByName = <String, String>{};
    for (final entry in groups.entries) {
      final m = entry.value.first;
      if (m.phoneE164.isNotEmpty && !m.isAmbiguous) {
        phoneKeyedByName.putIfAbsent(normalizeName(m.rawName), () => entry.key);
      }
    }
    for (final key in groups.keys.toList()) {
      final group = groups[key]!;
      final m = group.first;
      if (m.phoneE164.isNotEmpty || m.isAmbiguous) continue;
      final target = phoneKeyedByName[normalizeName(m.rawName)];
      if (target != null && target != key) {
        groups[target]!.count += group.count;
        groups[target]!.mergedKeys.add(key);
        groups.remove(key);
      }
    }

    return groups.values
        .map((group) {
          final m = group.first;
          final name = m.rawName.isNotEmpty ? m.rawName : m.phoneE164;
          return TechnicianResolution(
            key: m.key,
            sourceName: m.rawName,
            sourcePhone: m.phoneE164,
            action: m.isAmbiguous
                ? TechnicianResolutionAction.unassigned
                : TechnicianResolutionAction.createNew,
            name: name,
            phone: m.phoneE164,
            candidates: m.candidates,
            rowCount: group.count,
            aliasKeys: group.mergedKeys,
          );
        })
        .toList(growable: false);
  }

  /// Key shared by every row naming the same person: the E.164 phone when
  /// present, else the normalized name.
  static String resolutionKey(String name, String phoneE164) {
    if (phoneE164.isNotEmpty) return 'p:$phoneE164';
    return 'n:${normalizeName(name)}';
  }

  List<TechnicianProfile> _byPhone(List<TechnicianProfile> pool, String e164) =>
      pool
          .where((p) => p.phones.any((phone) => phone.e164 == e164))
          .toList(growable: false);

  List<TechnicianProfile> _exactByName(
    List<TechnicianProfile> pool,
    String nameKey,
  ) => pool
      .where((p) => normalizeName(p.name) == nameKey)
      .toList(growable: false);

  List<_Scored> _scoreByName(List<TechnicianProfile> pool, String nameKey) {
    final scored = <_Scored>[];
    for (final profile in pool) {
      final other = normalizeName(profile.name);
      if (other.isEmpty) continue;
      final score = tokenSetRatio(nameKey, other);
      if (score >= threshold) scored.add(_Scored(profile, score));
    }
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored;
  }

  static const Map<String, String> _folds = {
    'àáâãäåāăą': 'a',
    'çćĉċč': 'c',
    'ďđ': 'd',
    'èéêëēĕėęě': 'e',
    'ĝğġģ': 'g',
    'ìíîïĩīĭįı': 'i',
    'ñńņň': 'n',
    'òóôõöøōŏő': 'o',
    'śŝşš': 's',
    'ţťŧ': 't',
    'ùúûüũūŭůűų': 'u',
    'ýÿŷ': 'y',
    'źżž': 'z',
    // Arabic / Urdu letter variants.
    'أإآٱ': 'ا',
    'ىیې': 'ي',
    'ےۓ': 'ي',
    'ة': 'ه',
    'ہھۂ': 'ه',
    'ک': 'ك',
    'ؤ': 'و',
  };

  static final Map<int, String> _foldMap = {
    for (final entry in _folds.entries)
      for (final rune in entry.key.runes) rune: entry.value,
  };

  static final RegExp _nonWord = RegExp(r'[^\p{L}\p{N}\s]', unicode: true);
  static final RegExp _marks = RegExp(r'\p{M}', unicode: true);
  static final RegExp _spaces = RegExp(r'\s+');

  /// Lower-cases, folds Latin accents and Arabic/Urdu letter variants,
  /// strips marks and punctuation, converts digits to Western and collapses
  /// whitespace.
  static String normalizeName(String raw) {
    if (raw.trim().isEmpty) return '';
    final lower = NumeralNormalizer.toWesternDigits(raw).toLowerCase();
    final folded = StringBuffer();
    for (final rune in lower.runes) {
      folded.write(_foldMap[rune] ?? String.fromCharCode(rune));
    }
    return folded
        .toString()
        .replaceAll('\u0640', '')
        .replaceAll(_marks, '')
        .replaceAll(_nonWord, ' ')
        .replaceAll(_spaces, ' ')
        .trim();
  }

  /// Token-set similarity (0-1) of two already-normalized names: shared
  /// tokens count fully, so a name that is a token subset of the other
  /// scores 1.
  static double tokenSetRatio(String a, String b) {
    final tokensA = a.split(' ').where((t) => t.isNotEmpty).toSet();
    final tokensB = b.split(' ').where((t) => t.isNotEmpty).toSet();
    if (tokensA.isEmpty || tokensB.isEmpty) return 0;
    final shared = (tokensA.intersection(tokensB).toList()..sort());
    final onlyA = (tokensA.difference(tokensB).toList()..sort());
    final onlyB = (tokensB.difference(tokensA).toList()..sort());
    final t0 = shared.join(' ');
    final t1 = [...shared, ...onlyA].join(' ');
    final t2 = [...shared, ...onlyB].join(' ');
    var best = _ratio(t1, t2);
    if (t0.isNotEmpty) {
      final r1 = _ratio(t0, t1);
      final r2 = _ratio(t0, t2);
      if (r1 > best) best = r1;
      if (r2 > best) best = r2;
    }
    return best;
  }

  static double _ratio(String a, String b) {
    if (a.isEmpty && b.isEmpty) return 1;
    final longest = a.length > b.length ? a.length : b.length;
    if (longest == 0) return 1;
    return 1 - _levenshtein(a, b) / longest;
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var previous = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final current = List<int>.filled(b.length + 1, 0);
      current[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        var value = previous[j] + 1;
        if (current[j - 1] + 1 < value) value = current[j - 1] + 1;
        if (previous[j - 1] + cost < value) value = previous[j - 1] + cost;
        current[j] = value;
      }
      previous = current;
    }
    return previous[b.length];
  }
}

class _Scored {
  const _Scored(this.profile, this.score);
  final TechnicianProfile profile;
  final double score;
}

class _Group {
  _Group(this.first);
  final TechnicianMatch first;
  final List<String> mergedKeys = <String>[];
  int count = 0;
}
