/// Picks "Today's lesson" for Home (SPEC F2): the next unfinished lesson in
/// the learner's job track, with a Survival core lesson mixed in every third
/// time.
///
/// Interpretations (flagged in docs/spec-review.md):
///  * "every third day" is counted in completed lessons, so the choice is
///    stable within a day and does not depend on the clock.
///  * A free learner is offered an open lesson from the other track before
///    being shown a paywalled one.
library;

import 'access.dart';

class LessonRef {
  const LessonRef({
    required this.id,
    required this.trackId,
    required this.sort,
    required this.isFree,
    required this.completed,
  });

  final String id;
  final String trackId;
  final int sort;
  final bool isFree;
  final bool completed;
}

class TodaysLesson {
  const TodaysLesson(this.lesson, this.lock);

  final LessonRef lesson;
  final LessonLock lock;
}

/// [jobLessons] and [survivalLessons] are each one track's lessons. Returns
/// null when every lesson is finished.
TodaysLesson? pickTodaysLesson({
  required List<LessonRef> jobLessons,
  required List<LessonRef> survivalLessons,
  required bool fullAccess,
}) {
  LessonRef? nextIn(List<LessonRef> lessons) {
    final sorted = [...lessons]..sort((a, b) => a.sort.compareTo(b.sort));
    for (final l in sorted) {
      if (!l.completed) return l;
    }
    return null;
  }

  final completedCount =
      jobLessons.where((l) => l.completed).length +
      survivalLessons.where((l) => l.completed).length;
  final survivalTurn = (completedCount + 1) % 3 == 0;

  final nextJob = nextIn(jobLessons);
  final nextSurvival = nextIn(survivalLessons);
  final ordered = survivalTurn
      ? [nextSurvival, nextJob]
      : [nextJob, nextSurvival];
  final candidates = ordered.whereType<LessonRef>().toList();
  if (candidates.isEmpty) return null;

  // "Next unfinished" means every earlier lesson in the track is done.
  LessonLock lockOf(LessonRef l) => lessonLock(
    isFree: l.isFree,
    previousCompleted: true,
    fullAccess: fullAccess,
  );

  for (final c in candidates) {
    if (lockOf(c) == LessonLock.open) return TodaysLesson(c, LessonLock.open);
  }
  return TodaysLesson(candidates.first, lockOf(candidates.first));
}
