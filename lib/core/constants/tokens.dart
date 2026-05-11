// lib/core/constants/tokens.dart
//
// Design tokens for ABC Phonics: Letter Sounds.
// Primary: #FF6B35 orange. Accent: #4CAF50 green. Background: #FFF8F0 warm white.
// Full palette: one distinct color per letter family, assigned by ui-ux-designer.

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Core palette
// ---------------------------------------------------------------------------

/// Warm off-white — primary app background.
const Color kBg = Color(0xFFFFF8F0);

/// Card/panel surface (slightly whiter than background).
const Color kPanel = Color(0xFFFFFFFF);

/// Primary orange — main CTAs, letter A-family, brand color.
const Color kPrimary = Color(0xFFFF6B35);

/// Deep orange — pressed/active state of primary.
const Color kPrimaryDeep = Color(0xFFCC4F1A);

/// Accent green — correct-answer feedback, mastery stars.
const Color kAccent = Color(0xFF4CAF50);

/// Deep green — pressed/active state of accent.
const Color kAccentDeep = Color(0xFF388E3C);

/// Primary ink — letter labels, headings.
const Color kInk = Color(0xFF2D2D2D);

/// Soft ink — secondary text, subtitles, disabled states.
const Color kInkSoft = Color(0xFF757575);

/// Hairline / divider color.
const Color kHairline = Color(0xFFE0D5C8);

/// Lock overlay tint.
const Color kLock = Color(0xFFBDBDBD);

/// Error / wrong-answer shake color.
const Color kError = Color(0xFFE53935);

/// Warning / paywall highlight.
const Color kWarn = Color(0xFFFFC107);

// ---------------------------------------------------------------------------
// Letter-family card colors
// 26 letters split into 6 color families, cycling for visual variety.
// Digraphs use a distinct purple family.
// ui-ux-designer should refine; these are functional defaults.
// ---------------------------------------------------------------------------

/// Color family 1 — warm orange (A, G, M, S, Y)
const Color kCardOrange = Color(0xFFFFCCB3);

/// Color family 2 — sky blue (B, H, N, T, Z)
const Color kCardBlue = Color(0xFFB3E5FC);

/// Color family 3 — mint green (C, I, O, U)
const Color kCardGreen = Color(0xFFC8E6C9);

/// Color family 4 — sunshine yellow (D, J, P, V)
const Color kCardYellow = Color(0xFFFFF9C4);

/// Color family 5 — lilac (E, K, Q, W)
const Color kCardLilac = Color(0xFFE1BEE7);

/// Color family 6 — peach pink (F, L, R, X)
const Color kCardPink = Color(0xFFF8BBD9);

/// Digraph family — lavender-blue
const Color kCardDigraph = Color(0xFFBBDEFB);

// ---------------------------------------------------------------------------
// Helper: card color by letter key
// ---------------------------------------------------------------------------

Color cardColorForKey(String key) {
  if (key.length > 1) return kCardDigraph; // digraph
  final vowels = {'a', 'e', 'i', 'o', 'u'};
  if (vowels.contains(key)) return kCardGreen;
  const families = <String, Color>{
    'b': kCardBlue,
    'c': kCardGreen,
    'd': kCardYellow,
    'f': kCardPink,
    'g': kCardOrange,
    'h': kCardBlue,
    'j': kCardYellow,
    'k': kCardLilac,
    'l': kCardPink,
    'm': kCardOrange,
    'n': kCardBlue,
    'p': kCardYellow,
    'q': kCardLilac,
    'r': kCardPink,
    's': kCardOrange,
    't': kCardBlue,
    'v': kCardYellow,
    'w': kCardLilac,
    'x': kCardPink,
    'y': kCardOrange,
    'z': kCardBlue,
  };
  return families[key] ?? kCardOrange;
}

// ---------------------------------------------------------------------------
// Typography scale
// ---------------------------------------------------------------------------

/// Hero letter size on LetterScreen.
const double kLetterHeroSize = 120.0;

/// Card letter label size on HomeScreen.
const double kCardLabelSize = 32.0;

/// Example word size on LetterScreen.
const double kWordSize = 16.0;

/// Emoji size in word chips.
const double kEmojiSize = 28.0;

// ---------------------------------------------------------------------------
// Spacing & radii
// ---------------------------------------------------------------------------

const double kRadiusCard = 16.0;
const double kRadiusButton = 12.0;
const double kRadiusChip = 24.0;

const double kSpaceXS = 4.0;
const double kSpaceS = 8.0;
const double kSpaceM = 16.0;
const double kSpaceL = 24.0;
const double kSpaceXL = 32.0;
