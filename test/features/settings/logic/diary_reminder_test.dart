import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/backup_dao.dart';
import 'package:lumi_cbt/features/settings/logic/backup_codec.dart';
import 'package:lumi_cbt/features/settings/logic/diary_reminder.dart';

void main() {
  test('DiaryReminderSetting defaults, encodes, and decodes safely', () {
    expect(
      DiaryReminderSetting.decode(null),
      const DiaryReminderSetting(enabled: false, hour: 20, minute: 0),
    );

    const enabled = DiaryReminderSetting(enabled: true, hour: 9, minute: 5);
    expect(enabled.encode(), '1:09:05');
    expect(DiaryReminderSetting.decode(enabled.encode()), enabled);

    const disabled = DiaryReminderSetting(enabled: false, hour: 21, minute: 30);
    expect(disabled.encode(), '0:21:30');
    expect(DiaryReminderSetting.decode(disabled.encode()), disabled);

    for (final bad in ['', '1:20', '2:20:00', '1:24:00', '1:12:60', 'x:y:z']) {
      expect(
        DiaryReminderSetting.decode(bad),
        const DiaryReminderSetting(enabled: false, hour: 20, minute: 0),
      );
    }
  });

  // DR-013, DR-014
  test('diary_reminder in app_settings is excluded from Backup and kept across Delete everything', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    const setting = DiaryReminderSetting(enabled: true, hour: 21, minute: 15);
    await db.appSettingsDao.saveSetting(
      diaryReminderKey,
      setting.encode(),
      now: 1,
    );

    // Export omits app_settings.
    final snapshot = await db.backupDao.readAll();
    final json = encodeBackup(snapshot, DateTime.utc(2026, 12, 18));
    expect(json.contains('diary_reminder'), isFalse);
    expect(json.contains('appSettings'), isFalse);

    // Import replaces user data without touching app_settings.
    await db.backupDao.replaceAll(
      const DatabaseSnapshot(
        thoughts: [],
        beliefRatings: [],
        exerciseRecords: [],
      ),
    );
    expect(
      DiaryReminderSetting.decode(
        await db.appSettingsDao.watchSetting(diaryReminderKey).first,
      ),
      setting,
    );

    // Delete everything leaves app_settings untouched.
    await db.backupDao.deleteAll();
    expect(
      DiaryReminderSetting.decode(
        await db.appSettingsDao.watchSetting(diaryReminderKey).first,
      ),
      setting,
    );
  });
}
