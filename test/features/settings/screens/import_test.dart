import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/daos/backup_dao.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/settings/providers/storage_providers.dart';
import 'package:lumi_cbt/features/settings/widgets/settings_tile.dart';
import 'package:lumi_cbt/features/settings/widgets/storage_section.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/backup_files.dart';
import '../../../helpers/fake_backup_file_service.dart';
import '../../../helpers/settings_test_app.dart';

void main() {
  const fileName = 'lumi-backup-2026-12-09.json';

  Future<SettingsTestApp> open(
    WidgetTester tester, {
    Object? file,
    FakeBackupFileService? files,
  }) async {
    final fake = files ?? FakeBackupFileService();
    if (file != null) fake.picks = pickedFile(file);
    final app = await SettingsTestApp.pump(tester, files: fake);
    await tester.runAsync(
      () => app.db.thoughtsDao.createThought(
        priority: ThoughtPriority.low,
        situation: 'Existing',
        anxiousThought: 'Existing thought',
        rating: 3,
        now: 1,
      ),
    );
    return app;
  }

  Future<void> tapImport(SettingsTestApp app) async {
    await app.tester.tap(find.text('Import data'));
    await app.settle();
  }

  Future<List<String>> thoughtTexts(SettingsTestApp app) async {
    final snapshot = await app.tester.runAsync(
      () => app.db.backupDao.readAll(),
    );
    return [for (final t in snapshot!.thoughts) t.anxiousThought];
  }

  // DB-015
  testWidgets('closing the file dialog does nothing', (tester) async {
    final app = await open(tester);

    await tapImport(app);

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(await thoughtTexts(app), ['Existing thought']);
  });

  // DB-010, DB-011, DB-012, DB-013, DB-014
  for (final (name, content, message) in [
    ('not JSON', 'hello', 'This is not a Lumi backup file'),
    ('no lumi marker', '{"thoughts": []}', 'This is not a Lumi backup file'),
    (
      'a newer version',
      {...backupMap(thoughts: 1), 'formatVersion': 2},
      'This backup was made by a newer version of Lumi',
    ),
    (
      'damaged data',
      {...backupMap(thoughts: 1), 'beliefRatings': 'oops'},
      'This backup file is damaged',
    ),
  ]) {
    testWidgets('a file that is $name shows a message and changes nothing', (
      tester,
    ) async {
      final app = await open(tester, file: content);

      await tapImport(app);

      expect(find.text(message), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(await thoughtTexts(app), ['Existing thought']);
    });
  }

  // DB-016, DB-017
  testWidgets('a good file asks first, naming the file and the thoughts', (
    tester,
  ) async {
    final app = await open(tester, file: backupMap());

    await tapImport(app);

    expect(find.text('Replace everything?'), findsOneWidget);
    expect(
      find.text(
        'Your current data will be replaced by the 12 thoughts in $fileName. '
        'This cannot be undone.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Replace'), findsOneWidget);
    expect(await thoughtTexts(app), ['Existing thought']);
  });

  // DB-018, DB-019
  testWidgets('Cancel, tapping outside and Back change nothing', (
    tester,
  ) async {
    final app = await open(tester, file: backupMap());

    await tapImport(app);
    await tester.tap(find.text('Cancel'));
    await app.settle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(await thoughtTexts(app), ['Existing thought']);

    await tapImport(app);
    await tester.tapAt(const Offset(5, 5));
    await app.settle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(await thoughtTexts(app), ['Existing thought']);

    await tapImport(app);
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(await thoughtTexts(app), ['Existing thought']);
  });

  // DB-020, DB-021, DB-022, DB-023
  testWidgets('Replace loads exactly the file and says how many', (
    tester,
  ) async {
    final app = await open(tester, file: backupMap());

    await tapImport(app);
    await tester.tap(find.text('Replace'));
    await app.settle();

    expect(find.text('Imported 12 thoughts'), findsOneWidget);
    final snapshot = await tester.runAsync(() => app.db.backupDao.readAll());
    expect(snapshot!.thoughts, hasLength(12));
    expect(
      snapshot.thoughts.any((t) => t.anxiousThought == 'Existing thought'),
      isFalse,
    );
    expect(snapshot.exerciseRecords.single.exercise, 'detective');
    final ratings = await tester.runAsync(
      () => app.db.thoughtsDao.watchRatings(1).first,
    );
    expect(ratings!.map((r) => r.value), [4, 7]);
  });

  // DB-025, DB-026
  testWidgets('an older file with happenedAt and unknown fields imports', (
    tester,
  ) async {
    final app = await open(tester, file: oldBackupMap());

    await tapImport(app);
    await tester.tap(find.text('Replace'));
    await app.settle();

    expect(find.text('Imported 3 thoughts'), findsOneWidget);
    final snapshot = await tester.runAsync(() => app.db.backupDao.readAll());
    expect(snapshot!.thoughts, hasLength(3));
    // Each thought carries its saved time, as before.
    expect(snapshot.thoughts.map((t) => t.createdAt), [1001, 1002, 1003]);
  });

  // DB-030
  testWidgets('Replace swaps the coping methods with those in the file', (
    tester,
  ) async {
    final app = await open(tester, file: backupMap(thoughts: 2, items: 2));
    await tester.runAsync(
      () => app.db.supplementItemsDao.addItem(
        supplement: 'coping_kit',
        title: 'Old method',
      ),
    );

    await tapImport(app);
    await tester.tap(find.text('Replace'));
    await app.settle();

    final snapshot = await tester.runAsync(() => app.db.backupDao.readAll());
    expect(snapshot!.supplementItems.map((i) => i.title).toSet(), {
      'Imported method 1',
      'Imported method 2',
    });
  });

  // DB-027
  testWidgets('a backup without the coping methods list leaves the kit empty', (
    tester,
  ) async {
    final app = await open(tester, file: backupMap(thoughts: 2));
    await tester.runAsync(
      () => app.db.supplementItemsDao.addItem(
        supplement: 'coping_kit',
        title: 'Old method',
      ),
    );

    await tapImport(app);
    await tester.tap(find.text('Replace'));
    await app.settle();

    expect(find.text('Imported 2 thoughts'), findsOneWidget);
    final snapshot = await tester.runAsync(() => app.db.backupDao.readAll());
    expect(snapshot!.supplementItems, isEmpty);
  });

  testWidgets('one thought is reported in the singular', (tester) async {
    final app = await open(tester, file: backupMap(thoughts: 1));

    await tapImport(app);
    await tester.tap(find.text('Replace'));
    await app.settle();

    expect(find.text('Imported 1 thought'), findsOneWidget);
  });

  // DB-024
  testWidgets('a failing replace keeps the old data and says so', (
    tester,
  ) async {
    final files = FakeBackupFileService()..picks = pickedFile(backupMap());
    final app = await SettingsTestApp.pump(
      tester,
      files: files,
      overrides: [
        backupDaoProvider.overrideWith(
          (ref) => _FailingBackupDao(ref.watch(databaseProvider)),
        ),
      ],
    );
    await tester.runAsync(
      () => app.db.thoughtsDao.createThought(
        priority: ThoughtPriority.low,
        situation: 's',
        anxiousThought: 'Existing thought',
        rating: 3,
        now: 1,
      ),
    );

    await tapImport(app);
    await tester.tap(find.text('Replace'));
    await app.settle();

    expect(find.text('Could not import the backup'), findsOneWidget);
    expect(await thoughtTexts(app), ['Existing thought']);
  });

  // SE-010, SE-011
  testWidgets('the actions are disabled while an import is running', (
    tester,
  ) async {
    final files = FakeBackupFileService()..pickGate = Completer<void>();
    final app = await open(tester, files: files);

    await tester.tap(find.text('Import data'));
    await app.settle();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    final storageTiles = find.descendant(
      of: find.byType(StorageSection),
      matching: find.byType(SettingsTile),
    );
    expect(storageTiles, findsNWidgets(3));
    for (final tile in tester.widgetList<SettingsTile>(storageTiles)) {
      expect(tile.onTap, isNull);
    }
    // SE-016: the Theme tile is not part of the busy rule.
    expect(
      tester
          .widget<SettingsTile>(find.widgetWithText(SettingsTile, 'Theme'))
          .onTap,
      isNotNull,
    );

    files.pickGate!.complete();
    await app.settle();

    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}

class _FailingBackupDao extends BackupDao {
  _FailingBackupDao(super.db);

  @override
  Future<void> replaceAll(DatabaseSnapshot snapshot) =>
      Future.error(StateError('disk full'));
}
