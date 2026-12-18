import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/app/lumi_app.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/diary/providers/diary_providers.dart';
import 'package:lumi_cbt/features/diary/screens/diary_screen.dart';
import 'package:lumi_cbt/features/settings/logic/diary_reminder.dart';
import 'package:lumi_cbt/features/settings/logic/diary_reminder_scheduler.dart';
import 'package:lumi_cbt/features/settings/providers/app_info_providers.dart';
import 'package:lumi_cbt/features/settings/providers/diary_reminder_providers.dart';
import 'package:lumi_cbt/features/settings/providers/theme_providers.dart';
import 'package:lumi_cbt/features/summary/logic/mood_summary.dart';
import 'package:lumi_cbt/features/summary/providers/summary_providers.dart';
import 'package:lumi_cbt/features/thoughts/providers/thought_providers.dart';
import 'package:material_ui/material_ui.dart';

class _FakeScheduler implements DiaryReminderScheduler {
  VoidCallback? onTap;
  final List<(int, int)> scheduled = [];
  int cancelCount = 0;

  @override
  Future<void> initialize({VoidCallback? onTap}) async {
    this.onTap = onTap;
  }

  @override
  Future<ReminderPermissionResult> ensurePermissions() async =>
      ReminderPermissionResult.granted;

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    scheduled.add((hour, minute));
  }

  @override
  Future<void> cancel() async {
    cancelCount++;
  }
}

Future<T> _waitFor<T>(
  WidgetTester tester,
  AsyncValue<T> Function() read,
  bool Function(T value) predicate,
) async {
  for (var i = 0; i < 40; i++) {
    final current = read();
    if (current.hasValue && predicate(current.requireValue)) {
      return current.requireValue;
    }
    await tester.pump(const Duration(milliseconds: 25));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
  }
  return read().requireValue;
}

void main() {
  // DR-005, DR-009, DR-011, DR-012
  testWidgets('saveDiaryReminder persists setting and calls scheduler on enable, change, and disable', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final scheduler = _FakeScheduler();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        databaseReadyProvider.overrideWith((ref) async {}),
        diaryReminderSchedulerProvider.overrideWithValue(scheduler),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final sub = container.listen(diaryReminderProvider, (_, _) {});
    addTearDown(sub.close);

    final initial = await _waitFor(
      tester,
      () => container.read(diaryReminderProvider),
      (v) => !v.enabled,
    );
    expect(initial, const DiaryReminderSetting(enabled: false, hour: 20, minute: 0));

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

    // Enable at 20:30.
    await tester.runAsync(
      () => saveDiaryReminder(
        capturedRef,
        const DiaryReminderSetting(enabled: true, hour: 20, minute: 30),
      ),
    );
    final enabled = await _waitFor(
      tester,
      () => container.read(diaryReminderProvider),
      (v) => v.enabled,
    );
    expect(enabled, const DiaryReminderSetting(enabled: true, hour: 20, minute: 30));
    expect(scheduler.scheduled, [(20, 30)]);

    // Change time to 09:15.
    await tester.runAsync(
      () => saveDiaryReminder(
        capturedRef,
        const DiaryReminderSetting(enabled: true, hour: 9, minute: 15),
      ),
    );
    final changed = await _waitFor(
      tester,
      () => container.read(diaryReminderProvider),
      (v) => v.hour == 9,
    );
    expect(changed.minute, 15);
    expect(scheduler.scheduled, [(20, 30), (9, 15)]);

    // Turn off while keeping last chosen time (09:15).
    await tester.runAsync(
      () => saveDiaryReminder(
        capturedRef,
        changed.copyWith(enabled: false),
      ),
    );
    final disabled = await _waitFor(
      tester,
      () => container.read(diaryReminderProvider),
      (v) => !v.enabled,
    );
    expect(disabled, const DiaryReminderSetting(enabled: false, hour: 9, minute: 15));
    expect(scheduler.cancelCount, 1);
  });

  // DR-015
  testWidgets('tapping the notification navigates to Diary from another area', (
    tester,
  ) async {
    final scheduler = _FakeScheduler();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseReadyProvider.overrideWith((ref) async {}),
          themeModeProvider.overrideWith((ref) => Stream.value(ThemeMode.system)),
          thoughtsProvider.overrideWith((ref) => Stream.value(const [])),
          monthEntriesProvider.overrideWith((ref, key) => Stream.value(const {})),
          sleepTimerStartedAtProvider.overrideWith((ref) => Stream.value(null)),
          monthMoodSummaryProvider.overrideWith(
            (ref, month) => AsyncValue.data(
              buildMoodMonthSummary(
                month: month,
                entries: const [],
                basics: const [],
              ),
            ),
          ),
          appVersionProvider.overrideWith((ref) async => '1.0.0'),
          diaryReminderProvider.overrideWith(
            (ref) => Stream.value(const DiaryReminderSetting()),
          ),
          diaryReminderSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const LumiApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Settings.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(DiaryScreen), findsNothing);

    // Simulate notification tap.
    scheduler.onTap?.call();
    await tester.pumpAndSettle();
    expect(find.byType(DiaryScreen), findsOneWidget);
  });
}
