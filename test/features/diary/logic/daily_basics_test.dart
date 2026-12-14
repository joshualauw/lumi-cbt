import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/diary/logic/daily_basics.dart';

void main() {
  test('isValidSleepHours accepts continuous >0..24 and rejects <=0 or >24', () {
    expect(isValidSleepHours(0.5), isTrue);
    expect(isValidSleepHours(7.33), isTrue);
    expect(isValidSleepHours(24.0), isTrue);
    expect(isValidSleepHours(0.0), isFalse);
    expect(isValidSleepHours(-1.0), isFalse);
    expect(isValidSleepHours(24.5), isFalse);
    expect(isValidSleepHours(double.nan), isFalse);
  });

  test('formatSleepHours formats exact hours and minutes', () {
    expect(formatSleepHours(7.0), '7 h');
    expect(formatSleepHours(7.5), '7 h 30 m');
    expect(formatSleepHours(7 + 20 / 60), '7 h 20 m');
    expect(formatSleepHours(0.75), '45 m');
  });

  test('computeSleepWindow handles same-day and midnight-crossing times', () {
    final wakeDate = DateTime(2026, 12, 15);

    final overnight = computeSleepWindow(
      wakeDate: wakeDate,
      startHour: 23,
      startMinute: 40,
      endHour: 7,
      endMinute: 0,
    );
    expect(
      DateTime.fromMillisecondsSinceEpoch(overnight.startMs),
      DateTime(2026, 12, 14, 23, 40),
    );
    expect(
      DateTime.fromMillisecondsSinceEpoch(overnight.endMs),
      DateTime(2026, 12, 15, 7, 0),
    );
    expect(overnight.hours, closeTo(7 + 20 / 60, 0.001));

    final sameDay = computeSleepWindow(
      wakeDate: wakeDate,
      startHour: 1,
      startMinute: 15,
      endHour: 8,
      endMinute: 45,
    );
    expect(
      DateTime.fromMillisecondsSinceEpoch(sameDay.startMs),
      DateTime(2026, 12, 15, 1, 15),
    );
    expect(sameDay.hours, closeTo(7.5, 0.001));
  });
}
