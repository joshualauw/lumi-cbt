import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/logic/thought_date.dart';

int _ms(int year, int month, int day, [int hour = 0, int minute = 0]) =>
    DateTime(year, month, day, hour, minute).millisecondsSinceEpoch;

void main() {
  // TL-001 (the date and time part)
  group('formatThoughtDate', () {
    test('writes DD/MM/YYYY HH:mm', () {
      expect(formatThoughtDate(_ms(2026, 12, 6, 14, 30)), '06/12/2026 14:30');
    });

    test('pads single-digit day, month, hour and minute', () {
      expect(formatThoughtDate(_ms(2026, 3, 1, 7, 5)), '01/03/2026 07:05');
    });

    test('puts the day first, so a day above 12 is unambiguous', () {
      expect(formatThoughtDate(_ms(2026, 1, 31, 9, 15)), '31/01/2026 09:15');
    });

    test('uses a 24-hour clock around midnight', () {
      expect(formatThoughtDate(_ms(2026, 12, 6, 0, 0)), '06/12/2026 00:00');
      expect(formatThoughtDate(_ms(2026, 12, 6, 23, 59)), '06/12/2026 23:59');
    });

    test('keeps the four-digit year across the year boundary', () {
      expect(formatThoughtDate(_ms(2026, 12, 31, 23, 59)), '31/12/2026 23:59');
      expect(formatThoughtDate(_ms(2027, 1, 1, 0, 0)), '01/01/2027 00:00');
    });
  });
}
