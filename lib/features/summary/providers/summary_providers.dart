import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/app_database.dart';
import '../../diary/providers/diary_providers.dart';
import '../logic/mood_summary.dart';
import '../logic/summary_period.dart';

/// Clock used by Summary to determine the current month and week. Tests
/// override this to fix "today".
final summaryTodayProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Currently selected month in Summary. Defaults to the current month.
class SelectedSummaryMonthNotifier extends Notifier<SummaryMonth> {
  @override
  SummaryMonth build() => SummaryMonth.fromDate(ref.watch(summaryTodayProvider)());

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

/// Currently selected Monday–Sunday week inside [selectedSummaryMonthProvider].
/// Resets whenever the selected month changes (current week for current month,
/// first week for past months).
class SelectedSummaryWeekNotifier extends Notifier<SummaryWeek> {
  @override
  SummaryWeek build() {
    final month = ref.watch(selectedSummaryMonthProvider);
    final today = ref.watch(summaryTodayProvider)();
    return month.defaultWeek(today);
  }

  List<SummaryWeek> _allowedWeeks() {
    final month = ref.read(selectedSummaryMonthProvider);
    final today = ref.read(summaryTodayProvider)();
    return month.weeks(maxDay: month.isCurrentMonth(today) ? today : null);
  }

  void previousWeek() {
    final weeks = _allowedWeeks();
    final idx = weeks.indexOf(state);
    if (idx > 0) {
      state = weeks[idx - 1];
    }
  }

  void nextWeek() {
    final weeks = _allowedWeeks();
    final idx = weeks.indexOf(state);
    if (idx >= 0 && idx < weeks.length - 1) {
      state = weeks[idx + 1];
    }
  }
}

final selectedSummaryWeekProvider =
    NotifierProvider<SelectedSummaryWeekNotifier, SummaryWeek>(
      SelectedSummaryWeekNotifier.new,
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

/// Live monthly Mood & Daily basics counts and averages for [month].
final monthMoodStatsProvider =
    Provider.family<AsyncValue<MoodMonthStats>, SummaryMonth>((ref, month) {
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
        buildMoodMonthStats(
          month: month,
          entries: entriesAsync.requireValue,
          basics: basicsAsync.requireValue,
        ),
      );
    });

/// Live 7-day Mood & Daily basics trend points for [week].
final weekMoodTrendProvider =
    Provider.family<AsyncValue<MoodWeekTrend>, SummaryWeek>((ref, week) {
      final range = (start: week.startKey, end: week.endKey);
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
        buildMoodWeekTrend(
          week: week,
          entries: entriesAsync.requireValue,
          basics: basicsAsync.requireValue,
        ),
      );
    });
