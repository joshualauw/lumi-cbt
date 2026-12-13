import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_cbt/db/daos/backup_dao.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/settings/providers/storage_providers.dart';

import '../../../helpers/settings_test_app.dart';

void main() {
  Future<SettingsTestApp> open(
    WidgetTester tester, {
    bool failing = false,
    bool seeded = true,
  }) async {
    final app = await SettingsTestApp.pump(
      tester,
      overrides: [
        if (failing)
          backupDaoProvider.overrideWith(
            (ref) => _FailingBackupDao(ref.watch(databaseProvider)),
          ),
      ],
    );
    if (seeded) {
      await tester.runAsync(() async {
        final id = await app.db.thoughtsDao.createThought(
          priority: ThoughtPriority.high,
          situation: 'Situation',
          anxiousThought: 'A thought',
          rating: 6,
          now: 1,
        );
        await app.db.exerciseRecordsDao.saveRecord(
          thoughtId: id,
          exercise: 'detective',
          answers: '{"statement":"x"}',
        );
        await app.db.supplementItemsDao.addItem(
          supplement: 'coping_kit',
          title: 'Box breathing',
        );
        await app.db.supplementItemsDao.replaceEntries('things_i_like', [
          (title: 'Kind', details: 'good'),
          (title: 'Overthinks', details: 'bad'),
        ]);
        await app.db.exposuresDao.saveExposure(
          thoughtId: id,
          day: '2026-12-08',
          score: 9,
          note: 'I aced it',
        );
        await app.db.diaryEntriesDao.saveEntry(
          day: '2026-12-08',
          mood: 4,
          text: 'Exam went well',
        );
        await app.db.dailyBasicsDao.saveForDay(
          day: '2026-12-08',
          sleepHours: 7.5,
          movement: 'active',
          eating: 'good',
        );
      });
    }
    return app;
  }

  Future<void> tapDelete(SettingsTestApp app) async {
    await app.tester.tap(find.text('Delete everything'));
    await app.settle();
  }

  Future<DatabaseSnapshot> stored(SettingsTestApp app) async =>
      (await app.tester.runAsync(() => app.db.backupDao.readAll()))!;

  // DV-001, DV-002
  testWidgets('it asks first and says what will be deleted', (tester) async {
    final app = await open(tester);

    await tapDelete(app);

    expect(find.text('Delete everything?'), findsOneWidget);
    expect(
      find.text(
        'All thoughts, ratings, exercises, supplements, diary entries, '
        'exposures and daily basics will be deleted. This cannot be undone.',
      ),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect((await stored(app)).thoughts, hasLength(1));
  });

  // DV-003
  testWidgets('the modal has no advice beyond the short message', (
    tester,
  ) async {
    final app = await open(tester);

    await tapDelete(app);

    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining('xport'),
      ),
      findsNothing,
    );
  });

  // DV-004
  testWidgets('Cancel, tapping outside and Back delete nothing', (
    tester,
  ) async {
    final app = await open(tester);

    await tapDelete(app);
    await tester.tap(find.text('Cancel'));
    await app.settle();
    expect((await stored(app)).thoughts, hasLength(1));

    await tapDelete(app);
    await tester.tapAt(const Offset(5, 5));
    await app.settle();
    expect(find.text('Delete everything?'), findsNothing);
    expect((await stored(app)).thoughts, hasLength(1));

    await tapDelete(app);
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.text('Delete everything?'), findsNothing);
    expect((await stored(app)).thoughts, hasLength(1));
    expect(find.text('Everything deleted'), findsNothing);
  });

  // DV-005, DV-006, DV-007
  testWidgets('Delete empties every table and stays on Settings', (
    tester,
  ) async {
    final app = await open(tester);

    await tapDelete(app);
    await tester.tap(find.text('Delete'));
    await app.settle();

    final snapshot = await stored(app);
    expect(snapshot.thoughts, isEmpty);
    expect(snapshot.beliefRatings, isEmpty);
    expect(snapshot.exerciseRecords, isEmpty);
    // DV-010, DV-011
    expect(snapshot.supplementItems, isEmpty);
    expect(
      await tester.runAsync(
        () => app.db.supplementItemsDao.watchItems('things_i_like').first,
      ),
      isEmpty,
    );
    expect(find.text('Everything deleted'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    // DV-012, DV-013, DV-015
    expect(snapshot.diaryEntries, isEmpty);
    expect(snapshot.exposures, isEmpty);
    expect(snapshot.dailyBasics, isEmpty);
  });

  // DV-009
  testWidgets('deleting with nothing recorded works', (tester) async {
    final app = await open(tester, seeded: false);

    await tapDelete(app);
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(find.text('Everything deleted'), findsOneWidget);
  });

  // DV-008
  testWidgets('a failing delete keeps everything and says so', (tester) async {
    final app = await open(tester, failing: true);

    await tapDelete(app);
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(find.text('Could not delete everything'), findsOneWidget);
    expect((await stored(app)).thoughts, hasLength(1));
    expect((await stored(app)).supplementItems, hasLength(3));
    expect((await stored(app)).diaryEntries, hasLength(1));
    expect((await stored(app)).exposures, hasLength(1));
    expect((await stored(app)).dailyBasics, hasLength(1));
  });
}

class _FailingBackupDao extends BackupDao {
  _FailingBackupDao(super.db);

  @override
  Future<void> deleteAll() => Future.error(StateError('disk full'));
}
