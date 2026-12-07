import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/logic/thought_date.dart';

int _ms(int year, int month, int day) =>
    DateTime(year, month, day, 12).millisecondsSinceEpoch;

void main() {
  // TL-001 (the date part)
  group('formatShortDate', () {
    test('puts the day before the month', () {
      expect(formatShortDate(_ms(2026, 12, 6)), '6 Dec');
    });

    test('keeps a two-digit day and a single-digit day as they are', () {
      expect(formatShortDate(_ms(2026, 1, 31)), '31 Jan');
      expect(formatShortDate(_ms(2026, 3, 1)), '1 Mar');
    });
  });

  group('formatFullDate', () {
    test('spells the month and adds the year', () {
      expect(formatFullDate(_ms(2026, 12, 6)), '6 December 2026');
    });

    test('handles the year boundary', () {
      expect(formatFullDate(_ms(2026, 12, 31)), '31 December 2026');
      expect(formatFullDate(_ms(2027, 1, 1)), '1 January 2027');
    });
  });
}
