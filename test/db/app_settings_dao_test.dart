import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('nothing stored reads as null', () async {
    expect(await db.appSettingsDao.watchSetting('theme_mode').first, isNull);
  });

  // AT-008
  test('a saved value is streamed', () async {
    await db.appSettingsDao.saveSetting('theme_mode', 'dark');

    expect(await db.appSettingsDao.watchSetting('theme_mode').first, 'dark');
  });

  test('saving again replaces the value and keeps one row', () async {
    await db.appSettingsDao.saveSetting('theme_mode', 'dark', now: 1000);
    await db.appSettingsDao.saveSetting('theme_mode', 'light', now: 2000);

    expect(await db.appSettingsDao.watchSetting('theme_mode').first, 'light');
    final rows = await db.select(db.appSettings).get();
    expect(rows, hasLength(1));
    expect(rows.single.updatedAt, 2000);
  });

  test('two keys do not touch each other', () async {
    await db.appSettingsDao.saveSetting('theme_mode', 'dark');
    await db.appSettingsDao.saveSetting('other', 'x');
    await db.appSettingsDao.saveSetting('other', 'y');

    expect(await db.appSettingsDao.watchSetting('theme_mode').first, 'dark');
    expect(await db.appSettingsDao.watchSetting('other').first, 'y');
  });

  test('the stream follows a change', () async {
    final seen = <String?>[];
    final sub = db.appSettingsDao.watchSetting('theme_mode').listen(seen.add);
    await pumpEventQueue();
    await db.appSettingsDao.saveSetting('theme_mode', 'light');
    await pumpEventQueue();
    await db.appSettingsDao.saveSetting('theme_mode', 'dark');
    await pumpEventQueue();
    await sub.cancel();

    expect(seen, [null, 'light', 'dark']);
  });
}
