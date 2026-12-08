import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yallakhaleeji/data/db/app_database.dart';
import 'package:yallakhaleeji/domain/day.dart';
import 'package:yallakhaleeji/domain/pack.dart';
import 'package:yallakhaleeji/domain/progress_event.dart';
import 'package:yallakhaleeji/domain/steps.dart';

import '../support/harness.dart';

void main() {
  late AppDatabase db;
  setUp(() async => db = await seededDatabase());
  tearDown(() => db.close());

  final monday = DateTime(2027, 5, 3, 21);

  test('content is read in the requested language', () async {
    expect((await db.listTracks('bn')).single.title, 'জরুরি কথা');
    expect((await db.listTracks('ur')).single.title, 'بنیادی جملے');

    final lesson = (await db.loadLesson('sv_01', 'hi'))!;
    expect(lesson.title, 'सलाम-दुआ');
    expect(lesson.steps, hasLength(8));
    expect(lesson.steps.first, isA<ListenIntroStep>());
    expect(lesson.phrases['ph_0001']!.pronunciation, 'अस्सलामु अलैकुम');
    expect(lesson.phrases['ph_0001']!.arabic, 'السلام عليكم');
    expect(await db.loadLesson('sv_01', 'ml'), isNull);
    expect(await db.loadLesson('nope', 'en'), isNull);
  });

  test('the phrasebook lists categorised phrases', () async {
    final phrases = await db.listPhrasebook('en');
    expect(phrases, hasLength(5));
    expect(phrases.every((p) => p.category == 'polite'), isTrue);
  });

  test(
    're-importing a newer pack replaces lessons and keeps progress',
    () async {
      await db.completeLesson(
        lessonId: 'sv_01',
        mistakePhraseIds: const {},
        avgSpeechScore: null,
        now: monday,
      );

      final json = jsonDecode(
        File('assets/seed/survival_en.json').readAsStringSync(),
      ) as Map<String, Object?>;
      json['version'] = 2;
      final lessons = json['lessons']! as List<Object?>;
      final first = lessons.first! as Map<String, Object?>;
      first['title'] = 'Hello and goodbye';
      (first['steps']! as List<Object?>).removeLast();
      lessons.add({
        ...first,
        'id': 'sv_02',
        'sort': 2,
        'title': 'Second lesson',
        'steps': [
          {
            'id': 'sv_02_s1',
            'sort': 1,
            'type': 'speak',
            'payload': {'phrase_id': 'ph_0005'},
          },
        ],
      });
      final phrases = json['phrases']! as List<Object?>;
      (phrases.first! as Map<String, Object?>)['audio'] = {
        'male_normal': 'survival/audio/ph_0001_male_normal.opus',
      };
      await db.importPack(PackContent.parse(jsonEncode(json)));

      expect(await db.installedPackVersion('survival', 'en'), 2);
      expect(await db.installedPackVersion('survival', 'bn'), 1);
      final list = await db.listLessons('survival', 'en');
      expect(list.map((l) => (l.id, l.title, l.completed)), [
        ('sv_01', 'Hello and goodbye', true),
        ('sv_02', 'Second lesson', false),
      ]);
      expect((await db.loadLesson('sv_01', 'en'))!.steps, hasLength(7));

      final ph = (await db.loadPhrases(['ph_0001'], 'en'))['ph_0001']!;
      expect(
        ph.audioPath(speed: 'normal'),
        'survival/audio/ph_0001_male_normal.opus',
      );
      expect(ph.audioPath(speed: 'slow'), isNull);

      // A later version that drops sv_02 removes it and its steps.
      json['version'] = 3;
      lessons.removeLast();
      await db.importPack(PackContent.parse(jsonEncode(json)));
      expect((await db.listLessons('survival', 'en')).map((l) => l.id), [
        'sv_01',
      ]);
      expect(await db.loadLesson('sv_02', 'en'), isNull);
    },
  );

  test(
    'completing a lesson writes progress, streak, reviews and one event',
    () async {
      await db.saveLessonSession('sv_01', 5, {'ph_0002'});
      final streak = await db.completeLesson(
        lessonId: 'sv_01',
        mistakePhraseIds: {'ph_0002', 'ph_0003'},
        avgSpeechScore: 80,
        now: monday,
      );

      expect((streak.current, streak.lastActive), (1, Day.of(monday)));
      expect((await db.listLessons('survival', 'en')).single.completed, isTrue);
      expect(await db.lessonSession('sv_01'), isNull);

      final today = Day.of(monday);
      expect(await db.dueReviewCount(today), 0);
      expect(await db.dueReviewCount(today.plus(1)), 2);

      final events = await db.unsyncedEvents();
      expect(events.single.type, ProgressEventType.lessonCompleted.wire);
      expect(jsonDecode(events.single.payload), {
        'lesson_id': 'sv_01',
        'avg_score': 80,
      });
      expect(events.single.id, matches(RegExp(r'^[0-9a-f-]{36}$')));
    },
  );

  test(
    'repeating a lesson keeps the first completion and the best score',
    () async {
      Future<void> complete(int? score, DateTime at) => db.completeLesson(
        lessonId: 'sv_01',
        mistakePhraseIds: const {},
        avgSpeechScore: score,
        now: at,
      );

      await complete(80, monday);
      await complete(60, monday.add(const Duration(days: 1)));
      await complete(null, monday.add(const Duration(days: 2)));

      final row = await db.select(db.lessonProgress).getSingle();
      expect((row.completedAt, row.bestScore, row.attempts), (monday, 80, 3));
      expect((await db.streak()).current, 3);
      expect(await db.unsyncedEvents(), hasLength(3));
    },
  );

  test('a lesson session survives until the lesson is finished', () async {
    expect(await db.lessonSession('sv_01'), isNull);
    await db.saveLessonSession('sv_01', 3, {'ph_0004'});
    await db.saveLessonSession('sv_01', 4, {'ph_0004', 'ph_0001'});
    final session = (await db.lessonSession('sv_01'))!;
    expect(session.stepIndex, 4);
    expect(session.mistakes, {'ph_0004', 'ph_0001'});
  });

  test('event ids are unique UUID v4 values', () {
    final ids = {for (var i = 0; i < 500; i++) newEventId()};
    expect(ids, hasLength(500));
    expect(
      ids.every(
        (id) => RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(id),
      ),
      isTrue,
    );
  });
}
