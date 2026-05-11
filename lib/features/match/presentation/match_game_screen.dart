// lib/features/match/presentation/match_game_screen.dart
//
// MatchGameScreen — hear a sound, tap the correct letter from 4 choices.
// Correct: haptic + celebration + advance. Wrong: shake + retry.
// Tracks per-letter mastery via masteryProvider.
//
// SPEC §5 Screen 4, §6 Task 6.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/constants/tokens.dart';
import '../../../data/phonics_data.dart';
import '../../../providers/iap_provider.dart';
import '../../../providers/mastery_provider.dart';
import '../../../providers/settings_provider.dart';

class MatchGameScreen extends ConsumerStatefulWidget {
  const MatchGameScreen({super.key});

  @override
  ConsumerState<MatchGameScreen> createState() => _MatchGameScreenState();
}

class _MatchGameScreenState extends ConsumerState<MatchGameScreen> {
  final FlutterTts _tts = FlutterTts();
  final Random _rng = Random();

  late List<PhonicsEntry> _pool;
  late PhonicsEntry _target;
  late List<PhonicsEntry> _choices;

  bool _isSpeaking = false;
  bool _showResult = false;
  String? _wrongKey; // key of the wrong card tapped for shake

  @override
  void initState() {
    super.initState();
    _initTts();
    // Pool is built after first frame so we can read providers.
    WidgetsBinding.instance.addPostFrameCallback((_) => _nextRound());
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

  List<PhonicsEntry> _buildPool() {
    final isUnlocked = ref.read(iapProvider).isUnlocked;
    if (isUnlocked) return kAllEntries.toList();
    return kAllEntries.where((e) => e.isFree).toList();
  }

  void _nextRound() {
    _pool = _buildPool();
    if (_pool.isEmpty) return;
    _pool.shuffle(_rng);
    _target = _pool.first;

    // Build 4 choices: 1 correct + 3 unique distractors.
    final distractors = _pool.where((e) => e.key != _target.key).toList()
      ..shuffle(_rng);
    _choices = [_target, ...distractors.take(3)]..shuffle(_rng);

    setState(() {
      _showResult = false;
      _wrongKey = null;
    });
    _playSound();
  }

  Future<void> _playSound() async {
    final speed = ref.read(settingsProvider);
    await _tts.setSpeechRate(speed.ttsRate);
    await _tts.speak(_target.soundHint);
  }

  Future<void> _onTap(PhonicsEntry choice) async {
    if (_showResult) return;
    final isCorrect = choice.key == _target.key;

    await ref
        .read(masteryProvider.notifier)
        .recordAttempt(_target.key, isCorrect);

    if (isCorrect) {
      HapticFeedback.mediumImpact();
      setState(() => _showResult = true);
      // Advance after 1.5s.
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) _nextRound();
    } else {
      HapticFeedback.lightImpact();
      setState(() => _wrongKey = choice.key);
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) setState(() => _wrongKey = null);
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_pool.isNotEmpty) {
      return const Scaffold(
        body: Center(child: Text('No letters available.')),
      );
    }

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: kInk),
        title: const Text(
          'Match the Sound',
          style: TextStyle(
            color: kInk,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          // Replay sound button
          Semantics(
            button: true,
            label: 'Replay the sound',
            child: IconButton(
              icon: Icon(
                _isSpeaking
                    ? Icons.volume_up_rounded
                    : Icons.replay_rounded,
                color: kPrimary,
              ),
              onPressed: _isSpeaking ? null : _playSound,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(kSpaceM),
        child: Column(
          children: [
            const Spacer(),
            // Prompt area
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(kSpaceXL),
              decoration: BoxDecoration(
                color: kPanel,
                borderRadius: BorderRadius.circular(kRadiusCard),
                border: Border.all(color: kHairline),
              ),
              child: Column(
                children: [
                  const Icon(Icons.hearing_rounded,
                      size: 48, color: kPrimary),
                  const SizedBox(height: kSpaceS),
                  const Text(
                    'Which letter makes this sound?',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: kInk,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_isSpeaking)
                    const Padding(
                      padding: EdgeInsets.only(top: kSpaceS),
                      child: Text(
                        '🔊 Playing...',
                        style: TextStyle(color: kInkSoft, fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
            const Spacer(),
            // 4-choice grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: kSpaceS,
              mainAxisSpacing: kSpaceS,
              childAspectRatio: 1.4,
              children: _choices
                  .map((choice) => _ChoiceCard(
                        entry: choice,
                        isTarget: choice.key == _target.key,
                        showResult: _showResult,
                        isWrong: _wrongKey == choice.key,
                        onTap: () => _onTap(choice),
                      ))
                  .toList(),
            ),
            const Spacer(),
            // Skip button
            TextButton(
              onPressed: _nextRound,
              child: const Text(
                'Next',
                style: TextStyle(color: kInkSoft, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Choice card with shake animation
// ---------------------------------------------------------------------------

class _ChoiceCard extends StatefulWidget {
  final PhonicsEntry entry;
  final bool isTarget;
  final bool showResult;
  final bool isWrong;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.entry,
    required this.isTarget,
    required this.showResult,
    required this.isWrong,
    required this.onTap,
  });

  @override
  State<_ChoiceCard> createState() => _ChoiceCardState();
}

class _ChoiceCardState extends State<_ChoiceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 12).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void didUpdateWidget(_ChoiceCard old) {
    super.didUpdateWidget(old);
    if (widget.isWrong && !old.isWrong) {
      _shakeController.forward(from: 0).then((_) => _shakeController.reverse());
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  Color _bgColor() {
    if (widget.showResult && widget.isTarget) return kAccent.withValues(alpha: 0.2);
    if (widget.isWrong) return kError.withValues(alpha: 0.15);
    return cardColorForKey(widget.entry.key);
  }

  Color _borderColor() {
    if (widget.showResult && widget.isTarget) return kAccent;
    if (widget.isWrong) return kError;
    return Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value * (widget.isWrong ? 1 : 0), 0),
          child: child,
        );
      },
      child: Semantics(
        button: true,
        label: 'Letter ${widget.entry.displayLabel}',
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: _bgColor(),
              borderRadius: BorderRadius.circular(kRadiusCard),
              border: Border.all(color: _borderColor(), width: 3),
            ),
            child: Center(
              child: Text(
                widget.entry.displayLabel,
                style: TextStyle(
                  fontSize: widget.entry.isDigraph ? 28 : 40,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
