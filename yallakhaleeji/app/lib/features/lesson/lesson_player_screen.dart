import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics.dart';
import '../../core/theme.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../domain/progress_event.dart';
import '../../domain/streak.dart';
import '../../l10n/app_localizations.dart';
import 'step_views.dart';

/// The full-screen lesson player (SPEC F3): an ordered list of steps with a
/// progress bar and a confirmed exit. The current step is saved after every
/// answer, so the lesson resumes where it stopped if the app is killed, and
/// completion is written to the local database before anything is synced.
class LessonPlayerScreen extends ConsumerStatefulWidget {
  const LessonPlayerScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  ConsumerState<LessonPlayerScreen> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends ConsumerState<LessonPlayerScreen> {
  LessonContent? _lesson;
  int _index = 0;
  final Set<String> _mistakes = {};
  Streak? _streakAfter;
  late final DateTime _startedAt = ref.read(clockProvider)();

  AppDatabase get _db => ref.read(databaseProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final lesson = await _db.loadLesson(
      widget.lessonId,
      ref.read(contentLangProvider),
    );
    final session = await _db.lessonSession(widget.lessonId);
    if (!mounted) return;
    if (lesson == null) {
      context.pop();
      return;
    }
    ref
        .read(analyticsProvider)
        .track(AnalyticsEvent.lessonStarted(lesson.id, lesson.trackId));
    setState(() {
      _lesson = lesson;
      if (session != null && session.stepIndex < lesson.steps.length) {
        _index = session.stepIndex;
        _mistakes.addAll(session.mistakes);
      }
    });
  }

  Future<void> _onStepDone(StepResult result) async {
    final lesson = _lesson!;
    final step = lesson.steps[_index];
    final now = ref.read(clockProvider)();
    final correct = result.correct;
    if (correct != null) {
      if (!correct) _mistakes.add(result.phraseId!);
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvent.stepAnswered(
              type: step.type,
              correct: correct,
              attempt: result.attempts,
            ),
          );
      await _db.recordEvent(
        ProgressEvent.stepAnswered(
          stepId: step.id,
          stepType: step.type,
          correct: correct,
          attempt: result.attempts,
          at: now,
        ),
      );
    }

    final next = _index + 1;
    if (next < lesson.steps.length) {
      await _db.saveLessonSession(lesson.id, next, _mistakes);
      if (mounted) setState(() => _index = next);
      return;
    }

    // No speech scores exist until the speech check ships (sprint 3).
    final streak = await _db.completeLesson(
      lessonId: lesson.id,
      mistakePhraseIds: _mistakes,
      avgSpeechScore: null,
      now: now,
    );
    if (!mounted) return;
    ref.read(analyticsProvider)
      ..track(
        AnalyticsEvent.lessonCompleted(
          lessonId: lesson.id,
          track: lesson.trackId,
          duration: now.difference(_startedAt),
          avgScore: null,
        ),
      )
      ..track(AnalyticsEvent.streakUpdated(streak.current));
    refreshProgress(ref);
    setState(() => _streakAfter = streak);
  }

  Future<void> _confirmExit() async {
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.lessonExitTitle),
        content: Text(l10n.lessonExitBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.lessonExitLeave),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.lessonExitStay),
          ),
        ],
      ),
    );
    if (leave == true && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lesson = _lesson;
    final streak = _streakAfter;
    if (lesson == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (streak != null) {
      return _FinishView(
        phraseCount: lesson.phrases.length,
        streak: streak.current,
        onDone: () => context.pop(),
      );
    }
    final total = lesson.steps.length;
    final step = lesson.steps[_index];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.lessonClose,
            icon: const Icon(Icons.close_rounded),
            onPressed: _confirmExit,
          ),
          title: Semantics(
            label: l10n.lessonProgressLabel(_index + 1, total),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _index / total,
                minHeight: 12,
              ),
            ),
          ),
        ),
        body: SafeArea(
          // Keyed by step so each step starts with fresh state.
          child: KeyedSubtree(
            key: ValueKey(step.id),
            child: buildStepView(
              step: step,
              lesson: lesson,
              onDone: _onStepDone,
            ),
          ),
        ),
      ),
    );
  }
}

class _FinishView extends StatelessWidget {
  const _FinishView({
    required this.phraseCount,
    required this.streak,
    required this.onDone,
  });

  final int phraseCount;
  final int streak;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(
                Icons.emoji_events_rounded,
                size: 112,
                color: AppColors.streak,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.lessonFinishTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.lessonFinishPhrases(phraseCount),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.homeStreak(streak),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const Spacer(),
              FilledButton(onPressed: onDone, child: Text(l10n.actionDone)),
            ],
          ),
        ),
      ),
    );
  }
}
