import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/settings/widgets/settings_tile.dart';
import 'package:lumi_cbt/features/settings/widgets/storage_section.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_backup_file_service.dart';
import '../../../helpers/settings_test_app.dart';

void main() {
  final now = DateTime(2026, 12, 9, 10);

  Future<void> tapExport(SettingsTestApp app) async {
    await app.tester.tap(find.text('Export data'));
    await app.settle();
  }

  // DB-001, DB-002
  testWidgets('export suggests a dated name, saves, and says so', (
    tester,
  ) async {
    final app = await SettingsTestApp.pump(tester, now: now);
    await tester.runAsync(
      () => app.db.thoughtsDao.createThought(
        priority: ThoughtPriority.medium,
        situation: 'At school',
        anxiousThought: 'I will fail',
        rating: 7,
      ),
    );

    await tapExport(app);

    expect(app.files.savedNames, ['lumi-backup-2026-12-09.json']);
    final file = jsonDecode(app.files.savedText) as Map<String, Object?>;
    expect(file['app'], 'lumi');
    expect((file['thoughts']! as List<Object?>), hasLength(1));
    expect(find.text('Backup saved'), findsOneWidget);
  });

  // DB-003
  testWidgets('closing the save dialog saves nothing and shows nothing', (
    tester,
  ) async {
    final files = FakeBackupFileService()..saves = false;
    final app = await SettingsTestApp.pump(tester, now: now, files: files);

    await tapExport(app);

    expect(files.savedNames, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  // DB-004
  testWidgets('a failing save shows a message and keeps the data', (
    tester,
  ) async {
    final files = FakeBackupFileService()..failWith = StateError('disk full');
    final app = await SettingsTestApp.pump(tester, now: now, files: files);
    await tester.runAsync(
      () => app.db.thoughtsDao.createThought(
        priority: ThoughtPriority.low,
        situation: 's',
        anxiousThought: 't',
        rating: 3,
      ),
    );

    await tapExport(app);

    expect(find.text('Could not save the backup'), findsOneWidget);
    final thoughts = await tester.runAsync(
      () => app.db.select(app.db.thoughts).get(),
    );
    expect(thoughts, hasLength(1));
  });

  // DB-005
  testWidgets('an export leaves the stored data as it was', (tester) async {
    final app = await SettingsTestApp.pump(tester, now: now);
    await tester.runAsync(
      () => app.db.thoughtsDao.createThought(
        priority: ThoughtPriority.high,
        situation: 's',
        anxiousThought: 't',
        rating: 3,
        now: 1000,
      ),
    );
    final before = await tester.runAsync(() => app.db.backupDao.readAll());

    await tapExport(app);
    final after = await tester.runAsync(() => app.db.backupDao.readAll());

    expect(after!.thoughts, before!.thoughts);
    expect(after.beliefRatings, before.beliefRatings);
  });

  // SE-010, SE-011
  testWidgets('the actions are disabled with a progress bar while exporting', (
    tester,
  ) async {
    final files = FakeBackupFileService()..gate = Completer<void>();
    final app = await SettingsTestApp.pump(tester, now: now, files: files);

    await tester.tap(find.text('Export data'));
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

    files.gate!.complete();
    await app.settle();

    expect(find.byType(LinearProgressIndicator), findsNothing);
    final export = tester.widget<SettingsTile>(
      find.widgetWithText(SettingsTile, 'Export data'),
    );
    expect(export.onTap, isNotNull);
  });
}
