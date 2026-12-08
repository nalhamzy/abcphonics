import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/settings.dart';
import '../features/home/home_screen.dart';
import '../features/learn/learn_screen.dart';
import '../features/lesson/lesson_player_screen.dart';
import '../features/onboarding/onboarding_screens.dart';
import '../features/paywall/paywall_screen.dart';
import '../features/phrasebook/phrasebook_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/say_it/say_it_screen.dart';
import '../features/shell/app_shell.dart';

/// App navigation (SPEC §3): a one-time onboarding, five bottom tabs, and
/// two full-screen flows that open above any tab, the lesson player and the
/// paywall.
final routerProvider = Provider<GoRouter>((ref) {
  final onboardingChanged = ValueNotifier<bool>(false);
  ref
    ..onDispose(onboardingChanged.dispose)
    ..listen(
      settingsProvider.select((s) => s.onboardingDone),
      (_, done) => onboardingChanged.value = done,
    );

  final router = GoRouter(
    initialLocation: '/home',
    refreshListenable: onboardingChanged,
    redirect: (context, state) {
      final done = ref.read(settingsProvider).onboardingDone;
      final onboarding = state.matchedLocation.startsWith('/onboarding');
      if (!done && !onboarding) return '/onboarding/language';
      if (done && onboarding) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding/language',
        builder: (_, _) => const LanguageScreen(),
      ),
      GoRoute(path: '/onboarding/job', builder: (_, _) => const JobScreen()),
      GoRoute(
        path: '/onboarding/country',
        builder: (_, _) => const CountryScreen(),
      ),
      GoRoute(
        path: '/onboarding/first-phrase',
        builder: (_, _) => const FirstPhraseScreen(),
      ),
      GoRoute(
        path: '/onboarding/reminder',
        builder: (_, _) => const ReminderScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(navigationShell: shell),
        branches: [
          for (final (path, screen) in const [
            ('/home', HomeScreen()),
            ('/learn', LearnScreen()),
            ('/say', SayItScreen()),
            ('/phrasebook', PhrasebookScreen()),
            ('/profile', ProfileScreen()),
          ])
            StatefulShellBranch(
              routes: [GoRoute(path: path, builder: (_, _) => screen)],
            ),
        ],
      ),
      GoRoute(
        path: '/lesson/:id',
        builder: (_, state) =>
            LessonPlayerScreen(lessonId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/paywall',
        builder: (_, state) => PaywallScreen(
          trigger: state.uri.queryParameters['trigger'] ?? 'unknown',
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
