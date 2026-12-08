import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yallakhaleeji/domain/learner.dart';
import 'package:yallakhaleeji/domain/pack.dart';
import 'package:yallakhaleeji/domain/steps.dart';

Map<String, Object?> seedJson(String lang) =>
    jsonDecode(File('assets/seed/survival_$lang.json').readAsStringSync())
        as Map<String, Object?>;

void main() {
  test('every bundled seed pack parses and covers all 7 step types', () {
    for (final language in LearnerLanguage.values) {
      final pack = PackContent.parse(jsonEncode(seedJson(language.code)));
      expect(pack.lang, language.code);
      expect(pack.track.id, survivalTrackId);
      final types = {
        for (final l in pack.lessons)
          for (final s in l.steps) s.step.type,
      };
      expect(types, {
        'listen_intro',
        'listen_choose_meaning',
        'listen_choose_reply',
        'speak',
        'build_phrase',
        'roleplay',
        'culture_tip',
      }, reason: language.code);
    }
  });

  test('seed packs agree on everything that is not translated', () {
    Object? shape(Map<String, Object?> pack) => {
      'phrases': [
        for (final p in pack['phrases']! as List<Object?>)
          {
            'id': (p! as Map)['id'],
            'arabic': (p as Map)['arabic'],
            'latin': p['latin'],
          },
      ],
      'steps': [
        for (final l in pack['lessons']! as List<Object?>) (l! as Map)['steps'],
      ],
    };
    final en = shape(seedJson('en'));
    for (final lang in ['ur', 'hi', 'bn']) {
      expect(shape(seedJson(lang)), en, reason: lang);
    }
  });

  test('pronunciation spellings never contain Arabic script outside Urdu', () {
    // SPEC §9: the pronunciation field is in the learner's script.
    final arabicBlock = RegExp(r'[؀-ۿ]');
    for (final lang in ['en', 'hi', 'bn']) {
      for (final p in PackContent.parse(jsonEncode(seedJson(lang))).phrases) {
        expect(
          arabicBlock.hasMatch(p.pronunciation),
          isFalse,
          reason: '$lang ${p.id}',
        );
      }
    }
  });

  group('rejects broken packs at import', () {
    late Map<String, Object?> pack;
    setUp(() => pack = seedJson('en'));

    Map<String, Object?> step(int i) =>
        (((pack['lessons']! as List<Object?>).first!
                    as Map<String, Object?>)['steps']!
                as List<Object?>)[i]!
            as Map<String, Object?>;

    void expectRejected(String because) => expect(
      () => PackContent.parse(jsonEncode(pack)),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(because),
        ),
      ),
    );

    test('unsupported format', () {
      pack['format'] = 2;
      expectRejected('unsupported pack format');
    });

    test('unknown step type', () {
      step(0)['type'] = 'dictation';
      expectRejected('unknown type');
    });

    test('a step that refers to a phrase missing from the pack', () {
      step(2)['payload'] = {'phrase_id': 'ph_9999'};
      expectRejected('not in the pack');
    });

    test('a malformed payload', () {
      step(1)['payload'] = {'phrase_id': 'ph_0003'};
      expectRejected('distractor_ids');
    });

    test('a roleplay with no line for the learner', () {
      step(7)['payload'] = {
        'lines': [
          {'speaker': 'other', 'phrase_id': 'ph_0001'},
        ],
      };
      expectRejected('no line for the learner');
    });

    test('a lesson without steps', () {
      ((pack['lessons']! as List<Object?>).first!
              as Map<String, Object?>)['steps'] =
          <Object?>[];
      expectRejected('has no steps');
    });
  });

  test('a step lists every phrase it needs', () {
    final step = LessonStep.parse(
      id: 's',
      type: 'listen_choose_reply',
      payload: {
        'prompt_phrase_id': 'a',
        'reply_phrase_id': 'b',
        'distractor_ids': ['c', 'd'],
      },
    );
    expect(step.phraseIds, ['a', 'b', 'c', 'd']);
  });
}
