import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/app_database.dart';
import '../../../db/daos/daily_basics_dao.dart';
import '../../../db/daos/diary_entries_dao.dart';
import '../../../db/database_provider.dart';
import '../logic/diary_day.dart';

/// The diary entries DAO of the app database.
final diaryEntriesDaoProvider = Provider<DiaryEntriesDao>(
  (ref) => ref.watch(databaseProvider).diaryEntriesDao,
);

/// The daily basics DAO of the app database.
final dailyBasicsDaoProvider = Provider<DailyBasicsDao>(
  (ref) => ref.watch(databaseProvider).dailyBasicsDao,
);

/// What time it is. Tests override this to fix "today".
final diaryClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// A year and month, the key of [monthEntriesProvider].
typedef YearMonth = ({int year, int month});

/// The entries of one month, keyed by day (`YYYY-MM-DD`). Updates itself after
/// a write.
final monthEntriesProvider =
    StreamProvider.family<Map<String, DiaryEntry>, YearMonth>(
      (ref, key) => ref
          .watch(diaryEntriesDaoProvider)
          .watchMonth(key.year, key.month)
          .map((list) => {for (final e in list) e.day: e}),
    );

/// The entry of one day, or null when it has none.
final dayEntryProvider = StreamProvider.family<DiaryEntry?, String>(
  (ref, day) => ref.watch(diaryEntriesDaoProvider).watchDay(day),
);

/// The daily basics log of one day, or null when nothing is logged.
final dayDailyBasicsProvider = StreamProvider.family<DailyBasicsLog?, String>(
  (ref, day) => ref.watch(dailyBasicsDaoProvider).watchDay(day),
);

const String sleepTimerStartedAtKey = 'sleep_timer_started_at';

/// Active sleep session start time in epoch milliseconds, or null when idle.
final sleepTimerStartedAtProvider = StreamProvider<int?>((ref) {
  final dao = ref.watch(databaseProvider).appSettingsDao;
  return dao
      .watchSetting(sleepTimerStartedAtKey)
      .map((raw) => raw == null ? null : int.tryParse(raw));
});

/// Persists [nowMs] as the active sleep timer start time.
Future<void> saveSleepTimerStartedAt(WidgetRef ref, int nowMs) {
  return ref
      .read(databaseProvider)
      .appSettingsDao
      .saveSetting(sleepTimerStartedAtKey, nowMs.toString(), now: nowMs);
}

/// Clears any active sleep timer start time.
Future<void> clearSleepTimerStartedAt(WidgetRef ref) {
  return ref
      .read(databaseProvider)
      .appSettingsDao
      .deleteSetting(sleepTimerStartedAtKey);
}

/// Which month the calendar shows and which day is selected.
class DiaryView {
  const DiaryView({
    required this.year,
    required this.month,
    required this.selected,
  });

  final int year;
  final int month;

  /// The selected day, at midnight.
  final DateTime selected;
}

/// Holds the calendar's view: opens on the current month with today selected.
class DiaryViewController extends Notifier<DiaryView> {
  DateTime get _today {
    final now = ref.read(diaryClockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  DiaryView build() {
    final today = _today;
    return DiaryView(year: today.year, month: today.month, selected: today);
  }

  bool get _onCurrentMonth =>
      state.year == _today.year && state.month == _today.month;

  /// Steps back one month. The selected day stays.
  void previousMonth() {
    final (year, month) = state.month == 1
        ? (state.year - 1, 12)
        : (state.year, state.month - 1);
    state = DiaryView(year: year, month: month, selected: state.selected);
  }

  /// Steps forward one month, never past the current one.
  void nextMonth() {
    if (_onCurrentMonth) return;
    final (year, month) = state.month == 12
        ? (state.year + 1, 1)
        : (state.year, state.month + 1);
    state = DiaryView(year: year, month: month, selected: state.selected);
  }

  /// Selects [day] unless it is after today.
  void selectDay(DateTime day) {
    if (day.isAfter(_today)) return;
    state = DiaryView(
      year: state.year,
      month: state.month,
      selected: DateTime(day.year, day.month, day.day),
    );
  }

  /// Shows [day]'s month with [day] selected, so its entry and exposures are
  /// in view. Does nothing for a day after today.
  void showDay(DateTime day) {
    if (day.isAfter(_today)) return;
    state = DiaryView(
      year: day.year,
      month: day.month,
      selected: DateTime(day.year, day.month, day.day),
    );
  }

  /// Shows the current month with today selected.
  void goToToday() => state = build();

  /// The key of the selected day.
  String get selectedKey => dayKey(state.selected);
}

final diaryViewProvider = NotifierProvider<DiaryViewController, DiaryView>(
  DiaryViewController.new,
);
