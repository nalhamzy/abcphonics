/// The on-device database (SPEC §6, §7). Content tables mirror the published
/// Postgres content tables and are filled only by importing packs. Progress
/// tables are written here first and synced later, so nothing is lost offline.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/day.dart';
import '../../domain/pack.dart';
import '../../domain/progress_event.dart';
import '../../domain/review.dart';
import '../../domain/steps.dart';
import '../../domain/streak.dart';

part 'app_database.g.dart';

// ---- Content (read-only mirror, filled from packs) -------------------------

@DataClassName('TrackRow')
class Tracks extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text()();
  TextColumn get icon => text().nullable()();
  IntColumn get sort => integer()();
  BoolColumn get isFree => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('TrackI18nRow')
class TrackI18n extends Table {
  TextColumn get trackId => text()();
  TextColumn get lang => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {trackId, lang};
}

@DataClassName('LessonRow')
class Lessons extends Table {
  TextColumn get id => text()();
  TextColumn get trackId => text()();
  IntColumn get sort => integer()();
  TextColumn get sceneImage => text().nullable()();
  BoolColumn get isFree => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LessonI18nRow')
class LessonI18n extends Table {
  TextColumn get lessonId => text()();
  TextColumn get lang => text()();
  TextColumn get title => text()();
  TextColumn get situation => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {lessonId, lang};
}

@DataClassName('PhraseRow')
class Phrases extends Table {
  TextColumn get id => text()();
  TextColumn get arabic => text()();
  TextColumn get latin => text()();
  TextColumn get genderForm => text().nullable()();
  TextColumn get category => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PhraseI18nRow')
class PhraseI18n extends Table {
  TextColumn get phraseId => text()();
  TextColumn get lang => text()();
  TextColumn get translation => text()();
  TextColumn get pronunciation => text()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {phraseId, lang};
}

/// One recording of a phrase. [path] is relative to the packs directory.
@DataClassName('AudioFileRow')
class AudioFiles extends Table {
  TextColumn get phraseId => text()();
  TextColumn get voice => text()();
  TextColumn get speed => text()();
  TextColumn get path => text()();

  @override
  Set<Column<Object>> get primaryKey => {phraseId, voice, speed};
}

@DataClassName('StepRow')
class Steps extends Table {
  TextColumn get id => text()();
  TextColumn get lessonId => text()();
  IntColumn get sort => integer()();
  TextColumn get type => text()();
  TextColumn get payload => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('InstalledPackRow')
class InstalledPacks extends Table {
  TextColumn get trackId => text()();
  TextColumn get lang => text()();
  IntColumn get version => integer()();

  @override
  Set<Column<Object>> get primaryKey => {trackId, lang};
}

// ---- Progress (written locally first, then synced) -------------------------

/// The sync outbox. Rows are never updated except to stamp [syncedAt].
@DataClassName('ProgressEventRow')
class ProgressEvents extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get payload => text()();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LessonProgressRow')
class LessonProgress extends Table {
  TextColumn get lessonId => text()();
  DateTimeColumn get completedAt => dateTime()();
  IntColumn get bestScore => integer().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {lessonId};
}

@DataClassName('ReviewItemRow')
class ReviewItems extends Table {
  TextColumn get phraseId => text()();
  IntColumn get dueDay => integer()();
  IntColumn get intervalDays => integer()();
  RealColumn get ease => real().withDefault(const Constant(2.5))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {phraseId};
}

/// A single row (id 0).
@DataClassName('StreakRow')
class Streaks extends Table {
  IntColumn get id => integer()();
  IntColumn get current => integer()();
  IntColumn get longest => integer()();
  IntColumn get freezes => integer()();
  IntColumn get lastActiveDay => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Where the learner is inside an unfinished lesson, so it resumes at the
/// same step after the app is killed (SPEC F3).
@DataClassName('LessonSessionRow')
class LessonSessions extends Table {
  TextColumn get lessonId => text()();
  IntColumn get stepIndex => integer()();
  TextColumn get mistakes => text().withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {lessonId};
}

// ---- Read models -----------------------------------------------------------

class TrackView {
  const TrackView({
    required this.id,
    required this.icon,
    required this.isFree,
    required this.title,
    required this.description,
  });

  final String id;
  final String? icon;
  final bool isFree;
  final String title;
  final String? description;
}

class LessonSummary {
  const LessonSummary({
    required this.id,
    required this.trackId,
    required this.sort,
    required this.isFree,
    required this.title,
    required this.completed,
  });

  final String id;
  final String trackId;
  final int sort;
  final bool isFree;
  final String title;
  final bool completed;
}

class PhraseView {
  const PhraseView({
    required this.id,
    required this.arabic,
    required this.latin,
    required this.category,
    required this.translation,
    required this.pronunciation,
    required this.note,
    required this.audio,
  });

  final String id;
  final String arabic;
  final String latin;
  final String? category;
  final String translation;
  final String pronunciation;
  final String? note;

  /// `"{voice}_{speed}"` → path relative to the packs directory.
  final Map<String, String> audio;

  /// A recording at [speed] (`normal` or `slow`), preferring [voice].
  String? audioPath({required String speed, String voice = 'male'}) =>
      audio['${voice}_$speed'] ??
      audio.entries
          .where((e) => e.key.endsWith('_$speed'))
          .map((e) => e.value)
          .firstOrNull;
}

class LessonContent {
  const LessonContent({
    required this.id,
    required this.trackId,
    required this.title,
    required this.situation,
    required this.steps,
    required this.phrases,
  });

  final String id;
  final String trackId;
  final String title;
  final String? situation;
  final List<LessonStep> steps;
  final Map<String, PhraseView> phrases;
}

class LessonSession {
  const LessonSession({required this.stepIndex, required this.mistakes});

  final int stepIndex;
  final Set<String> mistakes;
}

// ---- Database --------------------------------------------------------------

@DriftDatabase(
  tables: [
    Tracks,
    TrackI18n,
    Lessons,
    LessonI18n,
    Phrases,
    PhraseI18n,
    AudioFiles,
    Steps,
    InstalledPacks,
    ProgressEvents,
    LessonProgress,
    ReviewItems,
    Streaks,
    LessonSessions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens the on-disk database in the app's private storage.
  factory AppDatabase.open() => AppDatabase(
    LazyDatabase(() async {
      final dir = await getApplicationSupportDirectory();
      return NativeDatabase.createInBackground(
        File(p.join(dir.path, 'yalla.sqlite')),
      );
    }),
  );

  @override
  int get schemaVersion => 1;

  // -- Packs --

  Future<int?> installedPackVersion(String trackId, String lang) async {
    final row =
        await (select(installedPacks)
              ..where((t) => t.trackId.equals(trackId) & t.lang.equals(lang)))
            .getSingleOrNull();
    return row?.version;
  }

  /// Imports one pack, replacing any earlier version of the same track and
  /// language. Phrases are shared between packs, so they are only upserted.
  Future<void> importPack(PackContent pack) => transaction(() async {
    final track = pack.track;
    await into(tracks).insertOnConflictUpdate(
      TrackRow(
        id: track.id,
        slug: track.slug,
        icon: track.icon,
        sort: track.sort,
        isFree: track.isFree,
      ),
    );
    await into(trackI18n).insertOnConflictUpdate(
      TrackI18nRow(
        trackId: track.id,
        lang: pack.lang,
        title: track.title,
        description: track.description,
      ),
    );

    for (final ph in pack.phrases) {
      await into(phrases).insertOnConflictUpdate(
        PhraseRow(
          id: ph.id,
          arabic: ph.arabic,
          latin: ph.latin,
          genderForm: ph.genderForm,
          category: ph.category,
        ),
      );
      await into(phraseI18n).insertOnConflictUpdate(
        PhraseI18nRow(
          phraseId: ph.id,
          lang: pack.lang,
          translation: ph.translation,
          pronunciation: ph.pronunciation,
          note: ph.note,
        ),
      );
      await (delete(audioFiles)..where((a) => a.phraseId.equals(ph.id))).go();
      for (final MapEntry(:key, :value) in ph.audio.entries) {
        final [voice, speed] = key.split('_');
        await into(audioFiles).insert(
          AudioFileRow(
            phraseId: ph.id,
            voice: voice,
            speed: speed,
            path: value,
          ),
        );
      }
    }

    // Lessons that left the track in this version disappear with it.
    final keep = [for (final l in pack.lessons) l.id];
    final stale =
        await (select(lessons)
              ..where((l) => l.trackId.equals(track.id) & l.id.isNotIn(keep)))
            .map((l) => l.id)
            .get();
    await (delete(
      steps,
    )..where((s) => s.lessonId.isIn([...keep, ...stale]))).go();
    await (delete(lessonI18n)..where((l) => l.lessonId.isIn(stale))).go();
    await (delete(lessons)..where((l) => l.id.isIn(stale))).go();

    for (final lesson in pack.lessons) {
      await into(lessons).insertOnConflictUpdate(
        LessonRow(
          id: lesson.id,
          trackId: track.id,
          sort: lesson.sort,
          sceneImage: lesson.sceneImage,
          isFree: lesson.isFree,
        ),
      );
      await into(lessonI18n).insertOnConflictUpdate(
        LessonI18nRow(
          lessonId: lesson.id,
          lang: pack.lang,
          title: lesson.title,
          situation: lesson.situation,
        ),
      );
      for (final s in lesson.steps) {
        await into(steps).insert(
          StepRow(
            id: s.step.id,
            lessonId: lesson.id,
            sort: s.sort,
            type: s.step.type,
            payload: s.payloadJson,
          ),
        );
      }
    }

    await into(installedPacks).insertOnConflictUpdate(
      InstalledPackRow(
        trackId: track.id,
        lang: pack.lang,
        version: pack.version,
      ),
    );
  });

  // -- Content reads --

  Future<List<TrackView>> listTracks(String lang) async {
    final query = select(tracks).join([
      innerJoin(
        trackI18n,
        trackI18n.trackId.equalsExp(tracks.id) & trackI18n.lang.equals(lang),
      ),
    ])..orderBy([OrderingTerm.asc(tracks.sort)]);
    return [
      for (final row in await query.get())
        TrackView(
          id: row.readTable(tracks).id,
          icon: row.readTable(tracks).icon,
          isFree: row.readTable(tracks).isFree,
          title: row.readTable(trackI18n).title,
          description: row.readTable(trackI18n).description,
        ),
    ];
  }

  Future<List<LessonSummary>> listLessons(String trackId, String lang) async {
    final query =
        select(lessons).join([
            innerJoin(
              lessonI18n,
              lessonI18n.lessonId.equalsExp(lessons.id) &
                  lessonI18n.lang.equals(lang),
            ),
            leftOuterJoin(
              lessonProgress,
              lessonProgress.lessonId.equalsExp(lessons.id),
            ),
          ])
          ..where(lessons.trackId.equals(trackId))
          ..orderBy([OrderingTerm.asc(lessons.sort)]);
    return [
      for (final row in await query.get())
        LessonSummary(
          id: row.readTable(lessons).id,
          trackId: trackId,
          sort: row.readTable(lessons).sort,
          isFree: row.readTable(lessons).isFree,
          title: row.readTable(lessonI18n).title,
          completed: row.readTableOrNull(lessonProgress) != null,
        ),
    ];
  }

  Future<Map<String, PhraseView>> loadPhrases(
    Iterable<String> ids,
    String lang,
  ) async {
    final wanted = ids.toSet().toList();
    final query = select(phrases).join([
      innerJoin(
        phraseI18n,
        phraseI18n.phraseId.equalsExp(phrases.id) &
            phraseI18n.lang.equals(lang),
      ),
    ])..where(phrases.id.isIn(wanted));
    final audio = await (select(
      audioFiles,
    )..where((a) => a.phraseId.isIn(wanted))).get();
    return {
      for (final row in await query.get())
        row.readTable(phrases).id: _phraseView(
          row.readTable(phrases),
          row.readTable(phraseI18n),
          audio,
        ),
    };
  }

  /// Phrases that belong to a phrasebook category (SPEC F7), ordered by
  /// category. Full-text search replaces the in-memory filter in sprint 4.
  Future<List<PhraseView>> listPhrasebook(String lang) async {
    final query =
        select(phrases).join([
            innerJoin(
              phraseI18n,
              phraseI18n.phraseId.equalsExp(phrases.id) &
                  phraseI18n.lang.equals(lang),
            ),
          ])
          ..where(phrases.category.isNotNull())
          ..orderBy([
            OrderingTerm.asc(phrases.category),
            OrderingTerm.asc(phrases.id),
          ]);
    final audio = await select(audioFiles).get();
    return [
      for (final row in await query.get())
        _phraseView(row.readTable(phrases), row.readTable(phraseI18n), audio),
    ];
  }

  PhraseView _phraseView(
    PhraseRow phrase,
    PhraseI18nRow i18n,
    List<AudioFileRow> audio,
  ) => PhraseView(
    id: phrase.id,
    arabic: phrase.arabic,
    latin: phrase.latin,
    category: phrase.category,
    translation: i18n.translation,
    pronunciation: i18n.pronunciation,
    note: i18n.note,
    audio: {
      for (final a in audio)
        if (a.phraseId == phrase.id) '${a.voice}_${a.speed}': a.path,
    },
  );

  Future<LessonContent?> loadLesson(String lessonId, String lang) async {
    final lesson = await (select(
      lessons,
    )..where((l) => l.id.equals(lessonId))).getSingleOrNull();
    final i18n =
        await (select(lessonI18n)
              ..where((l) => l.lessonId.equals(lessonId) & l.lang.equals(lang)))
            .getSingleOrNull();
    if (lesson == null || i18n == null) return null;

    final stepRows =
        await (select(steps)
              ..where((s) => s.lessonId.equals(lessonId))
              ..orderBy([(s) => OrderingTerm.asc(s.sort)]))
            .get();
    final parsed = [
      for (final s in stepRows)
        LessonStep.parse(
          id: s.id,
          type: s.type,
          payload: jsonDecode(s.payload) as Map<String, Object?>,
        ),
    ];
    return LessonContent(
      id: lessonId,
      trackId: lesson.trackId,
      title: i18n.title,
      situation: i18n.situation,
      steps: parsed,
      phrases: await loadPhrases(parsed.expand((s) => s.phraseIds), lang),
    );
  }

  // -- Lesson sessions (resume) --

  Future<LessonSession?> lessonSession(String lessonId) async {
    final row = await (select(
      lessonSessions,
    )..where((s) => s.lessonId.equals(lessonId))).getSingleOrNull();
    if (row == null) return null;
    return LessonSession(
      stepIndex: row.stepIndex,
      mistakes: {...(jsonDecode(row.mistakes) as List<Object?>).cast<String>()},
    );
  }

  Future<void> saveLessonSession(
    String lessonId,
    int stepIndex,
    Set<String> mistakes,
  ) => into(lessonSessions).insertOnConflictUpdate(
    LessonSessionRow(
      lessonId: lessonId,
      stepIndex: stepIndex,
      mistakes: jsonEncode(mistakes.toList()),
    ),
  );

  Future<void> clearLessonSession(String lessonId) =>
      (delete(lessonSessions)..where((s) => s.lessonId.equals(lessonId))).go();

  // -- Progress --

  Future<void> recordEvent(ProgressEvent event) => into(progressEvents).insert(
    ProgressEventRow(
      id: event.id,
      type: event.type.wire,
      payload: jsonEncode(event.payload),
      occurredAt: event.occurredAt,
    ),
  );

  Future<List<ProgressEventRow>> unsyncedEvents() =>
      (select(progressEvents)
            ..where((e) => e.syncedAt.isNull())
            ..orderBy([(e) => OrderingTerm.asc(e.occurredAt)]))
          .get();

  /// Saves a finished lesson in one transaction: the sync event, the lesson's
  /// progress row, the streak, and a review item for every phrase the learner
  /// got wrong (SPEC §4 Flow B, F3). Returns the updated streak.
  Future<Streak> completeLesson({
    required String lessonId,
    required Set<String> mistakePhraseIds,
    required int? avgSpeechScore,
    required DateTime now,
  }) => transaction(() async {
    await recordEvent(
      ProgressEvent.lessonCompleted(
        lessonId: lessonId,
        avgSpeechScore: avgSpeechScore,
        at: now,
      ),
    );

    final previous = await (select(
      lessonProgress,
    )..where((l) => l.lessonId.equals(lessonId))).getSingleOrNull();
    final best = [
      previous?.bestScore,
      avgSpeechScore,
    ].whereType<int>().fold<int?>(null, (a, b) => a == null || b > a ? b : a);
    await into(lessonProgress).insertOnConflictUpdate(
      LessonProgressRow(
        lessonId: lessonId,
        completedAt: previous?.completedAt ?? now,
        bestScore: best,
        attempts: (previous?.attempts ?? 0) + 1,
      ),
    );

    final today = Day.of(now);
    for (final phraseId in mistakePhraseIds) {
      final item = ReviewItem.fromMistake(phraseId, today);
      final existing = await (select(
        reviewItems,
      )..where((r) => r.phraseId.equals(phraseId))).getSingleOrNull();
      await into(reviewItems).insertOnConflictUpdate(
        ReviewItemRow(
          phraseId: phraseId,
          dueDay: item.due.epochDay,
          intervalDays: item.intervalDays,
          ease: existing?.ease ?? 2.5,
          lapses: (existing?.lapses ?? 0) + 1,
        ),
      );
    }

    final updated = (await streak()).recordActivity(today);
    await into(streaks).insertOnConflictUpdate(
      StreakRow(
        id: 0,
        current: updated.current,
        longest: updated.longest,
        freezes: updated.freezes,
        lastActiveDay: updated.lastActive?.epochDay,
      ),
    );
    await clearLessonSession(lessonId);
    return updated;
  });

  Future<Streak> streak() async {
    final row = await (select(
      streaks,
    )..where((s) => s.id.equals(0))).getSingleOrNull();
    if (row == null) return const Streak();
    final last = row.lastActiveDay;
    return Streak(
      current: row.current,
      longest: row.longest,
      freezes: row.freezes,
      lastActive: last == null ? null : Day(last),
    );
  }

  Future<int> dueReviewCount(Day today) async {
    final count = reviewItems.phraseId.count();
    final query = selectOnly(reviewItems)
      ..addColumns([count])
      ..where(reviewItems.dueDay.isSmallerOrEqualValue(today.epochDay));
    return (await query.map((row) => row.read(count)).getSingle()) ?? 0;
  }
}
