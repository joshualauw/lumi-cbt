import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.steps.dart';
import 'daos/thoughts_dao.dart';
import 'tables/thoughts.dart';

part 'app_database.g.dart';

/// The app's SQLite database.
@DriftDatabase(tables: [Thoughts, BeliefRatings], daos: [ThoughtsDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file `lumi`.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'lumi'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.thoughts);
        await m.createTable(schema.beliefRatings);
        await m.create(schema.beliefRatingsThoughtCreatedIdx);
      },
    ),
    beforeOpen: (details) async {
      // SQLite ignores foreign keys unless asked; cascade delete needs them.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
