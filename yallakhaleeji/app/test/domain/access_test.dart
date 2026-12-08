import 'package:flutter_test/flutter_test.dart';
import 'package:yallakhaleeji/domain/access.dart';
import 'package:yallakhaleeji/domain/today.dart';

void main() {
  final now = DateTime.utc(2027, 5, 3, 12);

  EntitlementSnapshot snap(List<Entitlement> e, {DateTime? fetchedAt}) =>
      EntitlementSnapshot(entitlements: e, fetchedAt: fetchedAt ?? now);

  group('full access (SPEC §10)', () {
    test('no entitlements is the free tier', () {
      expect(EntitlementSnapshot.none.hasFullAccess(now), isFalse);
    });

    test('lifetime never expires', () {
      const lifetime = Entitlement(kind: EntitlementKind.lifetime);
      expect(snap([lifetime]).hasFullAccess(now), isTrue);
      expect(
        snap([lifetime]).hasFullAccess(now.add(const Duration(days: 9999))),
        isTrue,
      );
    });

    test('a week pass ends at ends_at', () {
      final pass = Entitlement(
        kind: EntitlementKind.weekPass,
        endsAt: now.add(const Duration(days: 7)),
      );
      expect(snap([pass]).hasFullAccess(now), isTrue);
      expect(
        snap([pass]).hasFullAccess(now.add(const Duration(days: 7))),
        isFalse,
      );
    });

    test('a business seat is valid only inside its batch dates', () {
      final seat = Entitlement(
        kind: EntitlementKind.orgSeat,
        startsAt: now.add(const Duration(days: 1)),
        endsAt: now.add(const Duration(days: 30)),
      );
      expect(snap([seat]).hasFullAccess(now), isFalse);
      expect(
        snap([seat]).hasFullAccess(now.add(const Duration(days: 2))),
        isTrue,
      );
      expect(
        snap([seat]).hasFullAccess(now.add(const Duration(days: 31))),
        isFalse,
      );
    });

    test('a pass or seat without an end date grants nothing', () {
      expect(
        snap([const Entitlement(kind: EntitlementKind.weekPass)])
            .hasFullAccess(now),
        isFalse,
      );
    });

    test('the snapshot asks for a refresh after 24 hours but still grants', () {
      final s = snap([const Entitlement(kind: EntitlementKind.lifetime)]);
      expect(s.needsRefresh(now.add(const Duration(hours: 23))), isFalse);
      expect(s.needsRefresh(now.add(const Duration(hours: 24))), isTrue);
      expect(s.hasFullAccess(now.add(const Duration(days: 3))), isTrue);
      expect(EntitlementSnapshot.none.needsRefresh(now), isTrue);
    });

    test('wire names match the server', () {
      expect(EntitlementKind.fromWire('week_pass'), EntitlementKind.weekPass);
      expect(EntitlementKind.fromWire('org_seat'), EntitlementKind.orgSeat);
      expect(EntitlementKind.fromWire('nope'), isNull);
    });
  });

  group('lesson locks', () {
    test(
      'a paid lesson is paywalled for free users, whatever their progress',
      () {
        expect(
          lessonLock(isFree: false, previousCompleted: true, fullAccess: false),
          LessonLock.paywall,
        );
        expect(
          lessonLock(
            isFree: false,
            previousCompleted: false,
            fullAccess: false,
          ),
          LessonLock.paywall,
        );
      },
    );

    test('lessons open in order', () {
      expect(
        lessonLock(isFree: true, previousCompleted: false, fullAccess: false),
        LessonLock.previousLesson,
      );
      expect(
        lessonLock(isFree: false, previousCompleted: false, fullAccess: true),
        LessonLock.previousLesson,
      );
      expect(
        lessonLock(isFree: false, previousCompleted: true, fullAccess: true),
        LessonLock.open,
      );
    });
  });

  group("today's lesson (SPEC F2)", () {
    List<LessonRef> track(String id, int count, {int done = 0, int free = 0}) =>
        [
          for (var i = 1; i <= count; i++)
            LessonRef(
              id: '${id}_$i',
              trackId: id,
              sort: i,
              isFree: i <= free,
              completed: i <= done,
            ),
        ];

    String? pick(
      List<LessonRef> job,
      List<LessonRef> survival, {
      bool full = true,
    }) => pickTodaysLesson(
      jobLessons: job,
      survivalLessons: survival,
      fullAccess: full,
    )?.lesson.id;

    test('starts with the job track', () {
      expect(pick(track('driver', 10), track('survival', 20)), 'driver_1');
    });

    test('every third lesson comes from Survival', () {
      final picks = <String?>[];
      var jobDone = 0;
      var survivalDone = 0;
      for (var i = 0; i < 6; i++) {
        final id = pick(
          track('driver', 10, done: jobDone),
          track('survival', 20, done: survivalDone),
        );
        picks.add(id);
        id!.startsWith('driver') ? jobDone++ : survivalDone++;
      }
      expect(picks, [
        'driver_1',
        'driver_2',
        'survival_1',
        'driver_3',
        'driver_4',
        'survival_2',
      ]);
    });

    test('"Other" has no job track and uses Survival only', () {
      expect(pick(const [], track('survival', 20, done: 3)), 'survival_4');
    });

    test('falls back to the other track when one is finished', () {
      expect(
        pick(track('driver', 2, done: 2), track('survival', 20)),
        'survival_1',
      );
      expect(
        pick(track('driver', 10, done: 2), track('survival', 1, done: 1)),
        'driver_3',
      );
    });

    test('returns null when everything is finished', () {
      expect(
        pick(track('driver', 2, done: 2), track('survival', 2, done: 2)),
        isNull,
      );
    });

    test('a free learner is offered an open lesson before a paywalled one', () {
      final job = track('driver', 10, done: 1, free: 1);
      final survival = track('survival', 20, free: 8);
      final today = pickTodaysLesson(
        jobLessons: job,
        survivalLessons: survival,
        fullAccess: false,
      )!;
      expect(today.lesson.id, 'survival_1');
      expect(today.lock, LessonLock.open);
    });

    test('with nothing free left, the paywalled lesson is shown locked', () {
      final today = pickTodaysLesson(
        jobLessons: track('driver', 10, done: 1, free: 1),
        survivalLessons: track('survival', 20, done: 8, free: 8),
        fullAccess: false,
      )!;
      expect(today.lock, LessonLock.paywall);
    });
  });
}
