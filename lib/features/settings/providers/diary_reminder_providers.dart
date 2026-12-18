import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/database_provider.dart';
import '../logic/diary_reminder.dart';
import '../logic/diary_reminder_scheduler.dart';
import 'theme_providers.dart';

/// Singleton scheduler instance; initialized on app startup for notification
/// tap routing and overridden in tests.
final diaryReminderSchedulerProvider = Provider<DiaryReminderScheduler>(
  (ref) => LocalDiaryReminderScheduler(),
);

/// Live device-local Diary reminder preference from `app_settings`.
final diaryReminderProvider = StreamProvider<DiaryReminderSetting>((ref) async* {
  final ready = ref.watch(databaseReadyProvider.future);
  final dao = ref.watch(appSettingsDaoProvider);
  await ready;
  yield* dao
      .watchSetting(diaryReminderKey)
      .map(DiaryReminderSetting.decode);
});

/// Saves [setting] in `app_settings` and schedules or cancels the daily
/// exact notification to match.
Future<void> saveDiaryReminder(
  WidgetRef ref,
  DiaryReminderSetting setting,
) async {
  final dao = ref.read(appSettingsDaoProvider);
  final scheduler = ref.read(diaryReminderSchedulerProvider);
  await dao.saveSetting(diaryReminderKey, setting.encode());
  if (setting.enabled) {
    await scheduler.scheduleDaily(hour: setting.hour, minute: setting.minute);
  } else {
    await scheduler.cancel();
  }
}
