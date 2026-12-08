/// Lesson steps (SPEC F4). A step's `payload` only holds phrase ids, so steps
/// are language-independent; all learner-facing text comes from the phrase
/// and lesson translation tables.
///
/// Payload shapes (the spec leaves these open; this is the contract between
/// the CMS lesson builder, the pack builder and the app):
///
///   listen_intro           {"lines": [{"speaker": "other"|"you", "phrase_id": "…"}]}
///   listen_choose_meaning  {"phrase_id": "…", "distractor_ids": ["…", "…"]}
///   listen_choose_reply    {"prompt_phrase_id": "…", "reply_phrase_id": "…", "distractor_ids": ["…"]}
///   speak                  {"phrase_id": "…"}
///   build_phrase           {"phrase_id": "…"}
///   roleplay               {"lines": [{"speaker": "other"|"you", "phrase_id": "…"}]}   (2–4 lines)
///   culture_tip            {"phrase_id": "…"}   (shows that phrase's `note`)
library;

enum Speaker { other, you }

class DialogueLine {
  const DialogueLine(this.speaker, this.phraseId);

  final Speaker speaker;
  final String phraseId;
}

sealed class LessonStep {
  const LessonStep(this.id);

  final String id;

  /// The wire name, as in `steps.type`.
  String get type;

  /// Every phrase this step needs loaded.
  List<String> get phraseIds;

  /// Parses one step. Throws [FormatException] on an unknown type or a
  /// malformed payload: a broken pack must fail at import, not mid-lesson.
  factory LessonStep.parse({
    required String id,
    required String type,
    required Map<String, Object?> payload,
  }) {
    String str(String key) {
      final v = payload[key];
      if (v is String && v.isNotEmpty) return v;
      throw FormatException('step $id ($type): "$key" must be a phrase id');
    }

    List<String> strList(String key) {
      final v = payload[key];
      if (v is List && v.isNotEmpty && v.every((e) => e is String)) {
        return v.cast<String>();
      }
      throw FormatException('step $id ($type): "$key" must list phrase ids');
    }

    List<DialogueLine> lines() {
      final v = payload['lines'];
      if (v is! List || v.isEmpty) {
        throw FormatException('step $id ($type): "lines" must not be empty');
      }
      return [
        for (final raw in v)
          if (raw
              case {
                'speaker': final String speaker,
                'phrase_id': final String phraseId,
              }
              when speaker == 'other' || speaker == 'you')
            DialogueLine(
              speaker == 'you' ? Speaker.you : Speaker.other,
              phraseId,
            )
          else
            throw FormatException('step $id ($type): bad dialogue line $raw'),
      ];
    }

    switch (type) {
      case 'listen_intro':
        return ListenIntroStep(id, lines());
      case 'listen_choose_meaning':
        return ChooseMeaningStep(
          id,
          str('phrase_id'),
          strList('distractor_ids'),
        );
      case 'listen_choose_reply':
        return ChooseReplyStep(
          id,
          str('prompt_phrase_id'),
          str('reply_phrase_id'),
          strList('distractor_ids'),
        );
      case 'speak':
        return SpeakStep(id, str('phrase_id'));
      case 'build_phrase':
        return BuildPhraseStep(id, str('phrase_id'));
      case 'roleplay':
        final l = lines();
        if (!l.any((line) => line.speaker == Speaker.you)) {
          throw FormatException('step $id (roleplay): no line for the learner');
        }
        return RoleplayStep(id, l);
      case 'culture_tip':
        return CultureTipStep(id, str('phrase_id'));
      default:
        throw FormatException('step $id: unknown type "$type"');
    }
  }
}

class ListenIntroStep extends LessonStep {
  const ListenIntroStep(super.id, this.lines);

  final List<DialogueLine> lines;

  @override
  String get type => 'listen_intro';

  @override
  List<String> get phraseIds => [for (final l in lines) l.phraseId];
}

class ChooseMeaningStep extends LessonStep {
  const ChooseMeaningStep(super.id, this.phraseId, this.distractorIds);

  final String phraseId;
  final List<String> distractorIds;

  @override
  String get type => 'listen_choose_meaning';

  @override
  List<String> get phraseIds => [phraseId, ...distractorIds];
}

class ChooseReplyStep extends LessonStep {
  const ChooseReplyStep(
    super.id,
    this.promptPhraseId,
    this.replyPhraseId,
    this.distractorIds,
  );

  final String promptPhraseId;
  final String replyPhraseId;
  final List<String> distractorIds;

  @override
  String get type => 'listen_choose_reply';

  @override
  List<String> get phraseIds => [
    promptPhraseId,
    replyPhraseId,
    ...distractorIds,
  ];
}

class SpeakStep extends LessonStep {
  const SpeakStep(super.id, this.phraseId);

  final String phraseId;

  @override
  String get type => 'speak';

  @override
  List<String> get phraseIds => [phraseId];
}

class BuildPhraseStep extends LessonStep {
  const BuildPhraseStep(super.id, this.phraseId);

  final String phraseId;

  @override
  String get type => 'build_phrase';

  @override
  List<String> get phraseIds => [phraseId];
}

class RoleplayStep extends LessonStep {
  const RoleplayStep(super.id, this.lines);

  final List<DialogueLine> lines;

  @override
  String get type => 'roleplay';

  @override
  List<String> get phraseIds => [for (final l in lines) l.phraseId];
}

class CultureTipStep extends LessonStep {
  const CultureTipStep(super.id, this.phraseId);

  final String phraseId;

  @override
  String get type => 'culture_tip';

  @override
  List<String> get phraseIds => [phraseId];
}
