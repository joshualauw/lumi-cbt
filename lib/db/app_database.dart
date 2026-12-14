import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../features/exercises/logic/exercise_keys.dart';
import 'legacy/legacy_brace_yourself_split.dart';
import 'app_database.steps.dart';
import 'daos/app_settings_dao.dart';
import 'daos/backup_dao.dart';
import 'daos/daily_basics_dao.dart';
import 'daos/diary_entries_dao.dart';
import 'daos/exercise_records_dao.dart';
import 'daos/exposure_comparisons_dao.dart';
import 'daos/exposures_dao.dart';
import 'daos/supplement_items_dao.dart';
import 'daos/thoughts_dao.dart';
import 'legacy/retired_exercise_keys.dart';
import 'tables/app_settings.dart';
import 'tables/daily_basics.dart';
import 'tables/diary_entries.dart';
import 'tables/exercise_records.dart';
import 'tables/exposure_comparisons.dart';
import 'tables/exposures.dart';
import 'tables/supplement_items.dart';
import 'tables/thoughts.dart';

part 'app_database.g.dart';

/// The app's SQLite database.
@DriftDatabase(
  tables: [
    Thoughts,
    BeliefRatings,
    ExerciseRecords,
    SupplementItems,
    DiaryEntries,
    Exposures,
    ExposureComparisons,
    AppSettings,
    DailyBasics,
  ],
  daos: [
    ThoughtsDao,
    ExerciseRecordsDao,
    BackupDao,
    SupplementItemsDao,
    DiaryEntriesDao,
    ExposuresDao,
    ExposureComparisonsDao,
    AppSettingsDao,
    DailyBasicsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file `lumi`.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'lumi'));

  @override
  int get schemaVersion => 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.thoughts);
        await m.createTable(schema.beliefRatings);
        await m.create(schema.beliefRatingsThoughtCreatedIdx);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.exerciseRecords);
        await m.create(schema.exerciseRecordsThoughtExerciseIdx);
      },
      from3To4: (m, schema) async {
        // Every thought that exists gets its saved time as the time it
        // happened. The table is rebuilt so the new column can be required,
        // with no default left behind.
        await m.alterTable(
          TableMigration(
            schema.thoughts,
            columnTransformer: {
              schema.thoughts.happenedAt: schema.thoughts.createdAt,
            },
            newColumns: [schema.thoughts.happenedAt],
          ),
        );
      },
      from4To5: (m, schema) async {
        // Existing thoughts keep no priority until the user picks one.
        await m.addColumn(schema.thoughts, schema.thoughts.priority);
      },
      from5To6: (m, schema) async {
        // The user-chosen "happened at" is dropped for good; the saved time
        // stays as the only date.
        await m.dropColumn(schema.thoughts, 'happened_at');
      },
      from6To7: (m, schema) async {
        // A new table; existing data is untouched.
        await m.createTable(schema.supplementItems);
        await m.create(schema.supplementItemsSupplementIdx);
      },
      from7To8: (m, schema) async {
        // A new table; existing data is untouched.
        await m.createTable(schema.diaryEntries);
      },
      from8To9: (m, schema) async {
        // A new table; existing data is untouched.
        await m.createTable(schema.exposures);
        await m.create(schema.exposuresThoughtDayIdx);
        await m.create(schema.exposuresDayIdx);
      },
      from9To10: (m, schema) async {
        // Data only: the records of exercises Lumi no longer has are deleted.
        final keys = retiredExerciseKeys.toList();
        await customStatement(
          'DELETE FROM exercise_records WHERE exercise IN '
          '(${List.filled(keys.length, '?').join(', ')})',
          keys,
        );
      },
      from10To11: (m, schema) async {
        // A new table; existing data is untouched.
        await m.createTable(schema.appSettings);
      },
      from11To12: (m, schema) async {
        // A new table; existing data is untouched.
        await m.createTable(schema.dailyBasics);
      },
      from12To13: (m, schema) async {
        final existingOutcomes = await customSelect(
          'SELECT thought_id FROM exercise_records WHERE exercise = ?',
          variables: [Variable.withString(ExerciseKeys.predictOutcome)],
        ).get();
        final thoughtsWithOutcome = {
          for (final row in existingOutcomes) row.read<int>('thought_id'),
        };

        final legacyRows = await customSelect(
          'SELECT id, thought_id, answers, created_at, updated_at '
          'FROM exercise_records WHERE exercise = ? ORDER BY id',
          variables: [Variable.withString(ExerciseKeys.braceYourself)],
        ).get();

        for (final row in legacyRows) {
          final id = row.read<int>('id');
          final thoughtId = row.read<int>('thought_id');
          final split = splitLegacyBraceYourself(row.read<String>('answers'));
          if (split == null) continue;

          if (split.predictOutcomeJson != null &&
              thoughtsWithOutcome.add(thoughtId)) {
            await customStatement(
              'INSERT INTO exercise_records '
              '(thought_id, exercise, answers, created_at, updated_at) '
              'VALUES (?, ?, ?, ?, ?)',
              [
                thoughtId,
                ExerciseKeys.predictOutcome,
                split.predictOutcomeJson!,
                row.read<int>('created_at'),
                row.read<int>('updated_at'),
              ],
            );
          }

          if (split.braceYourselfJson != null) {
            await customStatement(
              'UPDATE exercise_records SET answers = ? WHERE id = ?',
              [split.braceYourselfJson!, id],
            );
          } else {
            await customStatement(
              'DELETE FROM exercise_records WHERE id = ?',
              [id],
            );
          }
        }
      },
      from13To14: (m, schema) async {
        // A new table; existing data is untouched.
        await m.createTable(schema.exposureComparisons);
        await m.create(schema.exposureComparisonsExposureExerciseIdx);
        await m.create(schema.exposureComparisonsExposureIdx);
      },
      from14To15: (m, schema) async {
        await m.addColumn(schema.dailyBasics, schema.dailyBasics.sleepStart);
        await m.addColumn(schema.dailyBasics, schema.dailyBasics.sleepEnd);
      },
    ),
    beforeOpen: (details) async {
      // SQLite ignores foreign keys unless asked; cascade delete needs them.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
