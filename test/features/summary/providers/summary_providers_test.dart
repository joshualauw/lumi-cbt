import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/summary/logic/summary_period.dart';
import 'package:lumi_cbt/features/summary/providers/summary_providers.dart';
import 'package:material_ui/material_ui.dart';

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

  // SU-053, SU-054
  test('summary type persists across reads and preserves selected month', () {
    expect(container.read(selectedSummaryTypeProvider), SummaryType.mood);

    container
        .read(selectedSummaryMonthProvider.notifier)
        .goTo(const SummaryMonth(2026, 10));
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 10),
    );

    container
        .read(selectedSummaryTypeProvider.notifier)
        .select(SummaryType.thoughts);
    expect(container.read(selectedSummaryTypeProvider), SummaryType.thoughts);
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 10),
    );

    container
        .read(selectedSummaryTypeProvider.notifier)
        .select(SummaryType.mood);
    expect(container.read(selectedSummaryTypeProvider), SummaryType.mood);
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 10),
    );
  });

  test('goTo jumps to earlier month and clamps at current month', () {
    final notifier = container.read(selectedSummaryMonthProvider.notifier);

    notifier.goTo(const SummaryMonth(2026, 8));
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 8),
    );

    notifier.goTo(const SummaryMonth(2027, 2));
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 12),
    );

    notifier.goTo(const SummaryMonth(2026, 12));
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 12),
    );
  });

  // SU-053, TS-003, TS-004, TS-005, TS-006, TS-009
  test('chosenSummaryThoughtProvider orders by Priority and falls back on delete', () async {
    final orderedSub = container.listen(
      summaryOrderedThoughtsProvider,
      (_, _) {},
    );
    final chosenSub = container.listen(chosenSummaryThoughtProvider, (_, _) {});
    addTearDown(orderedSub.close);
    addTearDown(chosenSub.close);

    final emptyChoice = await waitFor(
      () => container.read(chosenSummaryThoughtProvider),
      (v) => v == null,
    );
    expect(emptyChoice, isNull);

    // Insert null-priority legacy thought directly.
    final noPriorityId = await db.into(db.thoughts).insert(
      ThoughtsCompanion.insert(
        situation: 'Legacy',
        anxiousThought: 'Legacy thought',
        priority: const Value(null),
        createdAt: 5000,
        updatedAt: 5000,
      ),
    );
    await db.into(db.beliefRatings).insert(
      BeliefRatingsCompanion.insert(
        thoughtId: noPriorityId,
        value: 5,
        createdAt: 5000,
      ),
    );

    final lowId = await db.thoughtsDao.createThought(
      situation: 'Low sit',
      anxiousThought: 'Low thought',
      rating: 4,
      priority: ThoughtPriority.low,
      now: 4000,
    );
    final medId = await db.thoughtsDao.createThought(
      situation: 'Med sit',
      anxiousThought: 'Med thought',
      rating: 6,
      priority: ThoughtPriority.medium,
      now: 3000,
    );
    final highOlderId = await db.thoughtsDao.createThought(
      situation: 'High old sit',
      anxiousThought: 'High old',
      rating: 8,
      priority: ThoughtPriority.high,
      now: 1000,
    );
    final highNewerId = await db.thoughtsDao.createThought(
      situation: 'High new sit',
      anxiousThought: 'High new',
      rating: 9,
      priority: ThoughtPriority.high,
      now: 2000,
    );

    final ordered = await waitFor(
      () => container.read(summaryOrderedThoughtsProvider),
      (list) => list.length == 5,
    );
    expect(
      ordered.map((t) => t.id).toList(),
      [highNewerId, highOlderId, medId, lowId, noPriorityId],
    );

    final defaultChosen = await waitFor(
      () => container.read(chosenSummaryThoughtProvider),
      (t) => t?.id == highNewerId,
    );
    expect(defaultChosen?.id, highNewerId);

    // Selecting another thought persists.
    container.read(selectedSummaryThoughtIdProvider.notifier).select(medId);
    expect(container.read(chosenSummaryThoughtProvider).requireValue?.id, medId);

    // Deleting the chosen thought falls back to the first in Priority order.
    await db.thoughtsDao.deleteThought(medId);
    final fallback = await waitFor(
      () => container.read(chosenSummaryThoughtProvider),
      (t) => t?.id == highNewerId,
    );
    expect(fallback?.id, highNewerId);
  });

  // TS-027, TS-043, TS-044, TS-045
  test('thoughtMonthSummaryProvider reacts to rescores, new exposures, and deletes', () async {
    const month = SummaryMonth(2026, 12);
    final dec3 = DateTime(2026, 12, 3, 10).millisecondsSinceEpoch;
    final dec14 = DateTime(2026, 12, 14, 15).millisecondsSinceEpoch;

    final thoughtId = await db.thoughtsDao.createThought(
      situation: 'Meeting',
      anxiousThought: 'I will fail',
      rating: 8,
      priority: ThoughtPriority.high,
      now: dec3,
    );
    final otherThoughtId = await db.thoughtsDao.createThought(
      situation: 'Other',
      anxiousThought: 'Other thought',
      rating: 6,
      priority: ThoughtPriority.low,
      now: dec3,
    );

    final key = (thoughtId: thoughtId, month: month);
    final sub = container.listen(thoughtMonthSummaryProvider(key), (_, _) {});
    addTearDown(sub.close);

    final initial = await waitFor(
      () => container.read(thoughtMonthSummaryProvider(key)),
      (v) => v.hasBelief,
    );
    expect(initial.beliefDays[2], 8);
    expect(initial.hasExposure, isFalse);

    // Rescore on Dec 14 updates Belief heatmap and card.
    await db.thoughtsDao.addRating(thoughtId: thoughtId, value: 4, now: dec14);
    final rescored = await waitFor(
      () => container.read(thoughtMonthSummaryProvider(key)),
      (v) => v.beliefDays[13] == 4,
    );
    expect(rescored.beliefAverage, closeTo(6.0, 0.001));

    // Another thought's exposure does not appear.
    await db.exposuresDao.saveExposure(
      thoughtId: otherThoughtId,
      day: '2026-12-11',
      score: 9,
      now: dec14,
    );
    // New exposure for this thought appears.
    await db.exposuresDao.saveExposure(
      thoughtId: thoughtId,
      day: '2026-12-10',
      score: 7,
      now: dec14,
    );
    final withExposure = await waitFor(
      () => container.read(thoughtMonthSummaryProvider(key)),
      (v) => v.hasExposure,
    );
    expect(withExposure.exposureDays[9], 7);
    expect(withExposure.exposureDays[10], isNull);

    // Deleting the only exposure clears Exposure data.
    final saved = await db.exposuresDao.findForDay(thoughtId, '2026-12-10');
    await db.exposuresDao.deleteExposure(saved!.id);
    final deleted = await waitFor(
      () => container.read(thoughtMonthSummaryProvider(key)),
      (v) => !v.hasExposure,
    );
    expect(deleted.hasExposure, isFalse);
    expect(deleted.exposureAverage, isNull);
  });

  // TD-084
  testWidgets('showThoughtInSummary selects Thoughts, thoughtId, and current month', (
    tester,
  ) async {
    container.read(selectedSummaryTypeProvider.notifier).select(SummaryType.mood);
    container.read(selectedSummaryThoughtIdProvider.notifier).select(1);
    container
        .read(selectedSummaryMonthProvider.notifier)
        .goTo(const SummaryMonth(2026, 9));

    late WidgetRef capturedRef;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            capturedRef = ref;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    showThoughtInSummary(capturedRef, 42);

    expect(container.read(selectedSummaryTypeProvider), SummaryType.thoughts);
    expect(container.read(selectedSummaryThoughtIdProvider), 42);
    expect(
      container.read(selectedSummaryMonthProvider),
      const SummaryMonth(2026, 12),
    );
  });
}
