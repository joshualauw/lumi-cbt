import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/settings/logic/backup_codec.dart';
import 'package:lumi_cbt/features/settings/logic/theme_choice.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.thoughtsDao.createThought(
      priority: ThoughtPriority.low,
      situation: 'a',
      anxiousThought: 'b',
      rating: 5,
      now: 100,
    );
    await db.appSettingsDao.saveSetting(themeModeKey, 'dark');
  });
  tearDown(() => db.close());

  Future<String?> theme() => db.appSettingsDao.watchSetting(themeModeKey).first;

  // DB-055
  test('an export holds no theme choice', () async {
    final text = encodeBackup(await db.backupDao.readAll(), DateTime(2026));

    expect(text, isNot(contains('theme')));
    expect(text, isNot(contains('app_settings')));
    expect(text, isNot(contains('dark')));
  });

  // DB-056
  test('an import leaves the theme choice as it is', () async {
    final snapshot = decodeBackup(
      encodeBackup(await db.backupDao.readAll(), DateTime(2026)),
    );

    await db.backupDao.replaceAll(snapshot);

    expect(await theme(), 'dark');
  });

  // DV-014
  test('Delete everything leaves the theme choice as it is', () async {
    await db.backupDao.deleteAll();

    expect(await db.select(db.thoughts).get(), isEmpty);
    expect(await theme(), 'dark');
  });
}
