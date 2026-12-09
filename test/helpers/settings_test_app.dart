import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/settings/providers/storage_providers.dart';
import 'package:lumi_cbt/features/settings/screens/settings_screen.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_backup_file_service.dart';

/// The Settings screen over an in-memory database and a fake file service,
/// for tests of the Storage actions.
class SettingsTestApp {
  SettingsTestApp._(this.tester, this.db, this.files);

  final WidgetTester tester;
  final AppDatabase db;
  final FakeBackupFileService files;

  static Future<SettingsTestApp> pump(
    WidgetTester tester, {
    DateTime? now,
    FakeBackupFileService? files,
    List<Override> overrides = const [],
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    final fake = files ?? FakeBackupFileService();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          backupFileServiceProvider.overrideWithValue(fake),
          if (now != null) storageClockProvider.overrideWithValue(() => now),
          ...overrides,
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const SettingsScreen(),
        ),
      ),
    );
    final app = SettingsTestApp._(tester, db, fake);
    await app.settle();
    return app;
  }

  /// The Settings screen again over an existing database, after another
  /// screen was shown. The caller's first app still closes the database.
  static Future<SettingsTestApp> pumpOn(
    WidgetTester tester,
    AppDatabase db,
    FakeBackupFileService files,
  ) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          backupFileServiceProvider.overrideWithValue(files),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const SettingsScreen(),
        ),
      ),
    );
    final app = SettingsTestApp._(tester, db, files);
    await app.settle();
    return app;
  }

  /// Lets database and file work finish: fixed fake time with real time in
  /// between, never `pumpAndSettle` while a progress bar can show.
  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    await tester.pump(const Duration(milliseconds: 500));
  }
}
