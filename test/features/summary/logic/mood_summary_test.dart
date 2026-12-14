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
  test('SleepBucket.fromHours classifies every continuous boundary correctly', () {
    for (final h in [7.0, 7.5, 8.0, 9.0]) {
      expect(SleepBucket.fromHours(h), SleepBucket.good);
    }
    for (final h in [6.0, 6.75, 9.25, 10.0]) {
      expect(SleepBucket.fromHours(h), SleepBucket.okay);
    }
    for (final h in [1.0, 5.9, 10.1, 12.0]) {
      expect(SleepBucket.fromHours(h), SleepBucket.poor);
    }
  });

  // SU-016, SU-017, SU-018, SU-019, SU-028, SU-029, SU-030, SU-031, SU-032, SU-033, SU-035
  test('buildMoodMonthSummary builds native daily series, counts, averages, and ignores notes-only rows', () {
    const month = SummaryMonth(2026, 12);
    final summary = buildMoodMonthSummary(
      month: month,
      entries: [
        _entry('2026-12-01', Mood.great), // 5
        _entry('2026-12-02', Mood.great), // 5
        _entry('2026-12-04', Mood.good), // 4 (gap on day 3)
        _entry('2026-12-05', Mood.meh), // 2
      ],
      basics: [
        _basics('2026-12-01', sleepHours: 8.0, movement: 'active', eating: 'good'),
        _basics('2026-12-02', sleepHours: 7.0, movement: 'active', eating: 'okay'),
        _basics('2026-12-03', sleepHours: 9.0, movement: 'light', eating: 'okay'),
        _basics('2026-12-04', sleepHours: 6.5, eating: 'bad'),
        _basics('2026-12-05', sleepHours: 5.5),
        _basics('2026-12-06', sleepNote: 'woke up early'), // notes only
      ],
    );

    expect(summary.hasAnyData, isTrue);
    expect(summary.moodScores.length, 31);
    expect(summary.moodScores.sublist(0, 6), [5, 5, null, 4, 2, null]);
    expect(summary.sleepScores.sublist(0, 6), [3, 3, 3, 2, 1, null]);
    expect(summary.movementScores.sublist(0, 6), [3, 3, 2, null, null, null]);
    expect(summary.eatingScores.sublist(0, 6), [3, 2, 2, 1, null, null]);

    // Averages exclude unlogged days.
    expect(summary.moodAverage, closeTo(4.0, 0.001));
    expect(summary.sleepAverage, closeTo(2.4, 0.001));
    expect(summary.movementAverage, closeTo(8 / 3, 0.001));
    expect(summary.eatingAverage, closeTo(2.0, 0.001));

    expect(summary.moodCounts[Mood.great], 2);
    expect(summary.sleepCounts[SleepBucket.good], 3);
    expect(summary.movementCounts[MovementLevel.active], 2);
    expect(summary.eatingCounts[EatingQuality.okay], 2);

    // Unlogged metric in non-empty month -> null average
    final moodOnly = buildMoodMonthSummary(
      month: month,
      entries: [
        _entry('2026-12-01', Mood.okay),
        _entry('2026-12-02', Mood.good),
      ],
      basics: const [],
    );
    expect(moodOnly.moodAverage, closeTo(3.5, 0.001));
    expect(moodOnly.movementAverage, isNull);
    expect(moodOnly.movementCounts.values.every((c) => c == 0), isTrue);

    // Notes-only basics row -> empty month
    final notesOnly = buildMoodMonthSummary(
      month: month,
      entries: const [],
      basics: [_basics('2026-12-01', sleepNote: 'restless')],
    );
    expect(notesOnly.hasAnyData, isFalse);
  });
}
