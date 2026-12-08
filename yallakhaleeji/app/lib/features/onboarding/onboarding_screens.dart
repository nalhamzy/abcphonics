/// First-open flow (SPEC §4 Flow A): language → job → country → first phrase
/// → reminder. No sign-up; target is under 60 seconds to the first phrase.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../data/settings.dart';
import '../../domain/learner.dart';
import '../../l10n/app_localizations.dart';
import '../common/choice_tile.dart';
import '../common/labels.dart';
import '../common/phrase_card.dart';

/// Shared layout: title, scrolling choices, and one pinned Continue button.
class _OnboardingScaffold extends ConsumerStatefulWidget {
  const _OnboardingScaffold({
    required this.step,
    required this.title,
    required this.child,
    required this.onContinue,
  });

  /// Analytics name of this step.
  final String step;
  final String title;
  final Widget child;

  /// Null disables the button.
  final VoidCallback? onContinue;

  @override
  ConsumerState<_OnboardingScaffold> createState() =>
      _OnboardingScaffoldState();
}

class _OnboardingScaffoldState extends ConsumerState<_OnboardingScaffold> {
  final Stopwatch _onScreen = Stopwatch()..start();

  void _continue() {
    ref
        .read(analyticsProvider)
        .track(AnalyticsEvent.onboardingStep(widget.step, _onScreen.elapsed));
    widget.onContinue!();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(child: widget.child),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: widget.onContinue == null ? null : _continue,
                child: Text(l10n.actionContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Until the learner taps a card, the phone's locale is preselected.
    final selected =
        ref.watch(settingsProvider).language ??
        LearnerLanguage.fromCode(
          Localizations.localeOf(context).languageCode,
        ) ??
        LearnerLanguage.en;
    return _OnboardingScaffold(
      step: 'language',
      title: l10n.onbLanguageTitle,
      onContinue: () async {
        await ref.read(settingsProvider.notifier).setLanguage(selected);
        if (context.mounted) await context.push('/onboarding/job');
      },
      child: ListView.separated(
        itemCount: LearnerLanguage.values.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final language = LearnerLanguage.values[i];
          return ChoiceTile(
            label: language.nativeName,
            // Each name is drawn in its own script's font, whatever the
            // current interface language is.
            labelStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontFamily: fontFamilyFor(language),
              height: language == LearnerLanguage.ur ? kTextHeightNone : 1.3,
            ),
            selected: language == selected,
            onTap: () =>
                ref.read(settingsProvider.notifier).setLanguage(language),
          );
        },
      ),
    );
  }
}

class JobScreen extends ConsumerWidget {
  const JobScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(settingsProvider).job;
    return _OnboardingScaffold(
      step: 'job',
      title: l10n.onbJobTitle,
      onContinue: selected == null
          ? null
          : () => context.push('/onboarding/country'),
      child: ListView.separated(
        itemCount: Job.values.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final job = Job.values[i];
          return ChoiceTile(
            icon: job.icon,
            label: job.label(l10n),
            selected: job == selected,
            onTap: () => ref.read(settingsProvider.notifier).setJob(job),
          );
        },
      ),
    );
  }
}

class CountryScreen extends ConsumerWidget {
  const CountryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(settingsProvider).country;
    return _OnboardingScaffold(
      step: 'country',
      title: l10n.onbCountryTitle,
      onContinue: selected == null
          ? null
          : () => context.push('/onboarding/first-phrase'),
      child: ListView.separated(
        itemCount: Country.values.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final country = Country.values[i];
          return ChoiceTile(
            icon: country == Country.notYet
                ? Icons.flight_takeoff_rounded
                : Icons.place_rounded,
            label: country.label(l10n),
            selected: country == selected,
            onTap: () =>
                ref.read(settingsProvider.notifier).setCountry(country),
          );
        },
      ),
    );
  }
}

/// The learner's first phrase. Until the speech check ships (sprint 3) this
/// uses the offline fallback from SPEC F4: listen, say it, and self-rate.
class FirstPhraseScreen extends ConsumerStatefulWidget {
  const FirstPhraseScreen({super.key});

  @override
  ConsumerState<FirstPhraseScreen> createState() => _FirstPhraseScreenState();
}

class _FirstPhraseScreenState extends ConsumerState<FirstPhraseScreen> {
  bool _said = false;

  void _saidIt() {
    final opened = ref.read(settingsProvider).firstOpenedAt;
    ref
        .read(analyticsProvider)
        .track(
          AnalyticsEvent.firstPhraseSpoken(
            score: null,
            sinceInstall: opened == null
                ? Duration.zero
                : ref.read(clockProvider)().difference(opened),
          ),
        );
    setState(() => _said = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final phrase = ref.watch(firstPhraseProvider).value;
    return _OnboardingScaffold(
      step: 'first_phrase',
      title: l10n.onbFirstPhraseTitle,
      onContinue: _said ? () => context.push('/onboarding/reminder') : null,
      child: ListView(
        children: [
          Text(l10n.onbFirstPhraseHint, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          if (phrase != null) PhraseCard(phrase, highlight: true),
          const SizedBox(height: 24),
          if (_said)
            const Icon(
              Icons.check_circle_rounded,
              size: 96,
              color: AppColors.correct,
            )
          else
            OutlinedButton.icon(
              onPressed: phrase == null ? null : _saidIt,
              icon: const Icon(Icons.record_voice_over_rounded),
              label: Text(l10n.speakSaidIt),
            ),
        ],
      ),
    );
  }
}

/// Pick the daily reminder time. Scheduling the notification itself, and the
/// permission prompt, arrive with reminders in sprint 4 (SPEC F9).
class ReminderScreen extends ConsumerWidget {
  const ReminderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final minutes = ref.watch(settingsProvider).reminderMinutes;
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return _OnboardingScaffold(
      step: 'reminder',
      title: l10n.onbReminderTitle,
      // The router sends a finished onboarding to Home.
      onContinue: () =>
          ref.read(settingsProvider.notifier).completeOnboarding(),
      child: ListView(
        children: [
          Text(l10n.onbReminderBody, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              minTileHeight: 72,
              leading: const Icon(Icons.notifications_active_rounded),
              title: Text(l10n.reminderTimeLabel),
              trailing: Text(
                MaterialLocalizations.of(context).formatTimeOfDay(time),
                style: theme.textTheme.headlineSmall,
              ),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: time,
                );
                if (picked != null) {
                  await ref
                      .read(settingsProvider.notifier)
                      .setReminderMinutes(picked.hour * 60 + picked.minute);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
