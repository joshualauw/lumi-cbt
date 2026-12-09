/// The days in [month] (1 to 12) of [year], leap years included.
int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// A month as rows of seven cells, Monday first. A cell is the day number, or
/// null for a blank before the 1st or after the last day.
List<List<int?>> monthWeeks(int year, int month) {
  final leading = DateTime(year, month).weekday - 1;
  final cells = <int?>[
    ...List<int?>.filled(leading, null),
    for (var d = 1; d <= daysInMonth(year, month); d++) d,
  ];
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return [for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7)];
}
