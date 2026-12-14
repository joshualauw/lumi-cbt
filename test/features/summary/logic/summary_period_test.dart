import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/summary/logic/summary_period.dart';

void main() {
  // SU-038, SU-039, SU-040
  test('SummaryMonth steps across months/years and reports daysInMonth', () {
    const dec = SummaryMonth(2026, 12);
    expect(dec.label, 'December 2026');
    expect(dec.daysInMonth, 31);
    expect(dec.startKey, '2026-12-01');
    expect(dec.endKey, '2026-12-31');
    expect(dec.previous(), const SummaryMonth(2026, 11));
    expect(dec.next(), const SummaryMonth(2027, 1));
    expect(const SummaryMonth(2026, 1).previous(), const SummaryMonth(2025, 12));

    expect(const SummaryMonth(2024, 2).daysInMonth, 29); // leap year
    expect(const SummaryMonth(2026, 2).daysInMonth, 28);

    final today = DateTime(2026, 12, 14);
    expect(dec.isCurrentMonth(today), isTrue);
    expect(dec.previous().isCurrentMonth(today), isFalse);
  });
}
