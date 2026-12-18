import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/daos/backup_dao.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/diary/providers/diary_providers.dart';
import 'package:lumi_cbt/features/diary/screens/diary_screen.dart';
import 'package:lumi_cbt/features/diary/widgets/day_cell.dart';
import 'package:lumi_cbt/features/settings/providers/storage_providers.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/backup_files.dart';
import '../../../helpers/fake_backup_file_service.dart';
import '../../../helpers/settings_test_app.dart';

/// Shows the Diary over the same database, to see what the user would see.
Future<void> _showDiary(SettingsTestApp app) async {
  // A new scope each time: a scope cannot change its overrides.
  await app.tester.pumpWidget(const SizedBox());
  await app.tester.pump(const Duration(seconds: 1));
  await app.tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(app.db),
        diaryClockProvider.overrideWithValue(() => DateTime(2026, 12, 9, 14)),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: const DiaryScreen()),
    ),
  );
  await app.settle();
}

Finder _cell(int day) => find.byWidgetPredicate(
  (w) => w is DayCell && w.date == DateTime(2026, 12, day),
);

void main() {
  Future<void> tap(SettingsTestApp app, String text) async {
    await app.tester.ensureVisible(find.text(text));
    await app.tester.tap(find.text(text));
    await app.settle();
  }

  // DB-009, DB-033, DV-012
  testWidgets('export, delete everything and import bring the diary back', (
    tester,
  ) async {
    final files = FakeBackupFileService();
    final app = await SettingsTestApp.pump(
      tester,
      files: files,
      now: DateTime(2026, 12, 9),
    );
    await tester.runAsync(() async {
      await app.db.diaryEntriesDao.saveEntry(
        day: '2026-12-08',
        mood: 4,
        text: 'Exam went well',
        now: 100,
      );
      await app.db.diaryEntriesDao.saveEntry(
        day: '2026-12-09',
        mood: 1,
        now: 200,
      );
    });

    await tap(app, 'Export data');
    await tap(app, 'Delete everything');
    await tap(app, 'Delete');

    await _showDiary(app);
    expect(find.byType(MoodPlaceholder), findsWidgets);
    for (final emoji in ['😊', '🙁']) {
      expect(find.text(emoji), findsNothing);
    }
    expect(find.text('Nothing written for this day.'), findsOneWidget);

    files.picks = pickedFile(files.savedText);
    final settings = await SettingsTestApp.pumpOn(tester, app.db, files);
    await tap(settings, 'Import data');
    await tap(settings, 'Replace');
    await _showDiary(settings);

    expect(
      find.descendant(of: _cell(8), matching: find.text('😊')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _cell(9), matching: find.text('🙁')),
      findsOneWidget,
    );
    final rows = await tester.runAsync(
      () => app.db.diaryEntriesDao.watchDay('2026-12-08').first,
    );
    expect(rows?.body, 'Exam went well');
    expect(rows?.createdAt, 100);
  });

  // DB-034
  testWidgets('Replace swaps the old diary for the file diary', (tester) async {
    final file = {
      ...backupMap(thoughts: 1),
      'diaryEntries': [
        {
          'id': 1,
          'day': '2026-12-03',
          'mood': 2,
          'text': 'From the file',
          'createdAt': 1,
          'updatedAt': 1,
        },
      ],
    };
    final files = FakeBackupFileService()..picks = pickedFile(file);
    final app = await SettingsTestApp.pump(tester, files: files);
    await tester.runAsync(
      () => app.db.diaryEntriesDao.saveEntry(day: '2026-12-08', mood: 4),
    );

    await tap(app, 'Import data');
    await tap(app, 'Replace');

    final snapshot = await tester.runAsync(() => app.db.backupDao.readAll());
    expect(snapshot!.diaryEntries.map((e) => e.day), ['2026-12-03']);
  });

  // DB-024
  testWidgets('a failing import keeps the old diary', (tester) async {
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
      () => app.db.diaryEntriesDao.saveEntry(day: '2026-12-08', mood: 4),
    );

    await tap(app, 'Import data');
    await tap(app, 'Replace');

    expect(find.text('Could not import the backup'), findsOneWidget);
    final snapshot = await tester.runAsync(() => app.db.backupDao.readAll());
    expect(snapshot!.diaryEntries.single.day, '2026-12-08');
  });
}

class _FailingBackupDao extends BackupDao {
  _FailingBackupDao(super.db);

  @override
  Future<void> replaceAll(DatabaseSnapshot snapshot) =>
      Future.error(StateError('disk full'));
}
