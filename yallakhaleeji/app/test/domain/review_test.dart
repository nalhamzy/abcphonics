import 'package:flutter_test/flutter_test.dart';
import 'package:yallakhaleeji/domain/day.dart';
import 'package:yallakhaleeji/domain/review.dart';

void main() {
  const today = Day(20000);

  test('a right answer climbs the 1, 3, 7, 14, 30 ladder and stays at 30', () {
    var item = ReviewItem.fromMistake('ph', today);
    expect(item.intervalDays, 1);
    expect(item.due, today.plus(1));

    final seen = <int>[];
    var day = today;
    for (var i = 0; i < 6; i++) {
      day = item.due;
      item = item.graded(correct: true, today: day);
      seen.add(item.intervalDays);
      expect(item.due, day.plus(item.intervalDays));
    }
    expect(seen, [3, 7, 14, 30, 30, 30]);
  });

  test('a wrong answer resets to 1 day and counts a lapse', () {
    final item = const ReviewItem(
      phraseId: 'ph',
      due: today,
      intervalDays: 14,
      lapses: 1,
    ).graded(correct: false, today: today);
    expect(item.intervalDays, 1);
    expect(item.due, today.plus(1));
    expect(item.lapses, 2);
  });

  test('an interval off the ladder moves to the next rung above it', () {
    final item = const ReviewItem(
      phraseId: 'ph',
      due: today,
      intervalDays: 5,
    ).graded(correct: true, today: today);
    expect(item.intervalDays, 7);
  });

  test('a session takes the 10 most overdue items and skips future ones', () {
    final items = [
      for (var i = 0; i < 15; i++)
        ReviewItem(phraseId: 'ph$i', due: today.plus(i - 12), intervalDays: 1),
    ];
    final session = nextReviewSession(items, today);
    expect(session, hasLength(reviewSessionSize));
    expect(session.first.phraseId, 'ph0');
    expect(session.every((i) => i.isDue(today)), isTrue);
    // ph13 and ph14 are due tomorrow or later.
    expect(session.map((i) => i.phraseId), isNot(contains('ph13')));
  });

  test('Day.of ignores the time of day', () {
    expect(
      Day.of(DateTime(2027, 5, 3, 0, 1)),
      Day.of(DateTime(2027, 5, 3, 23, 59)),
    );
    expect(
      Day.of(DateTime(2027, 5, 4)).since(Day.of(DateTime(2027, 5, 3, 23))),
      1,
    );
  });
}
