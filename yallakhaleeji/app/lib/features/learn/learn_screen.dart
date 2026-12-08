import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../domain/access.dart';
import '../../l10n/app_localizations.dart';
import '../lesson/open_lesson.dart';

/// The track map (SPEC §3): every installed track with its lessons in order.
class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tracks = ref.watch(tracksProvider).value ?? const <TrackView>[];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabLearn)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final track in tracks) _TrackSection(track)],
      ),
    );
  }
}

class _TrackSection extends ConsumerWidget {
  const _TrackSection(this.track);

  final TrackView track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lessons =
        ref.watch(lessonsProvider(track.id)).value ?? const <LessonSummary>[];
    final fullAccess = ref.watch(fullAccessProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Semantics(
            header: true,
            child: Text(track.title, style: theme.textTheme.titleLarge),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, lesson) in lessons.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _LessonTile(
                  lesson: lesson,
                  number: i + 1,
                  lock: lessonLock(
                    isFree: lesson.isFree,
                    previousCompleted: i == 0 || lessons[i - 1].completed,
                    fullAccess: fullAccess,
                  ),
                  l10n: l10n,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.number,
    required this.lock,
    required this.l10n,
  });

  final LessonSummary lesson;
  final int number;
  final LessonLock lock;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      minTileHeight: 72,
      leading: lesson.completed
          ? const Icon(
              Icons.check_circle_rounded,
              color: AppColors.correct,
              size: 32,
            )
          : CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: Text('$number'),
            ),
      title: Text(lesson.title),
      subtitle: Text(switch (lock) {
        LessonLock.paywall => l10n.lessonNeedsUpgrade,
        _ => l10n.learnLessonNumber(number),
      }),
      trailing: switch (lock) {
        LessonLock.open => const Icon(Icons.chevron_right_rounded),
        _ => const Icon(Icons.lock_rounded),
      },
      onTap: () => openLesson(context, lesson.id, lock),
    );
  }
}
