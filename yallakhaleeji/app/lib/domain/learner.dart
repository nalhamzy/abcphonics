/// Learner-facing choices made in onboarding (SPEC §4 Flow A, F1).
library;

/// Interface and explanation language. One setting in v1 (SPEC F1).
enum LearnerLanguage {
  ur('ur', 'اردو', isRtl: true),
  hi('hi', 'हिन्दी'),
  bn('bn', 'বাংলা'),
  en('en', 'English');

  const LearnerLanguage(this.code, this.nativeName, {this.isRtl = false});

  final String code;
  final String nativeName;
  final bool isRtl;

  static LearnerLanguage? fromCode(String? code) {
    for (final l in values) {
      if (l.code == code) return l;
    }
    return null;
  }
}

/// The learner's job. [trackId] is the job track; `other` has none and uses
/// the Survival core only.
enum Job {
  driver('driver'),
  construction('construction'),
  domestic('domestic'),
  shop('shop'),
  other(null);

  const Job(this.trackId);

  final String? trackId;

  static Job? fromName(String? name) {
    for (final j in values) {
      if (j.name == name) return j;
    }
    return null;
  }
}

/// Self-selected country. Never derived from location (SPEC §13).
enum Country {
  om,
  sa,
  ae,
  kw,
  qa,
  bh,
  notYet;

  static Country? fromName(String? name) {
    for (final c in values) {
      if (c.name == name) return c;
    }
    return null;
  }
}

const String survivalTrackId = 'survival';
