import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/exercise_records.dart';
import '../tables/thoughts.dart';

part 'backup_dao.g.dart';

/// Every row of the three data tables, as they are stored, ids included.
class DatabaseSnapshot {
  const DatabaseSnapshot({
    required this.thoughts,
    required this.beliefRatings,
    required this.exerciseRecords,
  });

  final List<Thought> thoughts;
  final List<BeliefRating> beliefRatings;
  final List<ExerciseRecord> exerciseRecords;
}

/// Whole-database reads and writes for backup: read everything, replace
/// everything, delete everything. Each runs as one transaction.
@DriftAccessor(tables: [Thoughts, BeliefRatings, ExerciseRecords])
class BackupDao extends DatabaseAccessor<AppDatabase> with _$BackupDaoMixin {
  BackupDao(super.attachedDatabase);

  /// All thoughts, belief ratings and exercise records, read together so the
  /// three lists agree with each other.
  Future<DatabaseSnapshot> readAll() {
    return transaction(() async {
      return DatabaseSnapshot(
        thoughts: await (select(
          thoughts,
        )..orderBy([(t) => OrderingTerm.asc(t.id)])).get(),
        beliefRatings: await (select(
          beliefRatings,
        )..orderBy([(r) => OrderingTerm.asc(r.id)])).get(),
        exerciseRecords: await (select(
          exerciseRecords,
        )..orderBy([(r) => OrderingTerm.asc(r.id)])).get(),
      );
    });
  }

  /// Removes every stored thought, rating and record and loads [snapshot]
  /// with its ids, in one transaction: either all of it happens or none of
  /// it does.
  Future<void> replaceAll(DatabaseSnapshot snapshot) {
    return transaction(() async {
      await deleteAll();
      await batch((b) {
        b.insertAll(thoughts, snapshot.thoughts);
        b.insertAll(beliefRatings, snapshot.beliefRatings);
        b.insertAll(exerciseRecords, snapshot.exerciseRecords);
      });
    });
  }

  /// Removes every stored thought, rating and record in one transaction:
  /// either all of it goes or none of it does.
  Future<void> deleteAll() {
    return transaction(() async {
      await delete(exerciseRecords).go();
      await delete(beliefRatings).go();
      await delete(thoughts).go();
    });
  }
}
