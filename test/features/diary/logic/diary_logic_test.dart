import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/diary/logic/diary_day.dart';
import 'package:lumi_cbt/features/diary/logic/month_grid.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';

void main() {
  // DN-001, DN-002
  test('six moods run from the saddest to the happiest with their names', () {
    expect(Mood.values.map((m) => m.emoji), [
      '😞',
      '🙁',
      '😐',
      '🙂',
      '😊',
      '😄',
    ]);
    expect(Mood.values.map((m) => m.label), [
      'Awful',
      'Bad',
      'Meh',
      'Okay',
      'Good',
      'Great',
    ]);
    expect(Mood.values.map((m) => m.value), [0, 1, 2, 3, 4, 5]);
    expect(Mood.fromValue(4), Mood.good);
    expect(Mood.fromValue(6), isNull);
    expect(Mood.fromValue(-1), isNull);
  });

  test('no mood label or emoji is a number', () {
    final digits = RegExp(r'\d');
    for (final m in Mood.values) {
      expect(digits.hasMatch(m.label), isFalse);
      expect(digits.hasMatch(m.emoji), isFalse);
    }
  });

  // DN-023
  test('a day key is the local date, whatever the time', () {
    expect(dayKey(DateTime(2026, 12, 10, 0, 10)), '2026-12-10');
    expect(dayKey(DateTime(2026, 12, 9, 23, 59)), '2026-12-09');
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
  });

  test('parseDayKey accepts real dates only', () {
    expect(parseDayKey('2026-12-08'), DateTime(2026, 12, 8));
    expect(parseDayKey('2028-02-29'), DateTime(2028, 2, 29));
    expect(parseDayKey('2026-02-30'), isNull);
    expect(parseDayKey('December 8'), isNull);
    expect(parseDayKey('2026-1-8'), isNull);
    expect(parseDayKey(''), isNull);
  });

  // DN-005
  test('long and short formats name the weekday, month and year', () {
    final date = DateTime(2026, 12, 9);
    expect(formatDayLong(date), 'Wednesday 9 December 2026');
    expect(formatDayShort(date), '9 December 2026');
    expect(formatDayLong(DateTime(2026, 12, 8)), 'Tuesday 8 December 2026');
  });

  // DC-004, DC-005
  test('December 2026 starts on a Tuesday after one blank, Monday first', () {
    final weeks = monthWeeks(2026, 12);

    expect(weeks.every((w) => w.length == 7), isTrue);
    expect(weeks.first, [null, 1, 2, 3, 4, 5, 6]);
    expect(weeks.last, [28, 29, 30, 31, null, null, null]);
    expect(weeks, hasLength(5));
  });

  // DC-006
  test('February 2028 has 29 days and a leap year is counted', () {
    expect(daysInMonth(2028, 2), 29);
    expect(daysInMonth(2026, 2), 28);
    expect(daysInMonth(2026, 12), 31);
    final days = monthWeeks(2028, 2).expand((w) => w).whereType<int>();
    expect(days.length, 29);
  });
}
