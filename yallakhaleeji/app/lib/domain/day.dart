/// A calendar day in the learner's local time zone, stored as days since
/// 1970-01-01. Streaks and review due dates are day-based (SPEC F8, F9), so
/// they must not drift with time-of-day or DST.
extension type const Day(int epochDay) implements Object {
  factory Day.of(DateTime local) => Day(
    DateTime.utc(local.year, local.month, local.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay,
  );

  Day plus(int days) => Day(epochDay + days);

  /// Whole days from [other] to this day (negative if this is earlier).
  int since(Day other) => epochDay - other.epochDay;

  bool isAfter(Day other) => epochDay > other.epochDay;
}
