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

const double minSleepHours = 1.0;
const double maxSleepHours = 12.0;
const int sleepSliderDivisions = 22;

/// True when [hours] is between 1.0 and 12.0 in 0.5-hour steps.
bool isValidSleepHours(double hours) {
  if (!hours.isFinite || hours < minSleepHours || hours > maxSleepHours) {
    return false;
  }
  final halfHours = hours * 2;
  return halfHours == halfHours.roundToDouble();
}

/// Formats sleep hours as `7 h` or `7.5 h`.
String formatSleepHours(double hours) {
  final whole = hours.truncateToDouble() == hours;
  final number = whole ? hours.toInt().toString() : hours.toStringAsFixed(1);
  return '$number h';
}
