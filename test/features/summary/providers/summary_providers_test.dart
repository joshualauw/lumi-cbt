import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/summary/logic/summary_period.dart';
import 'package:lumi_cbt/features/summary/providers/summary_providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final fixedToday = DateTime(2026, 12, 14); // Monday, week 3 of Dec 2026

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        summaryTodayProvider.overrideWithValue(() => fixedToday),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  // SU-003, SU-004, SU-005, SU-038, SU-039, SU-040, SU-043
  test('month and week notifiers enforce bounds and reset week on month change', () {
    expect(container.read(selectedSummaryMonthProvider), const SummaryMonth(2026, 12));
    expect(
      container.read(selectedSummaryWeekProvider),
      SummaryWeek.containing(fixedToday),
    );

    // Next month is a no-op on current month.
    container.read(selectedSummaryMonthProvider.notifier).nextMonth();
    expect(container.read(selectedSummaryMonthProvider), const SummaryMonth(2026, 12));

    // Next week is a no-op on current week.
    container.read(selectedSummaryWeekProvider.notifier).nextWeek();
    expect(container.read(selectedSummaryWeekProvider).startKey, '2026-12-14');

    // Step back two weeks to the first week of Dec 2026 (30 Nov - 6 Dec).
    container.read(selectedSummaryWeekProvider.notifier).previousWeek();
    expect(container.read(selectedSummaryWeekProvider).startKey, '2026-12-07');
    container.read(selectedSummaryWeekProvider.notifier).previousWeek();
    expect(container.read(selectedSummaryWeekProvider).startKey, '2026-11-30');
    // Further previousWeek is clamped at the month's first week.
    container.read(selectedSummaryWeekProvider.notifier).previousWeek();
    expect(container.read(selectedSummaryWeekProvider).startKey, '2026-11-30');

    // Step to previous month -> resets to first week of Nov 2026.
    container.read(selectedSummaryMonthProvider.notifier).previousMonth();
    expect(container.read(selectedSummaryMonthProvider), const SummaryMonth(2026, 11));
    expect(
      container.read(selectedSummaryWeekProvider),
      const SummaryMonth(2026, 11).weeks().first,
    );

    // Return to current month -> resets to current week.
    container.read(selectedSummaryMonthProvider.notifier).nextMonth();
    expect(container.read(selectedSummaryMonthProvider), const SummaryMonth(2026, 12));
    expect(container.read(selectedSummaryWeekProvider).startKey, '2026-12-14');
  });

  Future<T> waitFor<T>(
    AsyncValue<T> Function() read,
    bool Function(T value) predicate,
  ) async {
    for (var i = 0; i < 40; i++) {
      final current = read();
      if (current.hasValue && predicate(current.requireValue)) {
        return current.requireValue;
      }
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
    return read().requireValue;
  }

  // SU-036, SU-037
  test('monthMoodStatsProvider and weekMoodTrendProvider react to database writes', () async {
    const month = SummaryMonth(2026, 12);
    final week = SummaryWeek.containing(fixedToday);

    // Keep providers alive via listeners.
    final monthSub = container.listen(monthMoodStatsProvider(month), (_, _) {});
    final weekSub = container.listen(weekMoodTrendProvider(week), (_, _) {});
    addTearDown(monthSub.close);
    addTearDown(weekSub.close);

    final initialMonth = await waitFor(
      () => container.read(monthMoodStatsProvider(month)),
      (v) => !v.hasAnyData,
    );
    final initialWeek = await waitFor(
      () => container.read(weekMoodTrendProvider(week)),
      (v) => !v.hasAnyData,
    );
    expect(initialMonth.hasAnyData, isFalse);
    expect(initialWeek.hasAnyData, isFalse);

    await db.diaryEntriesDao.saveEntry(day: '2026-12-14', mood: Mood.good.value, now: 1);
    final updatedMonth = await waitFor(
      () => container.read(monthMoodStatsProvider(month)),
      (v) => v.moodAverage == 4.0,
    );
    final updatedWeek = await waitFor(
      () => container.read(weekMoodTrendProvider(week)),
      (v) => v.days.first.mood == Mood.good,
    );
    expect(updatedMonth.moodAverage, 4.0);
    expect(updatedWeek.days.first.mood, Mood.good);

    await db.diaryEntriesDao.deleteEntry('2026-12-14');
    final clearedMonth = await waitFor(
      () => container.read(monthMoodStatsProvider(month)),
      (v) => !v.hasAnyData,
    );
    expect(clearedMonth.hasAnyData, isFalse);
  });
}
