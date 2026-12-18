import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/settings/logic/diary_reminder.dart';
import 'package:lumi_cbt/features/settings/logic/diary_reminder_scheduler.dart';
import 'package:lumi_cbt/features/settings/providers/app_info_providers.dart';
import 'package:lumi_cbt/features/settings/providers/diary_reminder_providers.dart';
import 'package:lumi_cbt/features/settings/providers/storage_providers.dart';
import 'package:lumi_cbt/features/settings/providers/theme_providers.dart';
import 'package:lumi_cbt/features/settings/screens/settings_screen.dart';
import 'package:lumi_cbt/features/settings/widgets/notification_section.dart';
import 'package:lumi_cbt/features/settings/widgets/settings_tile.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class _FakeScheduler implements DiaryReminderScheduler {
  ReminderPermissionResult permissionResult = ReminderPermissionResult.granted;
  final List<(int, int)> scheduled = [];
  int cancelCount = 0;

  @override
  Future<void> initialize({VoidCallback? onTap}) async {}

  @override
  Future<ReminderPermissionResult> ensurePermissions() async =>
      permissionResult;

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    scheduled.add((hour, minute));
  }

  @override
  Future<void> cancel() async {
    cancelCount++;
  }
}

class _BusyStorageNotifier extends StorageActions {
  @override
  bool build() => true;
}

Future<void> _settleDb(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
  }
  await tester.pump(const Duration(milliseconds: 200));
}

Future<(AppDatabase, _FakeScheduler)> _pumpNotification(
  WidgetTester tester, {
  DiaryReminderSetting? initial,
  bool busy = false,
  bool use24h = false,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final scheduler = _FakeScheduler();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  if (initial != null) {
    await tester.runAsync(
      () => db.appSettingsDao.saveSetting(
        diaryReminderKey,
        initial.encode(),
        now: 1,
      ),
    );
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        databaseReadyProvider.overrideWith((ref) async {}),
        diaryReminderSchedulerProvider.overrideWithValue(scheduler),
        themeModeProvider.overrideWith((ref) => Stream.value(ThemeMode.system)),
        appVersionProvider.overrideWith((ref) async => '1.0.0'),
        if (busy) storageActionsProvider.overrideWith(_BusyStorageNotifier.new),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24h),
          child: child!,
        ),
        home: const SettingsScreen(),
      ),
    ),
  );
  await _settleDb(tester);
  return (db, scheduler);
}

void main() {
  // DR-001, DR-004
  testWidgets('Diary reminder defaults to Off with bell icon, touch target >= 48, and semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpNotification(tester);

    expect(find.text('Notification'), findsOneWidget);
    expect(find.text('Diary reminder'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

    final tileFinder = find.descendant(
      of: find.byType(NotificationSection),
      matching: find.byType(SettingsTile),
    );
    expect(tester.getSize(tileFinder).height, greaterThanOrEqualTo(48));
    expect(find.bySemanticsLabel('Diary reminder, Off'), findsOneWidget);

    handle.dispose();
  });

  // DR-002, DR-003
  testWidgets('shows formatted time when enabled and stays usable while Storage is busy', (
    tester,
  ) async {
    await _pumpNotification(
      tester,
      initial: const DiaryReminderSetting(enabled: true, hour: 21, minute: 0),
      busy: true,
    );

    expect(find.text('9:00 PM'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNotNull);
  });

  // DR-005, DR-006, DR-009, DR-010, DR-011, DR-012
  testWidgets('enabling picks time, cancelling leaves off, changing time reschedules, and turning off cancels', (
    tester,
  ) async {
    final (_, scheduler) = await _pumpNotification(tester, use24h: true);

    // Toggle on -> cancel picker -> stays Off.
    await tester.tap(find.byType(Switch));
    await _settleDb(tester);
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await _settleDb(tester);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(scheduler.scheduled, isEmpty);

    // Toggle on -> confirm default 20:00 -> turns On and schedules 20:00.
    await tester.tap(find.byType(Switch));
    await _settleDb(tester);
    await tester.tap(find.text('OK'));
    await _settleDb(tester);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.text('20:00'), findsOneWidget);
    expect(scheduler.scheduled, [(20, 0)]);

    // Tap tile while On -> enter 09:15 in text-input mode -> reschedules.
    await tester.tap(find.text('Diary reminder'));
    await _settleDb(tester);
    await tester.tap(find.byTooltip('Switch to text input mode'));
    await tester.pump();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '09');
    await tester.enterText(fields.at(1), '15');
    await tester.tap(find.text('OK'));
    await _settleDb(tester);
    expect(find.text('09:15'), findsOneWidget);
    expect(scheduler.scheduled, [(20, 0), (9, 15)]);

    // Tap tile while On -> Cancel -> keeps 09:15.
    await tester.tap(find.text('Diary reminder'));
    await _settleDb(tester);
    await tester.tap(find.text('Cancel'));
    await _settleDb(tester);
    expect(find.text('09:15'), findsOneWidget);

    // Turn Off -> cancels notification and shows Off.
    await tester.tap(find.byType(Switch));
    await _settleDb(tester);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(find.text('Off'), findsOneWidget);
    expect(scheduler.cancelCount, 1);

    // Turn back On -> picker remembers 09:15.
    await tester.tap(find.byType(Switch));
    await _settleDb(tester);
    await tester.tap(find.text('OK'));
    await _settleDb(tester);
    expect(find.text('09:15'), findsOneWidget);
    expect(scheduler.scheduled.last, (9, 15));
  });

  // DR-007, DR-008
  testWidgets('permission denial keeps switch Off and shows calm message', (
    tester,
  ) async {
    final (_, scheduler) = await _pumpNotification(tester);

    scheduler.permissionResult = ReminderPermissionResult.notificationDenied;
    await tester.tap(find.byType(Switch));
    await _settleDb(tester);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(
      find.text('Turn on notifications in system settings to use Diary reminder.'),
      findsOneWidget,
    );
    expect(scheduler.scheduled, isEmpty);

    ScaffoldMessenger.of(
      tester.element(find.byType(NotificationSection)),
    ).clearSnackBars();
    await tester.pump();

    scheduler.permissionResult = ReminderPermissionResult.exactAlarmDenied;
    await tester.tap(find.byType(Switch));
    await _settleDb(tester);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(
      find.text('Allow exact alarms in system settings to set an exact reminder time.'),
      findsOneWidget,
    );
    expect(scheduler.scheduled, isEmpty);
  });
}
