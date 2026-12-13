import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/exercise_records.dart';
import '../tables/exposure_comparisons.dart';
import '../tables/exposures.dart';

part 'exercise_records_dao.g.dart';

/// All reads and writes for exercise records: one exercise's answers for one
/// thought. A thought has at most one record per exercise.
@DriftAccessor(tables: [ExerciseRecords, Exposures, ExposureComparisons])
class ExerciseRecordsDao extends DatabaseAccessor<AppDatabase>
    with _$ExerciseRecordsDaoMixin {
  ExerciseRecordsDao(super.attachedDatabase);

  /// The saved answers (JSON text) of [exercise] on a thought, or null when
  /// there is no record yet.
  Stream<String?> watchRecord(int thoughtId, String exercise) {
    final query = select(exerciseRecords)
      ..where(
        (r) => r.thoughtId.equals(thoughtId) & r.exercise.equals(exercise),
      );
    return query.watchSingleOrNull().map((row) => row?.answers);
  }

  /// Every record of one thought, as exercise key to saved answers (JSON
  /// text). An exercise without a record is not in the map.
  Stream<Map<String, String>> watchRecordsForThought(int thoughtId) {
    final query = select(exerciseRecords)
      ..where((r) => r.thoughtId.equals(thoughtId));
    return query.watch().map(
      (rows) => {for (final r in rows) r.exercise: r.answers},
    );
  }

  /// Saves [answers] for [exercise] on a thought. The first save creates the
  /// record; later saves replace the answers and `updatedAt` and keep
  /// `createdAt`. [now] is for tests; it defaults to the current time.
  Future<void> saveRecord({
    required int thoughtId,
    required String exercise,
    required String answers,
    int? now,
  }) async {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    await into(exerciseRecords).insert(
      ExerciseRecordsCompanion.insert(
        thoughtId: thoughtId,
        exercise: exercise,
        answers: answers,
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
      onConflict: DoUpdate(
        (_) => ExerciseRecordsCompanion(
          answers: Value(answers),
          updatedAt: Value(timestamp),
        ),
        target: [exerciseRecords.thoughtId, exerciseRecords.exercise],
      ),
    );
  }

  /// Removes [exercise]'s record on a thought along with any exposure
  /// comparisons for that thought's exposures and exercise.
  Future<void> deleteRecord(int thoughtId, String exercise) async {
    await transaction(() async {
      final exposureIds = selectOnly(exposures)
        ..addColumns([exposures.id])
        ..where(exposures.thoughtId.equals(thoughtId));
      await (delete(exposureComparisons)..where(
            (c) =>
                c.exercise.equals(exercise) &
                c.exposureId.isInQuery(exposureIds),
          ))
          .go();
      await (delete(exerciseRecords)..where(
            (r) => r.thoughtId.equals(thoughtId) & r.exercise.equals(exercise),
          ))
          .go();
    });
  }
}
