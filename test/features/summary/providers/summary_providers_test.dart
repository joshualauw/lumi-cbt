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
  final fixedToday = DateTime(2026, 12, 14);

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

  // SU-038, SU-039, SU-040
  test('selectedSummaryMonthProvider defaults to current month and caps nextMonth', () {
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 12),
    );

    container.read(selectedSummaryMonthProvider.notifier).nextMonth();
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 12),
    );

    container.read(selectedSummaryMonthProvider.notifier).previousMonth();
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 11),
    );

    container.read(selectedSummaryMonthProvider.notifier).nextMonth();
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 12),
    );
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
  test('monthMoodSummaryProvider reacts to database writes', () async {
    const month = SummaryMonth(2026, 12);
    final sub = container.listen(monthMoodSummaryProvider(month), (_, _) {});
    addTearDown(sub.close);

    final initial = await waitFor(
      () => container.read(monthMoodSummaryProvider(month)),
      (v) => !v.hasAnyData,
    );
    expect(initial.hasAnyData, isFalse);

    await db.diaryEntriesDao.saveEntry(
      day: '2026-12-14',
      mood: Mood.good.value,
      now: 1,
    );
    final updated = await waitFor(
      () => container.read(monthMoodSummaryProvider(month)),
      (v) => v.moodAverage == 4.0,
    );
    expect(updated.moodScores[13], 4);

    await db.diaryEntriesDao.deleteEntry('2026-12-14');
    final cleared = await waitFor(
      () => container.read(monthMoodSummaryProvider(month)),
      (v) => !v.hasAnyData,
    );
    expect(cleared.hasAnyData, isFalse);
  });
}
