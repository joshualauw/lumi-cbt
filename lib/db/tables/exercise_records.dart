import 'package:drift/drift.dart';

import 'thoughts.dart';

/// One exercise's answers for one thought. A thought has at most one record
/// per exercise: it is edited in place and keeps no history. [exercise] is a
/// key owned by the exercises feature (for example `detective`); [answers] is
/// that exercise's answers as JSON text. Timestamps are epoch milliseconds.
@TableIndex(
  name: 'exercise_records_thought_exercise_idx',
  columns: {#thoughtId, #exercise},
  unique: true,
)
class ExerciseRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get thoughtId =>
      integer().references(Thoughts, #id, onDelete: KeyAction.cascade)();
  TextColumn get exercise => text()();
  TextColumn get answers => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
