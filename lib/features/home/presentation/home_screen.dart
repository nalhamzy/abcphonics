// lib/features/home/presentation/home_screen.dart
//
// HomeScreen — alphabet grid (A-Z) + digraphs section.
// Free letters (A-M): tappable, navigate to LetterScreen.
// Locked letters (N-Z + digraphs): lock overlay, tap opens PaywallSheet.
//
// SPEC §5 Screen 1, §6 Task 3.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/tokens.dart';
import '../../../data/phonics_data.dart';
import '../../../providers/iap_provider.dart';
import '../../letter/presentation/letter_screen.dart';
import '../../match/presentation/match_game_screen.dart';
import '../../paywall/presentation/paywall_sheet.dart';
import '../../settings/presentation/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iapState = ref.watch(iapProvider);
    final isUnlocked = iapState.isUnlocked;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        title: const Text(
          'ABC Phonics',
          style: TextStyle(
            color: kInk,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          // Match game button
          IconButton(
            icon: const Icon(Icons.hearing_rounded, color: kPrimary, size: 28),
            tooltip: 'Play Match Game',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MatchGameScreen(),
              ),
            ),
          ),
          // Settings
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: kInkSoft, size: 26),
            tooltip: 'Settings',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Section header — Alphabet
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(kSpaceM, kSpaceM, kSpaceM, kSpaceS),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Letters',
                style: TextStyle(
                  color: kInkSoft,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          // Alphabet grid — A-Z (26 letters)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: kSpaceM),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entry = kAllLetters[index];
                  final entryUnlocked = entry.isFree || isUnlocked;
                  return _LetterCard(
                    entry: entry,
                    isUnlocked: entryUnlocked,
                  );
                },
                childCount: kAllLetters.length,
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 100,
                mainAxisSpacing: kSpaceS,
                crossAxisSpacing: kSpaceS,
                childAspectRatio: 0.9,
              ),
            ),
          ),
          // Section header — Digraphs
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(kSpaceM, kSpaceL, kSpaceM, kSpaceS),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Letter Pairs',
                style: TextStyle(
                  color: kInkSoft,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          // Digraphs section — always locked unless purchased
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: kSpaceM),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entry = kDigraphs[index];
                  return _LetterCard(
                    entry: entry,
                    isUnlocked: isUnlocked,
                  );
                },
                childCount: kDigraphs.length,
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 100,
                mainAxisSpacing: kSpaceS,
                crossAxisSpacing: kSpaceS,
                childAspectRatio: 0.9,
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: kSpaceXL)),
        ],
      ),
    );
  }
}

class _LetterCard extends StatelessWidget {
  final PhonicsEntry entry;
  final bool isUnlocked;

  const _LetterCard({required this.entry, required this.isUnlocked});

  void _onTap(BuildContext context) {
    HapticFeedback.lightImpact();
    if (isUnlocked) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LetterScreen(letterKey: entry.key),
        ),
      );
    } else {
      showPaywallSheet(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = cardColorForKey(entry.key);

    return Semantics(
      button: true,
      label: isUnlocked
          ? '${entry.displayLabel}, tap to learn'
          : '${entry.displayLabel}, locked — tap to unlock',
      child: GestureDetector(
        onTap: () => _onTap(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(kRadiusCard),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Letter label
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    entry.uppercase,
                    style: TextStyle(
                      fontSize: entry.isDigraph ? 22 : kCardLabelSize,
                      fontWeight: FontWeight.w900,
                      color: isUnlocked ? kInk : kInkSoft,
                    ),
                  ),
                  if (!entry.isDigraph)
                    Text(
                      entry.lowercase,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: isUnlocked ? kInkSoft : kLock,
                      ),
                    ),
                ],
              ),
              // Lock overlay
              if (!isUnlocked)
                Positioned(
                  top: kSpaceS,
                  right: kSpaceS,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      size: 14,
                      color: kLock,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
