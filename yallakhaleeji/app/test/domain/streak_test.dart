import 'package:flutter_test/flutter_test.dart';
import 'package:yallakhaleeji/domain/day.dart';
import 'package:yallakhaleeji/domain/streak.dart';

void main() {
  const d0 = Day(20000);

  Streak run(Streak start, Iterable<int> offsets) =>
      offsets.fold(start, (s, o) => s.recordActivity(d0.plus(o)));

  test('first activity starts a streak of 1', () {
    final s = const Streak().recordActivity(d0);
    expect((s.current, s.longest, s.freezes), (1, 1, 0));
    expect(s.goalMetOn(d0), isTrue);
    expect(s.goalMetOn(d0.plus(1)), isFalse);
  });

  test('a second activity on the same day changes nothing', () {
    final s = const Streak().recordActivity(d0);
    expect(identical(s.recordActivity(d0), s), isTrue);
  });

  test('consecutive days extend the streak', () {
    final s = run(const Streak(), [0, 1, 2]);
    expect((s.current, s.longest), (3, 3));
  });

  test('a freeze is earned on every 7th day, up to 2', () {
    expect(run(const Streak(), List.generate(6, (i) => i)).freezes, 0);
    expect(run(const Streak(), List.generate(7, (i) => i)).freezes, 1);
    expect(run(const Streak(), List.generate(14, (i) => i)).freezes, 2);
    expect(run(const Streak(), List.generate(21, (i) => i)).freezes, 2);
  });

  test('a missed day without a freeze resets the streak but keeps longest', () {
    final s = run(const Streak(), [0, 1, 2, 4]);
    expect((s.current, s.longest), (1, 3));
  });

  test('a freeze covers one missed day', () {
    final week = run(const Streak(), List.generate(7, (i) => i));
    final s = week.recordActivity(d0.plus(8)); // day 7 missed
    expect((s.current, s.freezes), (8, 0));
  });

  test('two missed days need two freezes', () {
    final week = run(const Streak(), List.generate(7, (i) => i));
    expect(week.recordActivity(d0.plus(9)).current, 1);

    final fortnight = run(const Streak(), List.generate(14, (i) => i));
    final s = fortnight.recordActivity(d0.plus(16));
    expect((s.current, s.freezes), (15, 0));
  });

  test('the displayed streak drops to 0 once it can no longer be saved', () {
    final s = run(const Streak(), [0, 1, 2]);
    expect(s.currentAsOf(d0.plus(2)), 3);
    expect(s.currentAsOf(d0.plus(3)), 3); // today is not over yet
    expect(s.currentAsOf(d0.plus(4)), 0);

    final week = run(const Streak(), List.generate(7, (i) => i));
    expect(week.currentAsOf(d0.plus(8)), 7); // the freeze still covers it
    expect(week.currentAsOf(d0.plus(9)), 0);
  });
}
