import '../../../db/app_database.dart';
import '../../diary/logic/daily_basics.dart';
import '../../diary/logic/diary_day.dart';
import '../../diary/logic/mood.dart';
import 'summary_period.dart';

/// Three-step sleep quality bucket derived from logged sleep hours.
enum SleepBucket {
  poor(1, 'Poor', '<6, >10 h'),
  okay(2, 'Okay', '6–6.5, 9.5–10 h'),
  good(3, 'Good', '7–9 h');

  const SleepBucket(this.score, this.label, this.rangeHint);

  /// 1 (Poor), 2 (Okay), or 3 (Good).
  final int score;
  final String label;
  final String rangeHint;

  /// Classifies [hours]: Good (7.0–9.0), Okay (6.0 up to 7.0 or >9.0 to 10.0),
  /// Poor (<6.0 or >10.0).
  static SleepBucket fromHours(double hours) {
    if (hours >= 7.0 && hours <= 9.0) return SleepBucket.good;
    if ((hours >= 6.0 && hours < 7.0) || (hours > 9.0 && hours <= 10.0)) {
      return SleepBucket.okay;
    }
    return SleepBucket.poor;
  }
}

/// Month-scoped daily native-score series, category counts, and averages.
class MoodMonthSummary {
  const MoodMonthSummary({
    required this.month,
    required this.moodScores,
    required this.sleepScores,
    required this.movementScores,
    required this.eatingScores,
    required this.moodCounts,
    required this.moodAverage,
    required this.sleepCounts,
    required this.sleepAverage,
    required this.movementCounts,
    required this.movementAverage,
    required this.eatingCounts,
    required this.eatingAverage,
  });

  final SummaryMonth month;

  /// Native 0–5 daily scores (`Awful` 0 .. `Great` 5), length `daysInMonth`.
  final List<int?> moodScores;

  /// Native 1–3 daily sleep bucket scores, length `daysInMonth`.
  final List<int?> sleepScores;

  /// Native 1–3 daily movement scores, length `daysInMonth`.
  final List<int?> movementScores;

  /// Native 1–3 daily eating scores, length `daysInMonth`.
  final List<int?> eatingScores;

  final Map<Mood, int> moodCounts;

  /// Average on 0–5 (`Awful` 0 .. `Great` 5), or null when no mood is logged.
  final double? moodAverage;
  final Map<SleepBucket, int> sleepCounts;

  /// Average on 1–3, or null when no sleep hours are logged.
  final double? sleepAverage;
  final Map<MovementLevel, int> movementCounts;

  /// Average on 1–3, or null when no movement is logged.
  final double? movementAverage;
  final Map<EatingQuality, int> eatingCounts;

  /// Average on 1–3, or null when no eating quality is logged.
  final double? eatingAverage;

  bool get hasAnyData =>
      moodAverage != null ||
      sleepAverage != null ||
      movementAverage != null ||
      eatingAverage != null;
}

/// Builds native daily series, counts, and averages for [month].
MoodMonthSummary buildMoodMonthSummary({
  required SummaryMonth month,
  required List<DiaryEntry> entries,
  required List<DailyBasicsLog> basics,
}) {
  final days = month.daysInMonth;
  final entriesByDay = {for (final e in entries) e.day: e};
  final basicsByDay = {for (final b in basics) b.day: b};

  final moodScores = List<int?>.filled(days, null);
  final sleepScores = List<int?>.filled(days, null);
  final movementScores = List<int?>.filled(days, null);
  final eatingScores = List<int?>.filled(days, null);

  final moodCounts = {for (final m in Mood.values) m: 0};
  var moodSum = 0;
  var moodLogged = 0;

  final sleepCounts = {for (final b in SleepBucket.values) b: 0};
  var sleepSum = 0;
  var sleepLogged = 0;

  final movementCounts = {for (final m in MovementLevel.values) m: 0};
  var movementSum = 0;
  var movementLogged = 0;

  final eatingCounts = {for (final e in EatingQuality.values) e: 0};
  var eatingSum = 0;
  var eatingLogged = 0;

  for (var i = 0; i < days; i++) {
    final key = dayKey(DateTime(month.year, month.month, i + 1));

    final entry = entriesByDay[key];
    if (entry != null) {
      final mood = Mood.fromValue(entry.mood);
      if (mood != null) {
        moodScores[i] = mood.value;
        moodCounts[mood] = moodCounts[mood]! + 1;
        moodSum += mood.value;
        moodLogged++;
      }
    }

    final basic = basicsByDay[key];
    if (basic != null) {
      final hours = basic.sleepHours;
      if (hours != null) {
        final bucket = SleepBucket.fromHours(hours);
        sleepScores[i] = bucket.score;
        sleepCounts[bucket] = sleepCounts[bucket]! + 1;
        sleepSum += bucket.score;
        sleepLogged++;
      }
      final movement = MovementLevel.fromName(basic.movement);
      if (movement != null) {
        final score = movement.index + 1;
        movementScores[i] = score;
        movementCounts[movement] = movementCounts[movement]! + 1;
        movementSum += score;
        movementLogged++;
      }
      final eating = EatingQuality.fromName(basic.eating);
      if (eating != null) {
        final score = eating.index + 1;
        eatingScores[i] = score;
        eatingCounts[eating] = eatingCounts[eating]! + 1;
        eatingSum += score;
        eatingLogged++;
      }
    }
  }

  return MoodMonthSummary(
    month: month,
    moodScores: moodScores,
    sleepScores: sleepScores,
    movementScores: movementScores,
    eatingScores: eatingScores,
    moodCounts: moodCounts,
    moodAverage: moodLogged == 0 ? null : moodSum / moodLogged,
    sleepCounts: sleepCounts,
    sleepAverage: sleepLogged == 0 ? null : sleepSum / sleepLogged,
    movementCounts: movementCounts,
    movementAverage: movementLogged == 0 ? null : movementSum / movementLogged,
    eatingCounts: eatingCounts,
    eatingAverage: eatingLogged == 0 ? null : eatingSum / eatingLogged,
  );
}
