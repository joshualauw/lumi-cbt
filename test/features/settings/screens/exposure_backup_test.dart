import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/daos/backup_dao.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/diary/providers/diary_providers.dart';
import 'package:lumi_cbt/features/diary/screens/diary_screen.dart';
import 'package:lumi_cbt/features/diary/widgets/day_cell.dart';
import 'package:lumi_cbt/features/exposures/widgets/exposures_card.dart';
import 'package:lumi_cbt/features/exposures/widgets/thought_exposures_section.dart';
import 'package:lumi_cbt/features/settings/providers/storage_providers.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/backup_files.dart';
import '../../../helpers/fake_backup_file_service.dart';
import '../../../helpers/settings_test_app.dart';

/// Shows [home] over the same database, in a fresh scope: a scope cannot change
/// its overrides.
Future<void> _show(SettingsTestApp app, Widget home) async {
  await app.tester.pumpWidget(const SizedBox());
  await app.tester.pump(const Duration(seconds: 1));
  await app.tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(app.db),
        diaryClockProvider.overrideWithValue(() => DateTime(2026, 12, 9, 14)),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: home),
    ),
  );
  await app.settle();
}

Finder _cell(int day) => find.byWidgetPredicate(
  (w) => w is DayCell && w.date == DateTime(2026, 12, day),
);

Future<void> _selectDay(SettingsTestApp app, int day) async {
  if (_cell(day).evaluate().isEmpty) {
    await app.tester.scrollUntilVisible(
      _cell(day),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await app.tester.ensureVisible(_cell(day));
  await app.tester.pump();
  await app.tester.tap(_cell(day));
  await app.settle();
}

Future<void> _showExposuresCard(SettingsTestApp app) async {
  if (find.byType(ExposuresCard).evaluate().isEmpty) {
    await app.tester.scrollUntilVisible(
      find.byType(ExposuresCard),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await app.tester.ensureVisible(find.byType(ExposuresCard));
  await app.tester.pump();
}

Finder _inCard(Finder f) =>
    find.descendant(of: find.byType(ExposuresCard), matching: f);

void main() {
  Future<int> seed(SettingsTestApp app) async {
    final id = await app.tester.runAsync(() async {
      final id = await app.db.thoughtsDao.createThought(
        priority: ThoughtPriority.medium,
        situation: 'Going to events alone',
        anxiousThought: 'I might look out of place',
        rating: 8,
        now: 1000,
      );
      await app.db.exposuresDao.saveExposure(
        thoughtId: id,
        day: '2026-12-08',
        score: 9,
        note: 'I aced it',
        now: 100,
      );
      await app.db.exposuresDao.saveExposure(
        thoughtId: id,
        day: '2026-12-05',
        score: 4,
        now: 200,
      );
      return id;
    });
    return id!;
  }

  Future<void> tap(SettingsTestApp app, String text) async {
    await app.tester.ensureVisible(find.text(text));
    await app.tester.tap(find.text(text));
    await app.settle();
  }

  // DB-009, DB-042, DV-013
  testWidgets('export, delete everything and import bring exposures back', (
    tester,
  ) async {
    final files = FakeBackupFileService();
    final app = await SettingsTestApp.pump(
      tester,
      files: files,
      now: DateTime(2026, 12, 9),
    );
    final id = await seed(app);

    await tap(app, 'Export data');
    await tap(app, 'Delete everything');
    await tap(app, 'Delete');

    // DV-013: nothing is left on the days that had exposures.
    await _show(app, const DiaryScreen());
    for (final day in [8, 5]) {
      await _selectDay(app, day);
      await _showExposuresCard(app);
      expect(_inCard(find.text('No exposures this day.')), findsOneWidget);
    }

    files.picks = pickedFile(files.savedText);
    final settings = await SettingsTestApp.pumpOn(tester, app.db, files);
    await tap(settings, 'Import data');
    await tap(settings, 'Replace');

    await _show(app, const DiaryScreen());
    await _selectDay(app, 8);
    await _showExposuresCard(app);
    expect(_inCard(find.text('9/10')), findsOneWidget);
    expect(_inCard(find.text('I aced it')), findsOneWidget);
    expect(_inCard(find.text('I might look out of place')), findsOneWidget);
    await _selectDay(app, 5);
    await _showExposuresCard(app);
    expect(_inCard(find.text('4/10')), findsOneWidget);

    await _show(app, ThoughtDetailScreen(thoughtId: id));
    final section = find.byType(ThoughtExposuresSection);
    expect(
      find.descendant(of: section, matching: find.text('9/10')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: section, matching: find.text('4/10')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: section, matching: find.text('I aced it')),
      findsOneWidget,
    );
  });

  // DB-043
  testWidgets('Replace swaps the old exposures for the file ones', (
    tester,
  ) async {
    final file = {
      ...backupMap(thoughts: 1),
      'exposures': [
        {
          'id': 1,
          'thoughtId': 1,
          'day': '2026-12-03',
          'score': 2,
          'note': 'From the file',
          'createdAt': 1,
          'updatedAt': 1,
        },
      ],
    };
    final files = FakeBackupFileService()..picks = pickedFile(file);
    final app = await SettingsTestApp.pump(tester, files: files);
    await seed(app);

    await tap(app, 'Import data');
    await tap(app, 'Replace');

    final snapshot = await tester.runAsync(() => app.db.backupDao.readAll());
    expect(snapshot!.exposures.map((e) => (e.day, e.note)), [
      ('2026-12-03', 'From the file'),
    ]);
  });

  // DB-024
  testWidgets('a failing import keeps the old exposures', (tester) async {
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
    await seed(app);

    await tap(app, 'Import data');
    await tap(app, 'Replace');

    expect(find.text('Could not import the backup'), findsOneWidget);
    final snapshot = await tester.runAsync(() => app.db.backupDao.readAll());
    expect(snapshot!.exposures, hasLength(2));
  });
}

class _FailingBackupDao extends BackupDao {
  _FailingBackupDao(super.db);

  @override
  Future<void> replaceAll(DatabaseSnapshot snapshot) =>
      Future.error(StateError('disk full'));
}
