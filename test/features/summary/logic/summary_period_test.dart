import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/summary/logic/summary_period.dart';

void main() {
  // SU-003, SU-004, SU-005
  test('SummaryWeek.containing snaps to Monday–Sunday and steps cleanly', () {
    // 9 Dec 2026 is Wednesday.
    final week = SummaryWeek.containing(DateTime(2026, 12, 9));
    expect(week.start, DateTime(2026, 12, 7));
    expect(week.end, DateTime(2026, 12, 13));
    expect(week.days.length, 7);
    expect(week.startKey, '2026-12-07');
    expect(week.endKey, '2026-12-13');
    expect(week.label, '7 – 13 Dec 2026');

    expect(week.previous().start, DateTime(2026, 11, 30));
    expect(week.next().start, DateTime(2026, 12, 14));
  });

  // SU-006, SU-007
  test('SummaryWeek.label formats cross-month and cross-year ranges', () {
    final crossMonth = SummaryWeek.containing(DateTime(2026, 12, 1));
    expect(crossMonth.label, '30 Nov – 6 Dec 2026');

    final crossYear = SummaryWeek.containing(DateTime(2026, 12, 31));
    expect(crossYear.label, '28 Dec 2026 – 3 Jan 2027');
  });

  // SU-038, SU-039, SU-040, SU-043
  test('SummaryMonth steps months and lists bounded Monday–Sunday weeks', () {
    final dec = const SummaryMonth(2026, 12);
    expect(dec.label, 'December 2026');
    expect(dec.startKey, '2026-12-01');
    expect(dec.endKey, '2026-12-31');
    expect(dec.previous(), const SummaryMonth(2026, 11));
    expect(dec.next(), const SummaryMonth(2027, 1));
    expect(const SummaryMonth(2026, 1).previous(), const SummaryMonth(2025, 12));

    // Dec 2026 spans 5 Monday–Sunday weeks (30 Nov .. 3 Jan).
    final allDecWeeks = dec.weeks();
    expect(allDecWeeks.length, 5);
    expect(allDecWeeks.first.startKey, '2026-11-30');
    expect(allDecWeeks.last.endKey, '2027-01-03');

    // Capped at today = 14 Dec 2026 (Monday of week 3).
    final cappedWeeks = dec.weeks(maxDay: DateTime(2026, 12, 14));
    expect(cappedWeeks.length, 3);
    expect(cappedWeeks.last.startKey, '2026-12-14');

    // Default week: current week for current month, first week for past month.
    final today = DateTime(2026, 12, 14);
    expect(dec.isCurrentMonth(today), isTrue);
    expect(dec.defaultWeek(today).startKey, '2026-12-14');
    expect(dec.previous().isCurrentMonth(today), isFalse);
    expect(dec.previous().defaultWeek(today), dec.previous().weeks().first);
  });
}
