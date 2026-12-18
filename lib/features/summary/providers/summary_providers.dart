import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/app_database.dart';
import '../../../db/daos/thoughts_dao.dart';
import '../../diary/providers/diary_providers.dart';
import '../../exposures/providers/exposure_providers.dart';
import '../../thoughts/logic/thought_list_query.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../logic/mood_summary.dart';
import '../logic/summary_period.dart';
import '../logic/thought_summary.dart';

/// Clock used by Summary to determine the current month. Tests override this
/// to fix "today".
final summaryTodayProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Which summary type is active on the Summary screen.
enum SummaryType { mood, thoughts }

/// Selected summary type for the current app session; defaults to Mood.
class SelectedSummaryTypeNotifier extends Notifier<SummaryType> {
  @override
  SummaryType build() => SummaryType.mood;

  void select(SummaryType type) {
    state = type;
  }
}

final selectedSummaryTypeProvider =
    NotifierProvider<SelectedSummaryTypeNotifier, SummaryType>(
      SelectedSummaryTypeNotifier.new,
    );

/// Which metric the Thoughts heatmap displays.
enum ThoughtHeatmapMetric { belief, exposure }

/// Selected heatmap metric for the Thoughts summary; defaults to Belief and
/// stays chosen across month and thought changes.
class SelectedThoughtHeatmapMetricNotifier
    extends Notifier<ThoughtHeatmapMetric> {
  @override
  ThoughtHeatmapMetric build() => ThoughtHeatmapMetric.belief;

  void select(ThoughtHeatmapMetric metric) {
    state = metric;
  }
}

final selectedThoughtHeatmapMetricProvider =
    NotifierProvider<
      SelectedThoughtHeatmapMetricNotifier,
      ThoughtHeatmapMetric
    >(SelectedThoughtHeatmapMetricNotifier.new);

/// Explicitly selected thought id for the Thoughts summary, or null to pick
/// the highest-priority thought automatically.
class SelectedSummaryThoughtIdNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) {
    state = id;
  }
}

final selectedSummaryThoughtIdProvider =
    NotifierProvider<SelectedSummaryThoughtIdNotifier, int?>(
      SelectedSummaryThoughtIdNotifier.new,
    );

/// All saved thoughts ordered by Priority (High to Low, then no Priority),
/// newest first inside each group.
final summaryOrderedThoughtsProvider =
    Provider<AsyncValue<List<ThoughtSummary>>>((ref) {
      return ref
          .watch(thoughtsProvider)
          .whenData(
            (thoughts) => applyThoughtListQuery(
              thoughts,
              query: '',
              sort: ThoughtSort.priorityHighest,
            ),
          );
    });

/// The thought currently shown by the Thoughts summary, falling back to the
/// first thought in Priority order when none or a deleted id is selected.
final chosenSummaryThoughtProvider = Provider<AsyncValue<ThoughtSummary?>>((
  ref,
) {
  final orderedAsync = ref.watch(summaryOrderedThoughtsProvider);
  final selectedId = ref.watch(selectedSummaryThoughtIdProvider);
  return orderedAsync.whenData((ordered) {
    if (ordered.isEmpty) return null;
    if (selectedId != null) {
      for (final t in ordered) {
        if (t.id == selectedId) return t;
      }
    }
    return ordered.first;
  });
});

/// Currently selected month in Summary. Defaults to the current month.
class SelectedSummaryMonthNotifier extends Notifier<SummaryMonth> {
  @override
  SummaryMonth build() =>
      SummaryMonth.fromDate(ref.watch(summaryTodayProvider)());

  void previousMonth() {
    state = state.previous();
  }

  void nextMonth() {
    final today = ref.read(summaryTodayProvider)();
    if (state.isCurrentMonth(today)) return;
    state = state.next();
  }

  /// Jumps directly to [target], clamping at the current month so it never
  /// steps into the future.
  void goTo(SummaryMonth target) {
    final current = SummaryMonth.fromDate(ref.read(summaryTodayProvider)());
    final isPastCurrent =
        target.year > current.year ||
        (target.year == current.year && target.month > current.month);
    state = isPastCurrent ? current : target;
  }
}

final selectedSummaryMonthProvider =
    NotifierProvider<SelectedSummaryMonthNotifier, SummaryMonth>(
      SelectedSummaryMonthNotifier.new,
    );

typedef _DayRange = ({String start, String end});

final _rangeDiaryEntriesProvider =
    StreamProvider.family<List<DiaryEntry>, _DayRange>(
      (ref, range) => ref
          .watch(diaryEntriesDaoProvider)
          .watchRange(range.start, range.end),
    );

final _rangeDailyBasicsProvider =
    StreamProvider.family<List<DailyBasicsLog>, _DayRange>(
      (ref, range) => ref
          .watch(dailyBasicsDaoProvider)
          .watchRange(range.start, range.end),
    );

/// Live monthly Mood & Daily basics daily series, counts, and averages.
final monthMoodSummaryProvider =
    Provider.family<AsyncValue<MoodMonthSummary>, SummaryMonth>((ref, month) {
      final range = (start: month.startKey, end: month.endKey);
      final entriesAsync = ref.watch(_rangeDiaryEntriesProvider(range));
      final basicsAsync = ref.watch(_rangeDailyBasicsProvider(range));

      if (entriesAsync.hasError) {
        return AsyncValue.error(entriesAsync.error!, entriesAsync.stackTrace!);
      }
      if (basicsAsync.hasError) {
        return AsyncValue.error(basicsAsync.error!, basicsAsync.stackTrace!);
      }
      if (!entriesAsync.hasValue || !basicsAsync.hasValue) {
        return const AsyncValue.loading();
      }
      return AsyncValue.data(
        buildMoodMonthSummary(
          month: month,
          entries: entriesAsync.requireValue,
          basics: basicsAsync.requireValue,
        ),
      );
    });

typedef ThoughtSummaryKey = ({int thoughtId, SummaryMonth month});

/// Live monthly Belief rating & Exposure series, counts, and averages for one
/// thought.
final thoughtMonthSummaryProvider =
    Provider.family<AsyncValue<ThoughtMonthSummary>, ThoughtSummaryKey>((
      ref,
      key,
    ) {
      final ratingsAsync = ref.watch(ratingHistoryProvider(key.thoughtId));
      final exposuresAsync = ref.watch(
        exposuresForThoughtProvider(key.thoughtId),
      );

      if (ratingsAsync.hasError) {
        return AsyncValue.error(
          ratingsAsync.error!,
          ratingsAsync.stackTrace!,
        );
      }
      if (exposuresAsync.hasError) {
        return AsyncValue.error(
          exposuresAsync.error!,
          exposuresAsync.stackTrace!,
        );
      }
      if (!ratingsAsync.hasValue || !exposuresAsync.hasValue) {
        return const AsyncValue.loading();
      }
      return AsyncValue.data(
        buildThoughtMonthSummary(
          month: key.month,
          ratings: ratingsAsync.requireValue,
          exposures: exposuresAsync.requireValue,
        ),
      );
    });

/// Switches Summary to Thoughts with [thoughtId] chosen and the current month
/// selected.
void showThoughtInSummary(WidgetRef ref, int thoughtId) {
  final today = ref.read(summaryTodayProvider)();
  ref.read(selectedSummaryTypeProvider.notifier).select(SummaryType.thoughts);
  ref.read(selectedSummaryThoughtIdProvider.notifier).select(thoughtId);
  ref
      .read(selectedSummaryMonthProvider.notifier)
      .goTo(SummaryMonth.fromDate(today));
}
