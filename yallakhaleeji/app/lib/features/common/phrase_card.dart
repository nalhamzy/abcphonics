import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/audio.dart';
import '../../data/db/app_database.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';

/// Arabic script, always right-to-left and in the Arabic font whatever the
/// interface language is.
class ArabicText extends StatelessWidget {
  const ArabicText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textDirection: TextDirection.rtl,
    locale: const Locale('ar'),
    style: (style ?? Theme.of(context).textTheme.titleLarge)?.copyWith(
      fontFamily: arabicFontFamily,
      height: 1.6,
    ),
  );
}

/// Play and slow-play buttons for one phrase. Disabled while the phrase has
/// no recording.
class PhraseAudioButtons extends ConsumerWidget {
  const PhraseAudioButtons(this.phrase, {super.key});

  final PhraseView phrase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final audio = ref.watch(phraseAudioProvider);
    final enabled = audio.canPlay(phrase);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          iconSize: 28,
          tooltip: enabled ? l10n.play : l10n.audioNotAvailable,
          onPressed: enabled ? () => audio.play(phrase) : null,
          icon: const Icon(Icons.volume_up_rounded),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          iconSize: 28,
          tooltip: enabled ? l10n.playSlow : l10n.audioNotAvailable,
          onPressed: enabled ? () => audio.play(phrase, slow: true) : null,
          icon: const Icon(Icons.slow_motion_video_rounded),
        ),
      ],
    );
  }
}

/// One phrase: pronunciation spelling in the learner's script, optional
/// Arabic script, the meaning, and audio buttons.
class PhraseCard extends ConsumerWidget {
  const PhraseCard(
    this.phrase, {
    super.key,
    this.showTranslation = true,
    this.label,
    this.highlight = false,
  });

  final PhraseView phrase;
  final bool showTranslation;

  /// Small caption above the phrase, e.g. the dialogue speaker.
  final String? label;
  final bool highlight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final showArabic = ref.watch(settingsProvider.select((s) => s.showArabic));
    return Card(
      color: highlight ? theme.colorScheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label != null)
                    Text(
                      label!,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  Text(
                    phrase.pronunciation,
                    style: theme.textTheme.headlineSmall,
                  ),
                  if (showArabic) ArabicText(phrase.arabic),
                  if (showTranslation) ...[
                    const SizedBox(height: 4),
                    Text(
                      phrase.translation,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            PhraseAudioButtons(phrase),
          ],
        ),
      ),
    );
  }
}
