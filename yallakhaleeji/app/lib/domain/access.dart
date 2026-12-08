/// Who can open what (SPEC §10). The server decides access; the app only
/// mirrors that decision from its cached copy of `/me/entitlements` so that
/// lessons keep working offline.
library;

enum EntitlementKind {
  lifetime('lifetime'),
  weekPass('week_pass'),
  orgSeat('org_seat');

  const EntitlementKind(this.wire);

  final String wire;

  static EntitlementKind? fromWire(String? wire) {
    for (final k in values) {
      if (k.wire == wire) return k;
    }
    return null;
  }
}

class Entitlement {
  const Entitlement({required this.kind, this.startsAt, this.endsAt});

  final EntitlementKind kind;
  final DateTime? startsAt;
  final DateTime? endsAt;

  bool isActive(DateTime now) {
    final starts = startsAt;
    final ends = endsAt;
    if (starts != null && now.isBefore(starts)) return false;
    return switch (kind) {
      EntitlementKind.lifetime => true,
      // A pass or seat without an end date is malformed: treat it as expired.
      EntitlementKind.weekPass ||
      EntitlementKind.orgSeat => ends != null && now.isBefore(ends),
    };
  }
}

/// The app's last known answer from `/me/entitlements`.
class EntitlementSnapshot {
  const EntitlementSnapshot({this.entitlements = const [], this.fetchedAt});

  static const EntitlementSnapshot none = EntitlementSnapshot();

  /// Refresh from the server once the snapshot is older than this (SPEC §10).
  static const Duration maxAge = Duration(hours: 24);

  final List<Entitlement> entitlements;
  final DateTime? fetchedAt;

  bool needsRefresh(DateTime now) {
    final fetched = fetchedAt;
    return fetched == null || now.difference(fetched) >= maxAge;
  }

  /// Full access holds until each entitlement's own end date, even if the
  /// snapshot is stale: a paying user who stays offline is never locked out.
  /// (Open question for product, see docs/spec-review.md: the spec does not
  /// say what happens after 24 hours offline.)
  bool hasFullAccess(DateTime now) => entitlements.any((e) => e.isActive(now));
}

enum LessonLock {
  /// Can be opened now.
  open,

  /// The previous lesson in the track is not finished yet.
  previousLesson,

  /// Needs the lifetime unlock, a week pass or a business seat.
  paywall,
}

/// [isFree] comes from content (`lessons.is_free`): the first 8 Survival
/// lessons and lesson 1 of each job track.
LessonLock lessonLock({
  required bool isFree,
  required bool previousCompleted,
  required bool fullAccess,
}) {
  if (!isFree && !fullAccess) return LessonLock.paywall;
  if (!previousCompleted) return LessonLock.previousLesson;
  return LessonLock.open;
}
