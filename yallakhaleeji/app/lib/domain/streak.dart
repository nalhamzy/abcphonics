/// Streaks and streak freezes (SPEC F9).
///
/// Interpretation of "a streak freeze is earned every 7 days, holding up to
/// 2": one freeze is granted each time the current streak reaches a multiple
/// of 7. A freeze covers exactly one missed day.
library;

import 'day.dart';

const int maxStreakFreezes = 2;
const int daysPerStreakFreeze = 7;

class Streak {
  const Streak({
    this.current = 0,
    this.longest = 0,
    this.freezes = 0,
    this.lastActive,
  });

  final int current;
  final int longest;
  final int freezes;
  final Day? lastActive;

  bool goalMetOn(Day today) => lastActive == today;

  /// The streak to display on [today]: 0 once more days were missed than
  /// there are freezes to cover them, even before the next activity.
  int currentAsOf(Day today) {
    final last = lastActive;
    if (last == null) return 0;
    final missed = today.since(last) - 1;
    return missed > freezes ? 0 : current;
  }

  /// The learner met the daily goal (1 lesson or 1 review) on [today].
  Streak recordActivity(Day today) {
    final last = lastActive;
    if (last != null && !today.isAfter(last)) return this;

    var newCurrent = 1;
    var newFreezes = freezes;
    if (last != null) {
      final missed = today.since(last) - 1;
      if (missed <= freezes) {
        newFreezes -= missed;
        newCurrent = current + 1;
      }
    }
    if (newCurrent % daysPerStreakFreeze == 0 &&
        newFreezes < maxStreakFreezes) {
      newFreezes++;
    }
    return Streak(
      current: newCurrent,
      longest: newCurrent > longest ? newCurrent : longest,
      freezes: newFreezes,
      lastActive: today,
    );
  }
}
