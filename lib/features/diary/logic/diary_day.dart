const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String _two(int value) => value.toString().padLeft(2, '0');

/// The name of [month] (1 to 12).
String monthName(int month) => _months[month - 1];

/// The day key of [date]: its local calendar date as `YYYY-MM-DD`.
String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${_two(date.month)}-${_two(date.day)}';

final _dayKeyPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// The date of a day key, or null unless it is a real date written
/// `YYYY-MM-DD` (so 2026-02-30 is not one).
DateTime? parseDayKey(String key) {
  if (!_dayKeyPattern.hasMatch(key)) return null;
  final date = DateTime(
    int.parse(key.substring(0, 4)),
    int.parse(key.substring(5, 7)),
    int.parse(key.substring(8, 10)),
  );
  return dayKey(date) == key ? date : null;
}

/// "9 December 2026".
String formatDayShort(DateTime date) =>
    '${date.day} ${monthName(date.month)} ${date.year}';

/// "Wednesday 9 December 2026".
String formatDayLong(DateTime date) =>
    '${_weekdays[date.weekday - 1]} ${formatDayShort(date)}';
