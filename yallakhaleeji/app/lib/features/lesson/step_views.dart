/// One widget per exercise type (SPEC F4). Each reports a [StepResult] when
/// the learner is done with it.
///
/// Speaking steps use the offline fallback from F4 ("I said it" / "Again")
/// until the speech check ships in sprint 3; they then gain a mic button and
/// a score, and keep this fallback for when there is no connection.
library;

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/audio.dart';
import '../../data/db/app_database.dart';
import '../../domain/steps.dart';
import '../../l10n/app_localizations.dart';
import '../common/phrase_card.dart';

class StepResult {
  const StepResult.unscored() : correct = null, attempts = 1, phraseId = null;

  const StepResult.scored({
    required bool this.correct,
    required String this.phraseId,
    this.attempts = 1,
  });

  /// Null for steps with no right or wrong answer.
  final bool? correct;
  final int attempts;

  /// The phrase to queue for review when [correct] is false.
  final String? phraseId;
}

typedef StepDone = void Function(StepResult result);

/// Builds the view for [step].
Widget buildStepView({
  required LessonStep step,
  required LessonContent lesson,
  required StepDone onDone,
}) {
  PhraseView phrase(String id) => lesson.phrases[id]!;
  return switch (step) {
    ListenIntroStep() => _DialogueListenView(
      situation: lesson.situation,
      lines: [for (final l in step.lines) (l.speaker, phrase(l.phraseId))],
      onDone: onDone,
    ),
    ChooseMeaningStep() => _ChoiceView(
      titleOf: (l10n) => l10n.stepChooseMeaningTitle,
      prompt: phrase(step.phraseId),
      showPromptTranslation: false,
      correct: phrase(step.phraseId),
      distractors: step.distractorIds.map(phrase).toList(),
      optionLabel: (p) => p.translation,
      seed: step.id.hashCode,
      onDone: onDone,
    ),
    ChooseReplyStep() => _ChoiceView(
      titleOf: (l10n) => l10n.stepChooseReplyTitle,
      prompt: phrase(step.promptPhraseId),
      showPromptTranslation: true,
      correct: phrase(step.replyPhraseId),
      distractors: step.distractorIds.map(phrase).toList(),
      optionLabel: (p) => p.pronunciation,
      seed: step.id.hashCode,
      onDone: onDone,
    ),
    SpeakStep() => _SpeakView(phrase: phrase(step.phraseId), onDone: onDone),
    BuildPhraseStep() => _BuildPhraseView(
      phrase: phrase(step.phraseId),
      seed: step.id.hashCode,
      onDone: onDone,
    ),
    RoleplayStep() => _RoleplayView(
      lines: [for (final l in step.lines) (l.speaker, phrase(l.phraseId))],
      onDone: onDone,
    ),
    CultureTipStep() => _CultureTipView(
      phrase: phrase(step.phraseId),
      onDone: onDone,
    ),
  };
}

/// Title, scrolling content, and actions pinned at the bottom so the main
/// button never moves between steps.
class _StepLayout extends StatelessWidget {
  const _StepLayout({
    required this.title,
    required this.children,
    required this.actions,
    this.feedback,
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? feedback;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
      ?feedback,
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Row(
          children: [
            for (final (i, action) in actions.indexed) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: action),
            ],
          ],
        ),
      ),
    ],
  );
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.correct, this.answer});

  final bool correct;

  /// Shown after a wrong answer.
  final String? answer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = correct ? AppColors.correct : AppColors.wrong;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: correct ? AppColors.correctSoft : AppColors.wrongSoft,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: color,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    correct ? l10n.answerCorrect : l10n.answerWrong,
                    style: theme.textTheme.titleMedium?.copyWith(color: color),
                  ),
                  if (answer != null)
                    Text(
                      '${l10n.answerIs} $answer',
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

String _speakerLabel(AppLocalizations l10n, Speaker speaker) =>
    speaker == Speaker.you ? l10n.speakerYou : l10n.speakerOther;

// ---- listen_intro ----------------------------------------------------------

class _DialogueListenView extends StatelessWidget {
  const _DialogueListenView({
    required this.situation,
    required this.lines,
    required this.onDone,
  });

  final String? situation;
  final List<(Speaker, PhraseView)> lines;
  final StepDone onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StepLayout(
      title: l10n.stepListenTitle,
      actions: [
        FilledButton(
          onPressed: () => onDone(const StepResult.unscored()),
          child: Text(l10n.actionContinue),
        ),
      ],
      children: [
        if (situation != null) ...[
          Text(situation!, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
        ],
        for (final (speaker, phrase) in lines) ...[
          PhraseCard(
            phrase,
            label: _speakerLabel(l10n, speaker),
            highlight: speaker == Speaker.you,
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

// ---- listen_choose_meaning, listen_choose_reply -----------------------------

class _ChoiceView extends StatefulWidget {
  const _ChoiceView({
    required this.titleOf,
    required this.prompt,
    required this.showPromptTranslation,
    required this.correct,
    required this.distractors,
    required this.optionLabel,
    required this.seed,
    required this.onDone,
  });

  final String Function(AppLocalizations) titleOf;
  final PhraseView prompt;
  final bool showPromptTranslation;
  final PhraseView correct;
  final List<PhraseView> distractors;
  final String Function(PhraseView) optionLabel;
  final int seed;
  final StepDone onDone;

  @override
  State<_ChoiceView> createState() => _ChoiceViewState();
}

class _ChoiceViewState extends State<_ChoiceView> {
  late final List<PhraseView> _options = [widget.correct, ...widget.distractors]
    ..shuffle(Random(widget.seed));

  PhraseView? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final picked = _picked;
    final answered = picked != null;
    final right = picked?.id == widget.correct.id;
    return _StepLayout(
      title: widget.titleOf(l10n),
      feedback: answered
          ? _FeedbackBanner(
              correct: right,
              answer: right ? null : widget.optionLabel(widget.correct),
            )
          : null,
      actions: [
        FilledButton(
          onPressed: answered
              ? () => widget.onDone(
                  StepResult.scored(
                    correct: right,
                    phraseId: widget.correct.id,
                  ),
                )
              : null,
          child: Text(l10n.actionContinue),
        ),
      ],
      children: [
        PhraseCard(
          widget.prompt,
          showTranslation: widget.showPromptTranslation,
          highlight: true,
        ),
        const SizedBox(height: 20),
        for (final option in _options) ...[
          _OptionButton(
            label: widget.optionLabel(option),
            state: !answered
                ? _OptionState.idle
                : option.id == widget.correct.id
                ? _OptionState.correct
                : option.id == picked.id
                ? _OptionState.wrong
                : _OptionState.dimmed,
            onTap: answered ? null : () => setState(() => _picked = option),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.state,
    required this.onTap,
    required this.style,
  });

  final String label;
  final _OptionState state;
  final VoidCallback? onTap;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (fill, border) = switch (state) {
      _OptionState.idle ||
      _OptionState.dimmed => (Colors.white, scheme.outlineVariant),
      _OptionState.correct => (AppColors.correctSoft, AppColors.correct),
      _OptionState.wrong => (AppColors.wrongSoft, AppColors.wrong),
    };
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: border,
            width: state == _OptionState.idle ? 1 : 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(label, style: style),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---- speak -----------------------------------------------------------------

class _SpeakView extends ConsumerWidget {
  const _SpeakView({required this.phrase, required this.onDone});

  final PhraseView phrase;
  final StepDone onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final audio = ref.watch(phraseAudioProvider);
    return _StepLayout(
      title: l10n.stepSpeakTitle,
      actions: [
        OutlinedButton(
          onPressed: audio.canPlay(phrase) ? () => audio.play(phrase) : null,
          child: Text(l10n.speakAgain),
        ),
        FilledButton(
          onPressed: () => onDone(const StepResult.unscored()),
          child: Text(l10n.speakSaidIt),
        ),
      ],
      children: [PhraseCard(phrase, highlight: true)],
    );
  }
}

// ---- build_phrase ----------------------------------------------------------

class _BuildPhraseView extends StatefulWidget {
  const _BuildPhraseView({
    required this.phrase,
    required this.seed,
    required this.onDone,
  });

  final PhraseView phrase;
  final int seed;
  final StepDone onDone;

  @override
  State<_BuildPhraseView> createState() => _BuildPhraseViewState();
}

class _BuildPhraseViewState extends State<_BuildPhraseView> {
  static const int _maxTries = 2;

  late final List<String> _answer = widget.phrase.pronunciation.trim().split(
    RegExp(r'\s+'),
  );
  late final List<String> _tiles = _shuffled();

  /// Indexes into [_tiles], in the order the learner tapped them.
  final List<int> _placed = [];
  int _tries = 0;
  bool? _lastCheck;

  List<String> _shuffled() {
    final tiles = [..._answer];
    final random = Random(widget.seed);
    // Never show the tiles already in the right order.
    for (var i = 0; i < 8 && _sameOrder(tiles, _answer); i++) {
      tiles.shuffle(random);
    }
    return tiles;
  }

  static bool _sameOrder(List<String> a, List<String> b) {
    if (a.toSet().length < 2) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool get _finished => _lastCheck == true || _tries >= _maxTries;

  void _check() {
    final built = [for (final i in _placed) _tiles[i]];
    setState(() {
      _tries++;
      _lastCheck =
          _sameOrder(built, _answer) || built.join(' ') == _answer.join(' ');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final checked = _lastCheck;
    final Widget action;
    if (_finished) {
      action = FilledButton(
        onPressed: () => widget.onDone(
          StepResult.scored(
            correct: checked == true,
            phraseId: widget.phrase.id,
            attempts: _tries,
          ),
        ),
        child: Text(l10n.actionContinue),
      );
    } else if (checked == false) {
      action = FilledButton(
        onPressed: () => setState(() {
          _placed.clear();
          _lastCheck = null;
        }),
        child: Text(l10n.actionTryAgain),
      );
    } else {
      action = FilledButton(
        onPressed: _placed.length == _tiles.length ? _check : null,
        child: Text(l10n.actionCheck),
      );
    }

    Widget tile(int index, {required bool placed}) => ActionChip(
      label: Text(_tiles[index], style: theme.textTheme.titleLarge),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      onPressed: checked != null
          ? null
          : () => setState(
              () => placed ? _placed.remove(index) : _placed.add(index),
            ),
    );

    return _StepLayout(
      title: l10n.stepBuildTitle,
      feedback: checked == null
          ? null
          : _FeedbackBanner(
              correct: checked,
              answer: !checked && _finished ? _answer.join(' ') : null,
            ),
      actions: [action],
      children: [
        Text(widget.phrase.translation, style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final i in _placed) tile(i, placed: true)],
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _tiles.length; i++)
              if (!_placed.contains(i)) tile(i, placed: false),
          ],
        ),
      ],
    );
  }
}

// ---- roleplay --------------------------------------------------------------

class _RoleplayView extends StatefulWidget {
  const _RoleplayView({required this.lines, required this.onDone});

  final List<(Speaker, PhraseView)> lines;
  final StepDone onDone;

  @override
  State<_RoleplayView> createState() => _RoleplayViewState();
}

class _RoleplayViewState extends State<_RoleplayView> {
  /// The line the learner is on; earlier lines stay visible above it.
  int _line = 0;

  void _next() {
    if (_line + 1 < widget.lines.length) {
      setState(() => _line++);
    } else {
      widget.onDone(const StepResult.unscored());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final myTurn = widget.lines[_line].$1 == Speaker.you;
    return _StepLayout(
      title: l10n.stepRoleplayTitle,
      actions: [
        FilledButton(
          onPressed: _next,
          child: Text(myTurn ? l10n.speakSaidIt : l10n.actionContinue),
        ),
      ],
      children: [
        for (final (i, (speaker, phrase)) in widget.lines.indexed)
          if (i <= _line) ...[
            PhraseCard(
              phrase,
              label: _speakerLabel(l10n, speaker),
              highlight: i == _line && speaker == Speaker.you,
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

// ---- culture_tip -----------------------------------------------------------

class _CultureTipView extends StatelessWidget {
  const _CultureTipView({required this.phrase, required this.onDone});

  final PhraseView phrase;
  final StepDone onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _StepLayout(
      title: l10n.stepTipTitle,
      actions: [
        FilledButton(
          onPressed: () => onDone(const StepResult.unscored()),
          child: Text(l10n.actionContinue),
        ),
      ],
      children: [
        Icon(Icons.lightbulb_rounded, size: 56, color: AppColors.streak),
        const SizedBox(height: 16),
        Text(
          phrase.note ?? phrase.translation,
          style: theme.textTheme.titleMedium,
        ),
      ],
    );
  }
}
