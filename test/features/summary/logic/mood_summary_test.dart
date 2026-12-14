import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/diary/logic/daily_basics.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/summary/logic/mood_summary.dart';
import 'package:lumi_cbt/features/summary/logic/summary_period.dart';

DiaryEntry _entry(String day, Mood mood) => DiaryEntry(
  id: 1,
  day: day,
  mood: mood.value,
  body: '',
  createdAt: 0,
  updatedAt: 0,
);

DailyBasicsLog _basics(
  String day, {
  double? sleepHours,
  String sleepNote = '',
  String? movement,
  String? eating,
}) => DailyBasicsLog(
  id: 1,
  day: day,
  sleepHours: sleepHours,
  sleepNote: sleepNote,
  movement: movement,
  movementNote: '',
  eating: eating,
  eatingNote: '',
  createdAt: 0,
  updatedAt: 0,
);

void main() {
  // SU-010, SU-011, SU-012
  test('SleepBucket.fromHours classifies every boundary correctly', () {
    for (final h in [7.0, 7.5, 8.0, 9.0]) {
      expect(SleepBucket.fromHours(h), SleepBucket.good);
    }
    for (final h in [6.0, 6.5, 9.5, 10.0]) {
      expect(SleepBucket.fromHours(h), SleepBucket.okay);
    }
    for (final h in [1.0, 5.5, 10.5, 12.0]) {
      expect(SleepBucket.fromHours(h), SleepBucket.poor);
    }
  });

  // SU-013, SU-014, SU-015, SU-018, SU-019
  test('buildMoodWeekTrend maps 0–5 alignment, partial basics, and ignores notes-only rows', () {
    final week = SummaryWeek.containing(DateTime(2026, 12, 9)); // 7..13 Dec
    final trend = buildMoodWeekTrend(
      week: week,
      entries: [
        _entry('2026-12-07', Mood.great), // Mon: top
        _entry('2026-12-08', Mood.awful), // Tue: bottom
        _entry('2026-12-09', Mood.okay), // Wed: mood 3
      ],
      basics: [
        _basics('2026-12-07', sleepHours: 8.0, movement: 'active', eating: 'good'),
        _basics('2026-12-08', sleepHours: 5.0, movement: 'none', eating: 'bad'),
        _basics('2026-12-09', sleepHours: 6.5, movement: 'light', eating: 'okay'),
        _basics('2026-12-10', sleepHours: 7.5), // Thu: partial
        _basics('2026-12-11', sleepNote: 'woke up early'), // Fri: notes only
      ],
    );

    expect(trend.hasAnyData, isTrue);
    expect(trend.days.length, 7);

    // Mon: all 5.0
    final mon = trend.days[0];
    expect(mon.moodScore, 5.0);
    expect(mon.sleepScore, 5.0);
    expect(mon.movementScore, 5.0);
    expect(mon.eatingScore, 5.0);

    // Tue: all 0.0
    final tue = trend.days[1];
    expect(tue.moodScore, 0.0);
    expect(tue.sleepScore, 0.0);
    expect(tue.movementScore, 0.0);
    expect(tue.eatingScore, 0.0);

    // Wed: Mood 3.0, Basics 2.5
    final wed = trend.days[2];
    expect(wed.moodScore, 3.0);
    expect(wed.sleepScore, 2.5);
    expect(wed.movementScore, 2.5);
    expect(wed.eatingScore, 2.5);

    // Thu: partial basics (sleep only)
    final thu = trend.days[3];
    expect(thu.moodScore, isNull);
    expect(thu.sleepScore, 5.0);
    expect(thu.movementScore, isNull);
    expect(thu.eatingScore, isNull);

    // Fri: notes-only basics counts as empty
    final fri = trend.days[4];
    expect(fri.hasAnyData, isFalse);
    expect(fri.sleepScore, isNull);
  });

  // SU-028, SU-029, SU-030, SU-031, SU-032, SU-033, SU-035
  test('buildMoodMonthStats computes counts, averages excluding unlogged days, and empty state', () {
    const month = SummaryMonth(2026, 12);
    final stats = buildMoodMonthStats(
      month: month,
      entries: [
        _entry('2026-12-01', Mood.great), // 5
        _entry('2026-12-02', Mood.great), // 5
        _entry('2026-12-03', Mood.good), // 4
        _entry('2026-12-04', Mood.meh), // 2
      ],
      basics: [
        _basics('2026-12-01', sleepHours: 8.0, movement: 'active', eating: 'good'),
        _basics('2026-12-02', sleepHours: 7.0, movement: 'active', eating: 'okay'),
        _basics('2026-12-03', sleepHours: 9.0, movement: 'light', eating: 'okay'),
        _basics('2026-12-04', sleepHours: 6.5, eating: 'bad'),
        _basics('2026-12-05', sleepHours: 5.5),
      ],
    );

    expect(stats.hasAnyData, isTrue);
    // Mood: (5 + 5 + 4 + 2) / 4 = 4.00
    expect(stats.moodAverage, closeTo(4.0, 0.001));
    expect(stats.moodCounts[Mood.great], 2);
    expect(stats.moodCounts[Mood.good], 1);
    expect(stats.moodCounts[Mood.meh], 1);
    expect(stats.moodCounts[Mood.okay], 0);

    // Sleep: (3 + 3 + 3 + 2 + 1) / 5 = 2.40
    expect(stats.sleepAverage, closeTo(2.4, 0.001));
    expect(stats.sleepCounts[SleepBucket.good], 3);
    expect(stats.sleepCounts[SleepBucket.okay], 1);
    expect(stats.sleepCounts[SleepBucket.poor], 1);

    // Movement: (3 + 3 + 2) / 3 = 2.67
    expect(stats.movementAverage, closeTo(8 / 3, 0.001));
    expect(stats.movementCounts[MovementLevel.active], 2);
    expect(stats.movementCounts[MovementLevel.light], 1);
    expect(stats.movementCounts[MovementLevel.none], 0);

    // Eating: (3 + 2 + 2 + 1) / 4 = 2.00
    expect(stats.eatingAverage, closeTo(2.0, 0.001));
    expect(stats.eatingCounts[EatingQuality.good], 1);
    expect(stats.eatingCounts[EatingQuality.okay], 2);
    expect(stats.eatingCounts[EatingQuality.bad], 1);

    // Unlogged metric in non-empty month -> null average
    final moodOnly = buildMoodMonthStats(
      month: month,
      entries: [_entry('2026-12-01', Mood.okay), _entry('2026-12-02', Mood.good)],
      basics: const [],
    );
    expect(moodOnly.moodAverage, closeTo(3.5, 0.001));
    expect(moodOnly.movementAverage, isNull);
    expect(moodOnly.movementCounts.values.every((c) => c == 0), isTrue);

    // Notes-only basics row -> empty month
    final notesOnly = buildMoodMonthStats(
      month: month,
      entries: const [],
      basics: [_basics('2026-12-01', sleepNote: 'restless')],
    );
    expect(notesOnly.hasAnyData, isFalse);
  });
}
