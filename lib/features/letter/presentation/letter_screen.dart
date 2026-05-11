// lib/features/letter/presentation/letter_screen.dart
//
// LetterScreen — giant letter, 3 example words, TTS, trace button, mastery stars.
//
// SPEC §5 Screen 2, §6 Task 4.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/constants/tokens.dart';
import '../../../data/phonics_data.dart';
import '../../../providers/mastery_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../trace/presentation/trace_screen.dart';

class LetterScreen extends ConsumerStatefulWidget {
  final String letterKey;

  const LetterScreen({super.key, required this.letterKey});

  @override
  ConsumerState<LetterScreen> createState() => _LetterScreenState();
}

class _LetterScreenState extends ConsumerState<LetterScreen> {
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  late final PhonicsEntry? _entry;

  @override
  void initState() {
    super.initState();
    _entry = entryForKey(widget.letterKey);
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.awaitSpeakCompletion(true);
    _tts.setStartHandler(() {
      if (mounted) setState(() => _isSpeaking = true);
    });
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    _tts.setErrorHandler((_) {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  Future<void> _speak() async {
    final entry = _entry;
    if (entry == null || _isSpeaking) return;
    final speed = ref.read(settingsProvider);
    await _tts.setSpeechRate(speed.ttsRate);
    HapticFeedback.selectionClick();
    await _tts.speak(entry.soundHint);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entry = _entry;
    if (entry == null) {
      return const Scaffold(body: Center(child: Text('Letter not found')));
    }

    final mastery = ref.watch(masteryProvider.select((m) =>
        m[entry.key] ?? const LetterMastery(correct: 0, total: 0)));
    final cardBg = cardColorForKey(entry.key);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: kInk),
        title: Text(
          entry.isDigraph ? 'Letter Pair: ${entry.uppercase}' : 'Letter ${entry.uppercase}',
          style: const TextStyle(
            color: kInk,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kSpaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero letter card
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(kRadiusCard),
              ),
              child: Center(
                child: Semantics(
                  label:
                      '${entry.uppercase} and ${entry.lowercase}. ${entry.soundHint}.',
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: entry.uppercase,
                          style: const TextStyle(
                            fontSize: kLetterHeroSize,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                            height: 1.0,
                          ),
                        ),
                        if (!entry.isDigraph)
                          TextSpan(
                            text: entry.lowercase,
                            style: const TextStyle(
                              fontSize: kLetterHeroSize * 0.7,
                              fontWeight: FontWeight.w400,
                              color: kInkSoft,
                              height: 1.0,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: kSpaceM),

            // Mastery stars
            _MasteryStars(stars: mastery.stars, total: mastery.total),
            const SizedBox(height: kSpaceM),

            // "Hear the sound" button
            FilledButton.icon(
              onPressed: _isSpeaking ? null : _speak,
              icon: Icon(
                _isSpeaking ? Icons.volume_up_rounded : Icons.hearing_rounded,
              ),
              label: Text(_isSpeaking ? 'Playing...' : 'Hear the Sound'),
            ),
            const SizedBox(height: kSpaceS),

            // "Trace It" button
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TraceScreen(letterKey: entry.key),
                ),
              ),
              icon: const Icon(Icons.draw_rounded),
              label: const Text('Trace It'),
              style: OutlinedButton.styleFrom(
                foregroundColor: kInk,
                side: const BorderSide(color: kHairline, width: 2),
                padding: const EdgeInsets.symmetric(
                  horizontal: kSpaceL,
                  vertical: kSpaceM,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kRadiusButton),
                ),
              ),
            ),
            const SizedBox(height: kSpaceL),

            // Example words
            const Text(
              'EXAMPLE WORDS',
              style: TextStyle(
                color: kInkSoft,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: kSpaceS),
            ...entry.examples.map((ex) => _WordChip(example: ex)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mastery star indicator
// ---------------------------------------------------------------------------

class _MasteryStars extends StatelessWidget {
  final int stars; // 0-3
  final int total;

  const _MasteryStars({required this.stars, required this.total});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: total == 0
          ? 'Not yet played in the match game'
          : '$stars out of 3 stars — $total attempts in match game',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ...List.generate(3, (i) {
            final filled = i < stars;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Icon(
                filled ? Icons.star_rounded : Icons.star_outline_rounded,
                color: filled ? kWarn : kHairline,
                size: 28,
              ),
            );
          }),
          if (total > 0)
            Padding(
              padding: const EdgeInsets.only(left: kSpaceS),
              child: Text(
                '$total tries',
                style: const TextStyle(color: kInkSoft, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Word chip
// ---------------------------------------------------------------------------

class _WordChip extends StatelessWidget {
  final WordExample example;

  const _WordChip({required this.example});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${example.word} ${example.emoji}',
      child: Container(
        margin: const EdgeInsets.only(bottom: kSpaceS),
        padding: const EdgeInsets.symmetric(
            horizontal: kSpaceM, vertical: kSpaceS + kSpaceXS),
        decoration: BoxDecoration(
          color: kPanel,
          borderRadius: BorderRadius.circular(kRadiusChip),
          border: Border.all(color: kHairline),
        ),
        child: Row(
          children: [
            Text(example.emoji, style: const TextStyle(fontSize: kEmojiSize)),
            const SizedBox(width: kSpaceM),
            Text(
              example.word,
              style: const TextStyle(
                fontSize: kWordSize,
                fontWeight: FontWeight.w600,
                color: kInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
