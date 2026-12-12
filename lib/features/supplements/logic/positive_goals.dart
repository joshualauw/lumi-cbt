import 'dart:convert';

import '../../../db/app_database.dart';

/// Whether a positive goal belongs to a single month or a full year.
enum GoalScope {
  monthly('Monthly'),
  yearly('Yearly');

  const GoalScope(this.label);

  final String label;

  static GoalScope fromName(String? value) {
    for (final scope in values) {
      if (scope.name == value) return scope;
    }
    return GoalScope.monthly;
  }
}

const List<String> _monthNames = [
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

/// Formats a monthly period key as `YYYY-MM`.
String monthPeriodKey(int year, int month) {
  final y = year.toString().padLeft(4, '0');
  final m = month.toString().padLeft(2, '0');
  return '$y-$m';
}

/// Formats a yearly period key as `YYYY`.
String yearPeriodKey(int year) => year.toString().padLeft(4, '0');

/// Formats a monthly period for display, e.g. `December 2026`.
String formatMonthPeriod(int year, int month) =>
    '${_monthNames[month - 1]} $year';

/// Steps `(year, month)` by [delta] months, wrapping across year boundaries.
({int year, int month}) stepMonth(int year, int month, int delta) {
  final zeroBased = (year * 12 + (month - 1)) + delta;
  final nextYear = zeroBased ~/ 12;
  final nextMonth = (zeroBased % 12) + 1;
  return (year: nextYear, month: nextMonth);
}

/// Returns an error message if [raw] is empty after trimming, or null if valid.
String? positiveGoalTitleError(String raw) =>
    raw.trim().isEmpty ? 'Enter a goal' : null;

/// Structured metadata stored as JSON in `supplement_items.details`.
class PositiveGoalDetails {
  const PositiveGoalDetails({
    required this.scope,
    required this.period,
    this.done = false,
  });

  final GoalScope scope;
  final String period;
  final bool done;

  PositiveGoalDetails copyWith({
    GoalScope? scope,
    String? period,
    bool? done,
  }) => PositiveGoalDetails(
    scope: scope ?? this.scope,
    period: period ?? this.period,
    done: done ?? this.done,
  );

  String toJsonString() =>
      jsonEncode({'scope': scope.name, 'period': period, 'done': done});

  factory PositiveGoalDetails.fromJson(String source) {
    if (source.isEmpty) {
      return const PositiveGoalDetails(scope: GoalScope.monthly, period: '');
    }
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, Object?>) {
        return const PositiveGoalDetails(scope: GoalScope.monthly, period: '');
      }
      return PositiveGoalDetails(
        scope: GoalScope.fromName(decoded['scope'] as String?),
        period: decoded['period'] is String ? decoded['period']! as String : '',
        done: decoded['done'] is bool ? decoded['done']! as bool : false,
      );
    } on FormatException {
      return const PositiveGoalDetails(scope: GoalScope.monthly, period: '');
    }
  }
}

/// One saved positive goal row paired with its parsed period and done state.
class PositiveGoalEntry {
  const PositiveGoalEntry({required this.item, required this.details});

  factory PositiveGoalEntry.fromItem(SupplementItem item) => PositiveGoalEntry(
    item: item,
    details: PositiveGoalDetails.fromJson(item.details),
  );

  final SupplementItem item;
  final PositiveGoalDetails details;

  int get id => item.id;
  String get title => item.title;
  GoalScope get scope => details.scope;
  String get period => details.period;
  bool get done => details.done;
}

/// Filters [entries] to those matching [scope] and [period], keeping order.
List<PositiveGoalEntry> goalsForPeriod(
  List<PositiveGoalEntry> entries, {
  required GoalScope scope,
  required String period,
}) => [
  for (final entry in entries)
    if (entry.scope == scope && entry.period == period) entry,
];
