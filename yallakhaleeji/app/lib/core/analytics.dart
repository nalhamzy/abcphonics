/// Product analytics (SPEC §13). Events are typed so that personal content
/// (typed text, audio, saved phrases) can never be attached by accident:
/// there is simply no field for it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnalyticsEvent {
  const AnalyticsEvent._(this.name, this.properties);

  factory AnalyticsEvent.onboardingStep(String step, Duration duration) =>
      AnalyticsEvent._('onboarding_step', {
        'step': step,
        'duration_ms': duration.inMilliseconds,
      });

  factory AnalyticsEvent.firstPhraseSpoken({
    required int? score,
    required Duration sinceInstall,
  }) => AnalyticsEvent._('first_phrase_spoken', {
    'score': score,
    'seconds_since_install': sinceInstall.inSeconds,
  });

  factory AnalyticsEvent.lessonStarted(String lessonId, String track) =>
      AnalyticsEvent._('lesson_started', {
        'lesson_id': lessonId,
        'track': track,
      });

  factory AnalyticsEvent.lessonCompleted({
    required String lessonId,
    required String track,
    required Duration duration,
    required int? avgScore,
  }) => AnalyticsEvent._('lesson_completed', {
    'lesson_id': lessonId,
    'track': track,
    'duration_s': duration.inSeconds,
    'avg_score': avgScore,
  });

  factory AnalyticsEvent.stepAnswered({
    required String type,
    required bool correct,
    required int attempt,
  }) => AnalyticsEvent._('step_answered', {
    'type': type,
    'correct': correct,
    'attempt': attempt,
  });

  factory AnalyticsEvent.paywallViewed(String trigger) =>
      AnalyticsEvent._('paywall_viewed', {'trigger': trigger});

  factory AnalyticsEvent.streakUpdated(int current) =>
      AnalyticsEvent._('streak_updated', {'current': current});

  final String name;
  final Map<String, Object?> properties;
}

abstract interface class Analytics {
  void track(AnalyticsEvent event);
}

/// Logs events in debug builds and drops them in release. PostHog and
/// Firebase Analytics replace this in sprint 5.
class DebugAnalytics implements Analytics {
  const DebugAnalytics();

  @override
  void track(AnalyticsEvent event) {
    if (kDebugMode) debugPrint('analytics ${event.name} ${event.properties}');
  }
}

final analyticsProvider = Provider<Analytics>((ref) => const DebugAnalytics());
