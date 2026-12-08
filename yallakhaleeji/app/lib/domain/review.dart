/// Spaced repetition, "SM-2-lite" (SPEC F8): a fixed ladder of intervals.
/// A right answer moves one rung up, a wrong answer drops back to 1 day.
library;

import 'day.dart';

const List<int> reviewLadderDays = [1, 3, 7, 14, 30];

/// A review session is 10 items (SPEC F8).
const int reviewSessionSize = 10;

/// Home shows the Review card once this many items are due (SPEC F2).
const int reviewCardThreshold = 5;

class ReviewItem {
  const ReviewItem({
    required this.phraseId,
    required this.due,
    required this.intervalDays,
    this.lapses = 0,
  });

  /// A phrase the learner just got wrong: first review is tomorrow.
  factory ReviewItem.fromMistake(String phraseId, Day today) => ReviewItem(
    phraseId: phraseId,
    due: today.plus(reviewLadderDays.first),
    intervalDays: reviewLadderDays.first,
    lapses: 1,
  );

  final String phraseId;
  final Day due;
  final int intervalDays;
  final int lapses;

  bool isDue(Day today) => !due.isAfter(today);

  ReviewItem graded({required bool correct, required Day today}) {
    if (!correct) {
      return ReviewItem(
        phraseId: phraseId,
        due: today.plus(reviewLadderDays.first),
        intervalDays: reviewLadderDays.first,
        lapses: lapses + 1,
      );
    }
    final next = reviewLadderDays.firstWhere(
      (d) => d > intervalDays,
      orElse: () => reviewLadderDays.last,
    );
    return ReviewItem(
      phraseId: phraseId,
      due: today.plus(next),
      intervalDays: next,
      lapses: lapses,
    );
  }
}

/// The items for the next review session: most overdue first, capped at
/// [reviewSessionSize].
List<ReviewItem> nextReviewSession(Iterable<ReviewItem> items, Day today) {
  final due = items.where((i) => i.isDue(today)).toList()
    ..sort((a, b) => a.due.epochDay.compareTo(b.due.epochDay));
  return due.take(reviewSessionSize).toList();
}
