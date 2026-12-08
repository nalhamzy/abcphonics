/// The `content.json` of a lesson pack (SPEC §6 "Pack format"): one track in
/// one learner language. The spec names the file but not its shape; this is
/// the shape the app imports. Bump [packFormat] on any breaking change.
///
/// {
///   "format": 1, "lang": "bn", "version": 3,
///   "track":   {"id", "slug", "icon", "sort", "is_free", "title", "description"},
///   "phrases": [{"id", "arabic", "latin", "gender_form", "category", "tags",
///                "translation", "pronunciation", "note",
///                "audio": {"male_normal": "audio/ph_0001_male_normal.opus", …}}],
///   "lessons": [{"id", "sort", "is_free", "scene_image", "title", "situation",
///                "steps": [{"id", "sort", "type", "payload"}]}]
/// }
library;

import 'dart:convert';

import 'steps.dart';

const int packFormat = 1;

class PackTrack {
  const PackTrack({
    required this.id,
    required this.slug,
    required this.icon,
    required this.sort,
    required this.isFree,
    required this.title,
    required this.description,
  });

  final String id;
  final String slug;
  final String? icon;
  final int sort;
  final bool isFree;
  final String title;
  final String? description;
}

class PackPhrase {
  const PackPhrase({
    required this.id,
    required this.arabic,
    required this.latin,
    required this.genderForm,
    required this.category,
    required this.tags,
    required this.translation,
    required this.pronunciation,
    required this.note,
    required this.audio,
  });

  final String id;
  final String arabic;
  final String latin;
  final String? genderForm;
  final String? category;
  final List<String> tags;
  final String translation;
  final String pronunciation;
  final String? note;

  /// `"{voice}_{speed}"` → path inside the pack, e.g. `male_slow`.
  final Map<String, String> audio;
}

class PackStep {
  const PackStep({
    required this.sort,
    required this.step,
    required this.payloadJson,
  });

  final int sort;
  final LessonStep step;
  final String payloadJson;
}

class PackLesson {
  const PackLesson({
    required this.id,
    required this.sort,
    required this.isFree,
    required this.sceneImage,
    required this.title,
    required this.situation,
    required this.steps,
  });

  final String id;
  final int sort;
  final bool isFree;
  final String? sceneImage;
  final String title;
  final String? situation;
  final List<PackStep> steps;
}

class PackContent {
  const PackContent({
    required this.lang,
    required this.version,
    required this.track,
    required this.phrases,
    required this.lessons,
  });

  final String lang;
  final int version;
  final PackTrack track;
  final List<PackPhrase> phrases;
  final List<PackLesson> lessons;

  /// Parses and validates a pack. Throws [FormatException] if the format is
  /// unsupported, a field is missing, or a step refers to a phrase that is
  /// not in the pack.
  factory PackContent.parse(String json) {
    final root = _obj(jsonDecode(json), 'pack');
    final format = root['format'];
    if (format != packFormat) {
      throw FormatException('unsupported pack format: $format');
    }
    final trackJson = _obj(root['track'], 'track');
    final phrases = [
      for (final p in _list(root['phrases'], 'phrases'))
        _phrase(_obj(p, 'phrase')),
    ];
    final phraseIds = {for (final p in phrases) p.id};
    final lessons = [
      for (final l in _list(root['lessons'], 'lessons'))
        _lesson(_obj(l, 'lesson'), phraseIds),
    ];
    return PackContent(
      lang: _req<String>(root, 'lang'),
      version: _req<int>(root, 'version'),
      track: PackTrack(
        id: _req<String>(trackJson, 'id'),
        slug: _req<String>(trackJson, 'slug'),
        icon: trackJson['icon'] as String?,
        sort: _req<int>(trackJson, 'sort'),
        isFree: _req<bool>(trackJson, 'is_free'),
        title: _req<String>(trackJson, 'title'),
        description: trackJson['description'] as String?,
      ),
      phrases: phrases,
      lessons: lessons,
    );
  }

  static PackPhrase _phrase(Map<String, Object?> p) => PackPhrase(
    id: _req<String>(p, 'id'),
    arabic: _req<String>(p, 'arabic'),
    latin: _req<String>(p, 'latin'),
    genderForm: p['gender_form'] as String?,
    category: p['category'] as String?,
    tags: [...?(p['tags'] as List?)?.cast<String>()],
    translation: _req<String>(p, 'translation'),
    pronunciation: _req<String>(p, 'pronunciation'),
    note: p['note'] as String?,
    audio: {...?(p['audio'] as Map?)?.cast<String, String>()},
  );

  static PackLesson _lesson(Map<String, Object?> l, Set<String> phraseIds) {
    final lessonId = _req<String>(l, 'id');
    final steps = <PackStep>[];
    for (final raw in _list(l['steps'], 'steps')) {
      final s = _obj(raw, 'step');
      final payload = _obj(s['payload'], 'payload');
      final step = LessonStep.parse(
        id: _req<String>(s, 'id'),
        type: _req<String>(s, 'type'),
        payload: payload,
      );
      for (final id in step.phraseIds) {
        if (!phraseIds.contains(id)) {
          throw FormatException(
            'step ${step.id}: phrase "$id" is not in the pack',
          );
        }
      }
      steps.add(
        PackStep(
          sort: _req<int>(s, 'sort'),
          step: step,
          payloadJson: jsonEncode(payload),
        ),
      );
    }
    if (steps.isEmpty) {
      throw FormatException('lesson $lessonId has no steps');
    }
    return PackLesson(
      id: lessonId,
      sort: _req<int>(l, 'sort'),
      isFree: _req<bool>(l, 'is_free'),
      sceneImage: l['scene_image'] as String?,
      title: _req<String>(l, 'title'),
      situation: l['situation'] as String?,
      steps: steps,
    );
  }

  static Map<String, Object?> _obj(Object? v, String what) {
    if (v is Map<String, Object?>) return v;
    throw FormatException('$what must be an object');
  }

  static List<Object?> _list(Object? v, String what) {
    if (v is List<Object?>) return v;
    throw FormatException('$what must be a list');
  }

  static T _req<T>(Map<String, Object?> m, String key) {
    final v = m[key];
    if (v is T) return v;
    throw FormatException('"$key" is missing or not a $T');
  }
}
