import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../domain/access.dart';
import '../../domain/day.dart';
import '../../domain/streak.dart';
import '../../l10n/app_localizations.dart';
import '../lesson/open_lesson.dart';
import '../shell/app_shell.dart';

/// Home (SPEC F2). Everything here is read from the local database, so it
/// renders without a network connection.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = Day.of(ref.watch(clockProvider)());
    final streak = ref.watch(streakProvider).value ?? const Streak();
    final lesson = ref.watch(todaysLessonProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appName)),
      floatingActionButton: const SayItFab(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _StreakCard(streak: streak, today: today),
          const SizedBox(height: 16),
          if (lesson.hasValue) _TodayCard(lesson.value),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  minTileHeight: 64,
                  leading: const Icon(Icons.map_rounded),
                  title: Text(l10n.tabLearn),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/learn'),
                ),
                const Divider(height: 1),
                ListTile(
                  minTileHeight: 64,
                  leading: const Icon(Icons.menu_book_rounded),
                  title: Text(l10n.tabPhrasebook),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/phrasebook'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak, required this.today});

  final Streak streak;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final done = streak.goalMetOn(today);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              done
                  ? Icons.check_circle_rounded
                  : Icons.local_fire_department_rounded,
              size: 48,
              color: done ? AppColors.correct : AppColors.streak,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeStreak(streak.currentAsOf(today)),
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    done ? l10n.homeGoalDone : l10n.homeGoalTodo,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard(this.today);

  final TodaysLessonView? today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = today;
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: view == null
            ? Text(l10n.homeAllDone, style: theme.textTheme.titleLarge)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.homeTodaysLesson,
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(view.lesson.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () =>
                        openLesson(context, view.lesson.id, view.lock),
                    icon: Icon(
                      view.lock == LessonLock.paywall
                          ? Icons.lock_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(l10n.actionStart),
                  ),
                ],
              ),
      ),
    );
  }
}
