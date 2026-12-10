import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/settings/logic/theme_choice.dart';
import 'package:lumi_cbt/features/settings/providers/theme_providers.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  ProviderContainer scope({Future<void> Function(Ref ref)? ready}) {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        databaseReadyProvider.overrideWith(ready ?? (ref) async {}),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<ThemeMode> current(ProviderContainer c) async {
    // Keep the provider alive while the first value arrives.
    final sub = c.listen(themeModeProvider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    return c.read(themeModeProvider).requireValue;
  }

  // AT-007
  test('a fresh database gives System default', () async {
    expect(await current(scope()), ThemeMode.system);
  });

  test('before the database is ready there is no value yet', () async {
    final gate = Completer<void>();
    final container = scope(ready: (ref) => gate.future);
    final sub = container.listen(themeModeProvider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();

    expect(container.read(themeModeProvider).hasValue, isFalse);

    gate.complete();
    await pumpEventQueue();
    expect(container.read(themeModeProvider).value, ThemeMode.system);
  });

  // AT-008
  test('a saved choice arrives on the stream and follows changes', () async {
    final container = scope();
    expect(await current(container), ThemeMode.system);

    await db.appSettingsDao.saveSetting(themeModeKey, 'dark');
    await pumpEventQueue();
    expect(container.read(themeModeProvider).value, ThemeMode.dark);

    await db.appSettingsDao.saveSetting(themeModeKey, 'light');
    await pumpEventQueue();
    expect(container.read(themeModeProvider).value, ThemeMode.light);
  });

  // AT-008
  test('a choice survives a new scope over the same database', () async {
    await db.appSettingsDao.saveSetting(themeModeKey, 'dark');

    expect(await current(scope()), ThemeMode.dark);
  });

  // AT-009
  test('an unknown stored value is System default', () async {
    await db.appSettingsDao.saveSetting(themeModeKey, 'purple');

    expect(await current(scope()), ThemeMode.system);
  });
}
