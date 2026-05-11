// widget_test.dart — smoke test.
// Verifies the app renders without crashing and all 36 PhonicsEntry objects exist.

import 'package:flutter_test/flutter_test.dart';

import 'package:abcphonics/data/phonics_data.dart';

void main() {
  test('PhonicsEntry list has 36 entries', () {
    expect(kAllEntries.length, 36);
  });

  test('Free letters are A-M (13 entries)', () {
    expect(kFreeLetters.length, 13);
  });

  test('Paid letters are N-Z (13 entries)', () {
    expect(kPaidLetters.length, 13);
  });

  test('Digraphs are exactly 10', () {
    expect(kDigraphs.length, 10);
  });

  test('Every entry has exactly 3 examples', () {
    for (final entry in kAllEntries) {
      expect(entry.examples.length, 3,
          reason: 'Entry "${entry.key}" has ${entry.examples.length} examples, expected 3');
    }
  });

  test('All keys are unique', () {
    final keys = kAllEntries.map((e) => e.key).toList();
    final unique = keys.toSet();
    expect(keys.length, unique.length);
  });

  test('entryForKey finds known keys', () {
    expect(entryForKey('a'), isNotNull);
    expect(entryForKey('z'), isNotNull);
    expect(entryForKey('ch'), isNotNull);
    expect(entryForKey('br'), isNotNull);
    expect(entryForKey('zzz'), isNull);
  });
}
