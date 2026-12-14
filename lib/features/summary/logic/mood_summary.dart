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

  /// Classifies [hours]: Good (7.0–9.0), Okay (6.0–6.5 or 9.5–10.0),
  /// Poor (<6.0 or >10.0).
  static SleepBucket fromHours(double hours) {
    if (hours >= 7.0 && hours <= 9.0) return SleepBucket.good;
    if ((hours >= 6.0 && hours <= 6.5) || (hours >= 9.5 && hours <= 10.0)) {
      return SleepBucket.okay;
    }
    return SleepBucket.poor;
  }
}

/// Real and 0–5 mapped values for a single day in a weekly trend.
class MoodDayPoint {
  const MoodDayPoint({
    required this.date,
    required this.day,
    this.mood,
    this.sleepHours,
    this.sleepBucket,
    this.movement,
    this.eating,
  });

  final DateTime date;
  final String day;
  final Mood? mood;
  final double? sleepHours;
  final SleepBucket? sleepBucket;
  final MovementLevel? movement;
  final EatingQuality? eating;

  bool get hasAnyData =>
      mood != null ||
      sleepBucket != null ||
      movement != null ||
      eating != null;

  /// Mood mapped directly onto 0.0–5.0 (`Awful` 0 .. `Great` 5).
  double? get moodScore => mood?.value.toDouble();

  /// Sleep bucket mapped onto 0.0, 2.5, or 5.0.
  double? get sleepScore =>
      sleepBucket == null ? null : (sleepBucket!.score - 1) * 2.5;

  /// Movement mapped onto 0.0, 2.5, or 5.0.
  double? get movementScore =>
      movement == null ? null : movement!.index * 2.5;

  /// Eating mapped onto 0.0, 2.5, or 5.0.
  double? get eatingScore => eating == null ? null : eating!.index * 2.5;
}

/// 7-day trend data for one [SummaryWeek].
class MoodWeekTrend {
  const MoodWeekTrend({required this.week, required this.days});

  final SummaryWeek week;
  final List<MoodDayPoint> days;

  bool get hasAnyData => days.any((d) => d.hasAnyData);
}

/// Month-scoped category counts and floating-point averages.
class MoodMonthStats {
  const MoodMonthStats({
    required this.month,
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

/// Builds 7-day trend points for [week] from its Diary and Daily basics rows.
MoodWeekTrend buildMoodWeekTrend({
  required SummaryWeek week,
  required List<DiaryEntry> entries,
  required List<DailyBasicsLog> basics,
}) {
  final entriesByDay = {for (final e in entries) e.day: e};
  final basicsByDay = {for (final b in basics) b.day: b};

  final points = <MoodDayPoint>[];
  for (final date in week.days) {
    final key = dayKey(date);
    final entry = entriesByDay[key];
    final basic = basicsByDay[key];
    final sleepHours = basic?.sleepHours;

    points.add(
      MoodDayPoint(
        date: date,
        day: key,
        mood: entry == null ? null : Mood.fromValue(entry.mood),
        sleepHours: sleepHours,
        sleepBucket: sleepHours == null ? null : SleepBucket.fromHours(sleepHours),
        movement: MovementLevel.fromName(basic?.movement),
        eating: EatingQuality.fromName(basic?.eating),
      ),
    );
  }
  return MoodWeekTrend(week: week, days: points);
}

/// Builds month-scoped counts and averages for [month].
MoodMonthStats buildMoodMonthStats({
  required SummaryMonth month,
  required List<DiaryEntry> entries,
  required List<DailyBasicsLog> basics,
}) {
  final moodCounts = {for (final m in Mood.values) m: 0};
  var moodSum = 0;
  var moodLogged = 0;
  for (final e in entries) {
    final mood = Mood.fromValue(e.mood);
    if (mood == null) continue;
    moodCounts[mood] = moodCounts[mood]! + 1;
    moodSum += mood.value;
    moodLogged++;
  }

  final sleepCounts = {for (final b in SleepBucket.values) b: 0};
  var sleepSum = 0;
  var sleepLogged = 0;

  final movementCounts = {for (final m in MovementLevel.values) m: 0};
  var movementSum = 0;
  var movementLogged = 0;

  final eatingCounts = {for (final e in EatingQuality.values) e: 0};
  var eatingSum = 0;
  var eatingLogged = 0;

  for (final b in basics) {
    final hours = b.sleepHours;
    if (hours != null) {
      final bucket = SleepBucket.fromHours(hours);
      sleepCounts[bucket] = sleepCounts[bucket]! + 1;
      sleepSum += bucket.score;
      sleepLogged++;
    }
    final movement = MovementLevel.fromName(b.movement);
    if (movement != null) {
      movementCounts[movement] = movementCounts[movement]! + 1;
      movementSum += movement.index + 1;
      movementLogged++;
    }
    final eating = EatingQuality.fromName(b.eating);
    if (eating != null) {
      eatingCounts[eating] = eatingCounts[eating]! + 1;
      eatingSum += eating.index + 1;
      eatingLogged++;
    }
  }

  return MoodMonthStats(
    month: month,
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
