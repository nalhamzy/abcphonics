import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/access.dart';
import '../domain/day.dart';
import '../domain/learner.dart';
import '../domain/streak.dart';
import '../domain/today.dart';
import 'db/app_database.dart';
import 'seed.dart';
import 'settings.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

/// The wall clock. Overridden in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The cached `/me/entitlements` answer. Everyone is on the free tier until
/// billing and the entitlement sync land in sprint 5.
final entitlementsProvider = Provider<EntitlementSnapshot>(
  (ref) => EntitlementSnapshot.none,
);

final fullAccessProvider = Provider<bool>(
  (ref) =>
      ref.watch(entitlementsProvider).hasFullAccess(ref.watch(clockProvider)()),
);

/// The language content is shown in: the chosen one, else English.
final contentLangProvider = Provider<String>(
  (ref) => (ref.watch(settingsProvider).language ?? LearnerLanguage.en).code,
);

final streakProvider = FutureProvider<Streak>(
  (ref) => ref.watch(databaseProvider).streak(),
);

final tracksProvider = FutureProvider<List<TrackView>>(
  (ref) =>
      ref.watch(databaseProvider).listTracks(ref.watch(contentLangProvider)),
);

final lessonsProvider = FutureProvider.family<List<LessonSummary>, String>(
  (ref, trackId) => ref
      .watch(databaseProvider)
      .listLessons(trackId, ref.watch(contentLangProvider)),
);

final phrasebookProvider = FutureProvider<List<PhraseView>>(
  (ref) => ref
      .watch(databaseProvider)
      .listPhrasebook(ref.watch(contentLangProvider)),
);

final firstPhraseProvider = FutureProvider<PhraseView?>((ref) async {
  final phrases = await ref.watch(databaseProvider).loadPhrases([
    firstPhraseId,
  ], ref.watch(contentLangProvider));
  return phrases[firstPhraseId];
});

final dueReviewCountProvider = FutureProvider<int>(
  (ref) => ref
      .watch(databaseProvider)
      .dueReviewCount(Day.of(ref.watch(clockProvider)())),
);

class TodaysLessonView {
  const TodaysLessonView(this.lesson, this.lock);

  final LessonSummary lesson;
  final LessonLock lock;
}

/// Today's lesson for Home (SPEC F2), or null when everything is finished.
final todaysLessonProvider = FutureProvider<TodaysLessonView?>((ref) async {
  final jobTrack = ref.watch(settingsProvider).job?.trackId;
  final survival = await ref.watch(lessonsProvider(survivalTrackId).future);
  final job = jobTrack == null
      ? const <LessonSummary>[]
      : await ref.watch(lessonsProvider(jobTrack).future);

  LessonRef toRef(LessonSummary l) => LessonRef(
    id: l.id,
    trackId: l.trackId,
    sort: l.sort,
    isFree: l.isFree,
    completed: l.completed,
  );

  final pick = pickTodaysLesson(
    jobLessons: job.map(toRef).toList(),
    survivalLessons: survival.map(toRef).toList(),
    fullAccess: ref.watch(fullAccessProvider),
  );
  if (pick == null) return null;
  final summary = [
    ...job,
    ...survival,
  ].firstWhere((l) => l.id == pick.lesson.id);
  return TodaysLessonView(summary, pick.lock);
});

/// Call after anything that changes progress.
void refreshProgress(WidgetRef ref) {
  ref.invalidate(streakProvider);
  ref.invalidate(lessonsProvider);
  ref.invalidate(dueReviewCountProvider);
}
