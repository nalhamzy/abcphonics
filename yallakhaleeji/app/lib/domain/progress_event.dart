/// Append-only progress events (SPEC §8 "Sync rules"). The app writes these
/// locally first and uploads them in batches to `/progress/sync`; the server
/// replays them idempotently by [id], latest [occurredAt] winning per item.
library;

import 'dart:math';

enum ProgressEventType {
  lessonCompleted('lesson_completed'),
  stepAnswered('step_answered'),
  reviewGraded('review_graded');

  const ProgressEventType(this.wire);

  final String wire;
}

class ProgressEvent {
  const ProgressEvent({
    required this.id,
    required this.type,
    required this.occurredAt,
    required this.payload,
  });

  factory ProgressEvent.lessonCompleted({
    required String lessonId,
    required int? avgSpeechScore,
    required DateTime at,
  }) => ProgressEvent(
    id: newEventId(),
    type: ProgressEventType.lessonCompleted,
    occurredAt: at,
    payload: {'lesson_id': lessonId, 'avg_score': avgSpeechScore},
  );

  factory ProgressEvent.stepAnswered({
    required String stepId,
    required String stepType,
    required bool correct,
    required int attempt,
    required DateTime at,
  }) => ProgressEvent(
    id: newEventId(),
    type: ProgressEventType.stepAnswered,
    occurredAt: at,
    payload: {
      'step_id': stepId,
      'type': stepType,
      'correct': correct,
      'attempt': attempt,
    },
  );

  /// Client-generated UUID v4: the idempotency key on the server.
  final String id;
  final ProgressEventType type;
  final DateTime occurredAt;
  final Map<String, Object?> payload;
}

final Random _random = Random.secure();

String newEventId() {
  final b = List<int>.generate(16, (_) => _random.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40; // version 4
  b[8] = (b[8] & 0x3f) | 0x80; // RFC 4122 variant
  final h = [for (final x in b) x.toRadixString(16).padLeft(2, '0')].join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}
