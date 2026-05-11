// lib/providers/mastery_provider.dart
//
// Per-letter mastery state backed by SharedPreferences.
// Keys: ap_mastery_<letterKey>_correct, ap_mastery_<letterKey>_total
//
// SPEC §6 Task 2, §4 (SharedPreferences key schema).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// Shared instance provider (resolved once at startup)
// ---------------------------------------------------------------------------

final sharedPrefsProvider = FutureProvider<SharedPreferences>(
  (_) => SharedPreferences.getInstance(),
);

// ---------------------------------------------------------------------------
// Mastery model
// ---------------------------------------------------------------------------

class LetterMastery {
  final int correct;
  final int total;

  const LetterMastery({required this.correct, required this.total});

  /// 0-3 star rating:
  /// 0 = not attempted, 1 = < 50%, 2 = 50-79%, 3 = >= 80%
  int get stars {
    if (total == 0) return 0;
    final rate = correct / total;
    if (rate >= 0.8) return 3;
    if (rate >= 0.5) return 2;
    return 1;
  }

  double get accuracy => total == 0 ? 0 : correct / total;
}

// ---------------------------------------------------------------------------
// Mastery notifier — manages all letters in a single map
// ---------------------------------------------------------------------------

class MasteryNotifier extends Notifier<Map<String, LetterMastery>> {
  static String _correctKey(String letterKey) =>
      'ap_mastery_${letterKey}_correct';
  static String _totalKey(String letterKey) => 'ap_mastery_${letterKey}_total';

  @override
  Map<String, LetterMastery> build() {
    // State is populated lazily; returns empty map until _load() completes.
    _load();
    return const {};
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final map = <String, LetterMastery>{};
    // Collect all letter keys that have been touched.
    for (final k in keys) {
      if (k.startsWith('ap_mastery_') && k.endsWith('_correct')) {
        final letterKey =
            k.replaceFirst('ap_mastery_', '').replaceFirst('_correct', '');
        final correct = prefs.getInt(_correctKey(letterKey)) ?? 0;
        final total = prefs.getInt(_totalKey(letterKey)) ?? 0;
        map[letterKey] = LetterMastery(correct: correct, total: total);
      }
    }
    state = map;
  }

  /// Returns mastery for [letterKey], defaulting to zero if not attempted.
  LetterMastery getMastery(String letterKey) {
    return state[letterKey] ?? const LetterMastery(correct: 0, total: 0);
  }

  /// Records a single attempt for [letterKey].
  Future<void> recordAttempt(String letterKey, bool isCorrect) async {
    final current = getMastery(letterKey);
    final updated = LetterMastery(
      correct: current.correct + (isCorrect ? 1 : 0),
      total: current.total + 1,
    );
    // Update in-memory state immediately (optimistic).
    state = {...state, letterKey: updated};
    // Persist.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_correctKey(letterKey), updated.correct);
    await prefs.setInt(_totalKey(letterKey), updated.total);
  }
}

final masteryProvider =
    NotifierProvider<MasteryNotifier, Map<String, LetterMastery>>(
  MasteryNotifier.new,
);
