import '../../diary/logic/diary_day.dart';
import '../../diary/logic/month_grid.dart' as grid;

/// A calendar month window used by Summary.
class SummaryMonth {
  const SummaryMonth(this.year, this.month);

  factory SummaryMonth.fromDate(DateTime date) =>
      SummaryMonth(date.year, date.month);

  final int year;
  final int month;

  int get daysInMonth => grid.daysInMonth(year, month);

  String get startKey => dayKey(DateTime(year, month, 1));
  String get endKey => dayKey(DateTime(year, month, daysInMonth));

  /// e.g. `December 2026`.
  String get label => '${monthName(month)} $year';

  SummaryMonth previous() =>
      month == 1 ? SummaryMonth(year - 1, 12) : SummaryMonth(year, month - 1);

  SummaryMonth next() =>
      month == 12 ? SummaryMonth(year + 1, 1) : SummaryMonth(year, month + 1);

  bool isCurrentMonth(DateTime today) =>
      year == today.year && month == today.month;

  @override
  bool operator ==(Object other) =>
      other is SummaryMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);
}
