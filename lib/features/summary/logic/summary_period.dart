import '../../diary/logic/diary_day.dart';
import '../../diary/logic/month_grid.dart';

const _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _shortMonth(int month) => _shortMonths[month - 1];

/// A Monday–Sunday week window used by Summary trend charts.
class SummaryWeek {
  SummaryWeek._(this.start);

  /// The Monday–Sunday week containing [date].
  factory SummaryWeek.containing(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final monday = normalized.subtract(Duration(days: normalized.weekday - 1));
    return SummaryWeek._(monday);
  }

  /// Monday at local midnight.
  final DateTime start;

  /// Sunday at local midnight.
  DateTime get end => start.add(const Duration(days: 6));

  /// The seven local dates from Monday to Sunday.
  List<DateTime> get days => [
    for (var i = 0; i < 7; i++) start.add(Duration(days: i)),
  ];

  String get startKey => dayKey(start);
  String get endKey => dayKey(end);

  SummaryWeek previous() => SummaryWeek._(start.subtract(const Duration(days: 7)));
  SummaryWeek next() => SummaryWeek._(start.add(const Duration(days: 7)));

  /// Compact date-range label:
  /// - Same month: `8 – 14 Dec 2026`
  /// - Cross-month, same year: `30 Nov – 6 Dec 2026`
  /// - Cross-year: `28 Dec 2026 – 3 Jan 2027`
  String get label {
    final s = start;
    final e = end;
    if (s.year == e.year && s.month == e.month) {
      return '${s.day} – ${e.day} ${_shortMonth(e.month)} ${e.year}';
    }
    if (s.year == e.year) {
      return '${s.day} ${_shortMonth(s.month)} – '
          '${e.day} ${_shortMonth(e.month)} ${e.year}';
    }
    return '${s.day} ${_shortMonth(s.month)} ${s.year} – '
        '${e.day} ${_shortMonth(e.month)} ${e.year}';
  }

  @override
  bool operator ==(Object other) =>
      other is SummaryWeek &&
      other.start.year == start.year &&
      other.start.month == start.month &&
      other.start.day == start.day;

  @override
  int get hashCode => Object.hash(start.year, start.month, start.day);
}

/// A calendar month window used by Summary monthly averages and counts.
class SummaryMonth {
  const SummaryMonth(this.year, this.month);

  factory SummaryMonth.fromDate(DateTime date) =>
      SummaryMonth(date.year, date.month);

  final int year;
  final int month;

  String get startKey => dayKey(DateTime(year, month, 1));
  String get endKey => dayKey(DateTime(year, month, daysInMonth(year, month)));

  /// e.g. `December 2026`.
  String get label => '${monthName(month)} $year';

  SummaryMonth previous() =>
      month == 1 ? SummaryMonth(year - 1, 12) : SummaryMonth(year, month - 1);

  SummaryMonth next() =>
      month == 12 ? SummaryMonth(year + 1, 1) : SummaryMonth(year, month + 1);

  bool isCurrentMonth(DateTime today) =>
      year == today.year && month == today.month;

  /// All Monday–Sunday weeks overlapping this month, optionally capped so no
  /// week starts after the week containing [maxDay].
  List<SummaryWeek> weeks({DateTime? maxDay}) {
    final firstWeek = SummaryWeek.containing(DateTime(year, month, 1));
    final lastDayOfMonth = DateTime(year, month, daysInMonth(year, month));
    final lastWeek = SummaryWeek.containing(lastDayOfMonth);
    final capStart = maxDay == null ? null : SummaryWeek.containing(maxDay).start;

    final result = <SummaryWeek>[];
    var current = firstWeek;
    while (!current.start.isAfter(lastWeek.start)) {
      if (capStart != null && current.start.isAfter(capStart)) {
        break;
      }
      result.add(current);
      current = current.next();
    }
    return result;
  }

  /// Default week when this month becomes active: the week containing [today]
  /// if this is the current month, otherwise the month's first overlapping week.
  SummaryWeek defaultWeek(DateTime today) {
    if (isCurrentMonth(today)) {
      return SummaryWeek.containing(today);
    }
    return weeks().first;
  }

  @override
  bool operator ==(Object other) =>
      other is SummaryMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);
}
