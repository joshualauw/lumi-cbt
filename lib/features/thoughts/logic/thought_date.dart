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

const _fullMonths = [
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

/// Short capture date for list rows, e.g. "6 Dec". The day always comes before
/// the month, on every device.
String formatShortDate(int timestamp) {
  final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return '${date.day} ${_shortMonths[date.month - 1]}';
}

/// Full capture date for the detail view, e.g. "6 December 2026".
String formatFullDate(int timestamp) {
  final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return '${date.day} ${_fullMonths[date.month - 1]} ${date.year}';
}
