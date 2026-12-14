import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_settings.dart';

part 'app_settings_dao.g.dart';

/// Reads and writes the small preferences of this phone. A setting is a key
/// and a text value; what a value means belongs to the feature that owns the
/// key. Nothing here is part of a Backup.
@DriftAccessor(tables: [AppSettings])
class AppSettingsDao extends DatabaseAccessor<AppDatabase>
    with _$AppSettingsDaoMixin {
  AppSettingsDao(super.attachedDatabase);

  /// The stored value of [key], or null while nothing is stored. Streams every
  /// change.
  Stream<String?> watchSetting(String key) {
    return (select(appSettings)..where((s) => s.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }

  /// Stores [value] under [key], replacing what was there.
  Future<void> saveSetting(String key, String value, {int? now}) {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, value: value, updatedAt: timestamp),
    );
  }

  /// Removes [key] if present.
  Future<void> deleteSetting(String key) async {
    await (delete(appSettings)..where((s) => s.key.equals(key))).go();
  }
}
