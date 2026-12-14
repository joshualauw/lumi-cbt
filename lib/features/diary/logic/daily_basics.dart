/// Movement level for one day's daily basics log.
enum MovementLevel {
  none('None'),
  light('Light'),
  active('Active');

  const MovementLevel(this.label);

  final String label;

  static MovementLevel? fromName(String? value) {
    if (value == null) return null;
    for (final level in values) {
      if (level.name == value) return level;
    }
    return null;
  }
}

/// Eating quality for one day's daily basics log.
enum EatingQuality {
  bad('Bad'),
  okay('Okay'),
  good('Good');

  const EatingQuality(this.label);

  final String label;

  static EatingQuality? fromName(String? value) {
    if (value == null) return null;
    for (final quality in values) {
      if (quality.name == value) return quality;
    }
    return null;
  }
}

const double maxSleepHours = 24.0;

/// True when [hours] is finite, greater than 0, and at most 24.0 hours.
bool isValidSleepHours(double hours) =>
    hours.isFinite && hours > 0 && hours <= maxSleepHours;

/// Formats [hours] as exact hours and minutes (e.g. `7 h 20 m`, `7 h`, `45 m`).
String formatSleepHours(double hours) {
  final totalMinutes = (hours * 60).round();
  final h = totalMinutes ~/ 60;
  final m = totalMinutes % 60;
  if (h == 0) return '$m m';
  if (m == 0) return '$h h';
  return '$h h $m m';
}

/// Formats local epoch milliseconds as `HH:mm`.
String formatClockTime(int epochMs) {
  final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

/// Computes `(sleepStartMs, sleepEndMs, sleepHours)` for [wakeDate] given
/// bedtime ([startHour], [startMinute]) and wake-up ([endHour], [endMinute]).
/// When bedtime is at or after wake-up on the same calendar day, bedtime is
/// placed on the previous day (crossing midnight).
({int startMs, int endMs, double hours}) computeSleepWindow({
  required DateTime wakeDate,
  required int startHour,
  required int startMinute,
  required int endHour,
  required int endMinute,
}) {
  final end = DateTime(
    wakeDate.year,
    wakeDate.month,
    wakeDate.day,
    endHour,
    endMinute,
  );
  var start = DateTime(
    wakeDate.year,
    wakeDate.month,
    wakeDate.day,
    startHour,
    startMinute,
  );
  if (!start.isBefore(end)) {
    start = DateTime(
      wakeDate.year,
      wakeDate.month,
      wakeDate.day - 1,
      startHour,
      startMinute,
    );
  }
  final hours = end.difference(start).inMinutes / 60.0;
  return (
    startMs: start.millisecondsSinceEpoch,
    endMs: end.millisecondsSinceEpoch,
    hours: hours,
  );
}
