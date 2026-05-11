// lib/data/phonics_data.dart
//
// All 36 PhonicsEntry objects — 26 letters (A-Z) + 10 digraphs.
// Everything is compile-time const; zero network dependency.
//
// Free tier: keys A through M (13 letters).
// Paid tier: keys N through Z (13 letters) + all 10 digraphs.

import 'package:equatable/equatable.dart';

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

class WordExample extends Equatable {
  final String word;
  final String emoji;

  const WordExample({required this.word, required this.emoji});

  @override
  List<Object?> get props => [word, emoji];
}

class PhonicsEntry extends Equatable {
  /// Unique key used in SharedPreferences and routing.
  /// Letters: 'a' .. 'z'. Digraphs: 'ch', 'sh', 'th', 'wh', 'ph', 'ng', 'ck', 'qu', 'bl', 'br'.
  final String key;

  /// Display label on the card (e.g. "A", "Ch").
  final String displayLabel;

  /// Uppercase form (e.g. "A", "CH").
  final String uppercase;

  /// Lowercase form (e.g. "a", "ch").
  final String lowercase;

  /// Spoken hint sent to flutter_tts (e.g. "/a/ as in apple").
  final String soundHint;

  /// Exactly 3 example words shown on LetterScreen.
  final List<WordExample> examples;

  /// True for single letters A-M (free). False for N-Z and digraphs (paid).
  final bool isFree;

  /// True when this entry is a digraph (two-letter combination).
  final bool isDigraph;

  const PhonicsEntry({
    required this.key,
    required this.displayLabel,
    required this.uppercase,
    required this.lowercase,
    required this.soundHint,
    required this.examples,
    required this.isFree,
    this.isDigraph = false,
  });

  @override
  List<Object?> get props => [key];
}

// ---------------------------------------------------------------------------
// Master list — single source of truth
// ---------------------------------------------------------------------------

const List<PhonicsEntry> kAllEntries = [
  // =========================================================================
  // FREE TIER — Letters A through M
  // =========================================================================

  PhonicsEntry(
    key: 'a',
    displayLabel: 'A',
    uppercase: 'A',
    lowercase: 'a',
    soundHint: '/a/ as in apple',
    isFree: true,
    examples: [
      WordExample(word: 'apple', emoji: '🍎'),
      WordExample(word: 'ant', emoji: '🐜'),
      WordExample(word: 'alligator', emoji: '🐊'),
    ],
  ),

  PhonicsEntry(
    key: 'b',
    displayLabel: 'B',
    uppercase: 'B',
    lowercase: 'b',
    soundHint: '/b/ as in ball',
    isFree: true,
    examples: [
      WordExample(word: 'ball', emoji: '⚽'),
      WordExample(word: 'bear', emoji: '🐻'),
      WordExample(word: 'butterfly', emoji: '🦋'),
    ],
  ),

  PhonicsEntry(
    key: 'c',
    displayLabel: 'C',
    uppercase: 'C',
    lowercase: 'c',
    soundHint: '/k/ as in cat',
    isFree: true,
    examples: [
      WordExample(word: 'cat', emoji: '🐱'),
      WordExample(word: 'cake', emoji: '🎂'),
      WordExample(word: 'carrot', emoji: '🥕'),
    ],
  ),

  PhonicsEntry(
    key: 'd',
    displayLabel: 'D',
    uppercase: 'D',
    lowercase: 'd',
    soundHint: '/d/ as in dog',
    isFree: true,
    examples: [
      WordExample(word: 'dog', emoji: '🐶'),
      WordExample(word: 'duck', emoji: '🦆'),
      WordExample(word: 'drum', emoji: '🥁'),
    ],
  ),

  PhonicsEntry(
    key: 'e',
    displayLabel: 'E',
    uppercase: 'E',
    lowercase: 'e',
    soundHint: '/e/ as in egg',
    isFree: true,
    examples: [
      WordExample(word: 'egg', emoji: '🥚'),
      WordExample(word: 'elephant', emoji: '🐘'),
      WordExample(word: 'envelope', emoji: '✉️'),
    ],
  ),

  PhonicsEntry(
    key: 'f',
    displayLabel: 'F',
    uppercase: 'F',
    lowercase: 'f',
    soundHint: '/f/ as in fish',
    isFree: true,
    examples: [
      WordExample(word: 'fish', emoji: '🐟'),
      WordExample(word: 'flower', emoji: '🌸'),
      WordExample(word: 'frog', emoji: '🐸'),
    ],
  ),

  PhonicsEntry(
    key: 'g',
    displayLabel: 'G',
    uppercase: 'G',
    lowercase: 'g',
    soundHint: '/g/ as in goat',
    isFree: true,
    examples: [
      WordExample(word: 'goat', emoji: '🐐'),
      WordExample(word: 'grapes', emoji: '🍇'),
      WordExample(word: 'gorilla', emoji: '🦍'),
    ],
  ),

  PhonicsEntry(
    key: 'h',
    displayLabel: 'H',
    uppercase: 'H',
    lowercase: 'h',
    soundHint: '/h/ as in hat',
    isFree: true,
    examples: [
      WordExample(word: 'hat', emoji: '🎩'),
      WordExample(word: 'horse', emoji: '🐴'),
      WordExample(word: 'heart', emoji: '❤️'),
    ],
  ),

  PhonicsEntry(
    key: 'i',
    displayLabel: 'I',
    uppercase: 'I',
    lowercase: 'i',
    soundHint: '/i/ as in igloo',
    isFree: true,
    examples: [
      WordExample(word: 'igloo', emoji: '🏠'),
      WordExample(word: 'insect', emoji: '🦗'),
      WordExample(word: 'ice cream', emoji: '🍦'),
    ],
  ),

  PhonicsEntry(
    key: 'j',
    displayLabel: 'J',
    uppercase: 'J',
    lowercase: 'j',
    soundHint: '/j/ as in jar',
    isFree: true,
    examples: [
      WordExample(word: 'jar', emoji: '🫙'),
      WordExample(word: 'jellyfish', emoji: '🪼'),
      WordExample(word: 'juice', emoji: '🧃'),
    ],
  ),

  PhonicsEntry(
    key: 'k',
    displayLabel: 'K',
    uppercase: 'K',
    lowercase: 'k',
    soundHint: '/k/ as in kite',
    isFree: true,
    examples: [
      WordExample(word: 'kite', emoji: '🪁'),
      WordExample(word: 'key', emoji: '🔑'),
      WordExample(word: 'kangaroo', emoji: '🦘'),
    ],
  ),

  PhonicsEntry(
    key: 'l',
    displayLabel: 'L',
    uppercase: 'L',
    lowercase: 'l',
    soundHint: '/l/ as in lion',
    isFree: true,
    examples: [
      WordExample(word: 'lion', emoji: '🦁'),
      WordExample(word: 'leaf', emoji: '🍃'),
      WordExample(word: 'lemon', emoji: '🍋'),
    ],
  ),

  PhonicsEntry(
    key: 'm',
    displayLabel: 'M',
    uppercase: 'M',
    lowercase: 'm',
    soundHint: '/m/ as in moon',
    isFree: true,
    examples: [
      WordExample(word: 'moon', emoji: '🌙'),
      WordExample(word: 'monkey', emoji: '🐵'),
      WordExample(word: 'mushroom', emoji: '🍄'),
    ],
  ),

  // =========================================================================
  // PAID TIER — Letters N through Z
  // =========================================================================

  PhonicsEntry(
    key: 'n',
    displayLabel: 'N',
    uppercase: 'N',
    lowercase: 'n',
    soundHint: '/n/ as in nest',
    isFree: false,
    examples: [
      WordExample(word: 'nest', emoji: '🪺'),
      WordExample(word: 'nose', emoji: '👃'),
      WordExample(word: 'night', emoji: '🌃'),
    ],
  ),

  PhonicsEntry(
    key: 'o',
    displayLabel: 'O',
    uppercase: 'O',
    lowercase: 'o',
    soundHint: '/o/ as in orange',
    isFree: false,
    examples: [
      WordExample(word: 'orange', emoji: '🍊'),
      WordExample(word: 'owl', emoji: '🦉'),
      WordExample(word: 'octopus', emoji: '🐙'),
    ],
  ),

  PhonicsEntry(
    key: 'p',
    displayLabel: 'P',
    uppercase: 'P',
    lowercase: 'p',
    soundHint: '/p/ as in pig',
    isFree: false,
    examples: [
      WordExample(word: 'pig', emoji: '🐷'),
      WordExample(word: 'pizza', emoji: '🍕'),
      WordExample(word: 'penguin', emoji: '🐧'),
    ],
  ),

  PhonicsEntry(
    key: 'q',
    displayLabel: 'Q',
    uppercase: 'Q',
    lowercase: 'q',
    soundHint: '/kw/ as in quail',
    isFree: false,
    examples: [
      WordExample(word: 'quail', emoji: '🐦'),
      WordExample(word: 'queen', emoji: '👸'),
      WordExample(word: 'quilt', emoji: '🛏️'),
    ],
  ),

  PhonicsEntry(
    key: 'r',
    displayLabel: 'R',
    uppercase: 'R',
    lowercase: 'r',
    soundHint: '/r/ as in rabbit',
    isFree: false,
    examples: [
      WordExample(word: 'rabbit', emoji: '🐰'),
      WordExample(word: 'rainbow', emoji: '🌈'),
      WordExample(word: 'rocket', emoji: '🚀'),
    ],
  ),

  PhonicsEntry(
    key: 's',
    displayLabel: 'S',
    uppercase: 'S',
    lowercase: 's',
    soundHint: '/s/ as in sun',
    isFree: false,
    examples: [
      WordExample(word: 'sun', emoji: '☀️'),
      WordExample(word: 'snake', emoji: '🐍'),
      WordExample(word: 'star', emoji: '⭐'),
    ],
  ),

  PhonicsEntry(
    key: 't',
    displayLabel: 'T',
    uppercase: 'T',
    lowercase: 't',
    soundHint: '/t/ as in tiger',
    isFree: false,
    examples: [
      WordExample(word: 'tiger', emoji: '🐯'),
      WordExample(word: 'turtle', emoji: '🐢'),
      WordExample(word: 'train', emoji: '🚂'),
    ],
  ),

  PhonicsEntry(
    key: 'u',
    displayLabel: 'U',
    uppercase: 'U',
    lowercase: 'u',
    soundHint: '/u/ as in umbrella',
    isFree: false,
    examples: [
      WordExample(word: 'umbrella', emoji: '☂️'),
      WordExample(word: 'unicorn', emoji: '🦄'),
      WordExample(word: 'urchin', emoji: '🦔'),
    ],
  ),

  PhonicsEntry(
    key: 'v',
    displayLabel: 'V',
    uppercase: 'V',
    lowercase: 'v',
    soundHint: '/v/ as in van',
    isFree: false,
    examples: [
      WordExample(word: 'van', emoji: '🚐'),
      WordExample(word: 'violin', emoji: '🎻'),
      WordExample(word: 'volcano', emoji: '🌋'),
    ],
  ),

  PhonicsEntry(
    key: 'w',
    displayLabel: 'W',
    uppercase: 'W',
    lowercase: 'w',
    soundHint: '/w/ as in wolf',
    isFree: false,
    examples: [
      WordExample(word: 'wolf', emoji: '🐺'),
      WordExample(word: 'whale', emoji: '🐳'),
      WordExample(word: 'watermelon', emoji: '🍉'),
    ],
  ),

  PhonicsEntry(
    key: 'x',
    displayLabel: 'X',
    uppercase: 'X',
    lowercase: 'x',
    soundHint: '/ks/ as in fox',
    isFree: false,
    examples: [
      WordExample(word: 'fox', emoji: '🦊'),
      WordExample(word: 'xylophone', emoji: '🎹'),
      WordExample(word: 'box', emoji: '📦'),
    ],
  ),

  PhonicsEntry(
    key: 'y',
    displayLabel: 'Y',
    uppercase: 'Y',
    lowercase: 'y',
    soundHint: '/y/ as in yak',
    isFree: false,
    examples: [
      WordExample(word: 'yak', emoji: '🐂'),
      WordExample(word: 'yarn', emoji: '🧶'),
      WordExample(word: 'yo-yo', emoji: '🪀'),
    ],
  ),

  PhonicsEntry(
    key: 'z',
    displayLabel: 'Z',
    uppercase: 'Z',
    lowercase: 'z',
    soundHint: '/z/ as in zebra',
    isFree: false,
    examples: [
      WordExample(word: 'zebra', emoji: '🦓'),
      WordExample(word: 'zipper', emoji: '🤐'),
      WordExample(word: 'zoo', emoji: '🦒'),
    ],
  ),

  // =========================================================================
  // PAID TIER — Digraphs
  // =========================================================================

  PhonicsEntry(
    key: 'ch',
    displayLabel: 'Ch',
    uppercase: 'CH',
    lowercase: 'ch',
    soundHint: '/ch/ as in chair',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'chair', emoji: '🪑'),
      WordExample(word: 'cheese', emoji: '🧀'),
      WordExample(word: 'chicken', emoji: '🐔'),
    ],
  ),

  PhonicsEntry(
    key: 'sh',
    displayLabel: 'Sh',
    uppercase: 'SH',
    lowercase: 'sh',
    soundHint: '/sh/ as in shoe',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'shoe', emoji: '👟'),
      WordExample(word: 'shell', emoji: '🐚'),
      WordExample(word: 'shark', emoji: '🦈'),
    ],
  ),

  PhonicsEntry(
    key: 'th',
    displayLabel: 'Th',
    uppercase: 'TH',
    lowercase: 'th',
    soundHint: '/th/ as in thumb',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'thumb', emoji: '👍'),
      WordExample(word: 'three', emoji: '3️⃣'),
      WordExample(word: 'thunder', emoji: '⛈️'),
    ],
  ),

  PhonicsEntry(
    key: 'wh',
    displayLabel: 'Wh',
    uppercase: 'WH',
    lowercase: 'wh',
    soundHint: '/w/ as in whale',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'whale', emoji: '🐳'),
      WordExample(word: 'wheel', emoji: '🎡'),
      WordExample(word: 'whistle', emoji: '🎵'),
    ],
  ),

  PhonicsEntry(
    key: 'ph',
    displayLabel: 'Ph',
    uppercase: 'PH',
    lowercase: 'ph',
    soundHint: '/f/ as in phone',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'phone', emoji: '📱'),
      WordExample(word: 'photo', emoji: '📸'),
      WordExample(word: 'elephant', emoji: '🐘'),
    ],
  ),

  PhonicsEntry(
    key: 'ng',
    displayLabel: 'Ng',
    uppercase: 'NG',
    lowercase: 'ng',
    soundHint: '/ng/ as in ring',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'ring', emoji: '💍'),
      WordExample(word: 'king', emoji: '👑'),
      WordExample(word: 'sing', emoji: '🎤'),
    ],
  ),

  PhonicsEntry(
    key: 'ck',
    displayLabel: 'Ck',
    uppercase: 'CK',
    lowercase: 'ck',
    soundHint: '/k/ as in clock',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'clock', emoji: '🕐'),
      WordExample(word: 'duck', emoji: '🦆'),
      WordExample(word: 'sock', emoji: '🧦'),
    ],
  ),

  PhonicsEntry(
    key: 'qu',
    displayLabel: 'Qu',
    uppercase: 'QU',
    lowercase: 'qu',
    soundHint: '/kw/ as in queen',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'queen', emoji: '👸'),
      WordExample(word: 'quilt', emoji: '🛏️'),
      WordExample(word: 'question', emoji: '❓'),
    ],
  ),

  PhonicsEntry(
    key: 'bl',
    displayLabel: 'Bl',
    uppercase: 'BL',
    lowercase: 'bl',
    soundHint: '/bl/ as in blue',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'blue', emoji: '💙'),
      WordExample(word: 'block', emoji: '🧱'),
      WordExample(word: 'blanket', emoji: '🛏️'),
    ],
  ),

  PhonicsEntry(
    key: 'br',
    displayLabel: 'Br',
    uppercase: 'BR',
    lowercase: 'br',
    soundHint: '/br/ as in bread',
    isFree: false,
    isDigraph: true,
    examples: [
      WordExample(word: 'bread', emoji: '🍞'),
      WordExample(word: 'bridge', emoji: '🌉'),
      WordExample(word: 'broom', emoji: '🧹'),
    ],
  ),
];

// ---------------------------------------------------------------------------
// Lookup helpers
// ---------------------------------------------------------------------------

/// Returns the entry for [key], or null if not found.
PhonicsEntry? entryForKey(String key) {
  try {
    return kAllEntries.firstWhere((e) => e.key == key);
  } catch (_) {
    return null;
  }
}

/// All 13 free letter entries (A-M), in order.
List<PhonicsEntry> get kFreeLetters =>
    kAllEntries.where((e) => e.isFree).toList();

/// All 13 paid letter entries (N-Z), in order.
List<PhonicsEntry> get kPaidLetters =>
    kAllEntries.where((e) => !e.isFree && !e.isDigraph).toList();

/// All 26 single-letter entries (A-Z), in order.
List<PhonicsEntry> get kAllLetters =>
    kAllEntries.where((e) => !e.isDigraph).toList();

/// All 10 digraph entries, in definition order.
List<PhonicsEntry> get kDigraphs =>
    kAllEntries.where((e) => e.isDigraph).toList();
