import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/app_database.dart';
import '../../diary/providers/diary_providers.dart';
import '../logic/mood_summary.dart';
import '../logic/summary_period.dart';

/// Clock used by Summary to determine the current month. Tests override this
/// to fix "today".
final summaryTodayProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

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
