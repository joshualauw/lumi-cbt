import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/app_settings_dao.dart';
import '../../../db/database_provider.dart';
import '../logic/theme_choice.dart';

/// The app settings DAO of the app database.
final appSettingsDaoProvider = Provider<AppSettingsDao>(
  (ref) => ref.watch(databaseProvider).appSettingsDao,
);

/// The theme choice, live. It waits for the database to open, so before that
/// it has no value yet and the app uses System default.
final themeModeProvider = StreamProvider<ThemeMode>((ref) async* {
  final ready = ref.watch(databaseReadyProvider.future);
  final dao = ref.watch(appSettingsDaoProvider);
  await ready;
  yield* dao.watchSetting(themeModeKey).map(themeModeFromStored);
});

/// Saves [mode] as the theme choice. The app root is watching it, so the app
/// changes theme as soon as it is stored.
Future<void> setThemeMode(WidgetRef ref, ThemeMode mode) {
  return ref
      .read(appSettingsDaoProvider)
      .saveSetting(themeModeKey, storedThemeMode(mode));
}
