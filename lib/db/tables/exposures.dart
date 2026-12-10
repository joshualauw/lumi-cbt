import 'package:drift/drift.dart';

import 'thoughts.dart';

/// One time the user faced a thought: on [day] (the phone's local date as
/// `YYYY-MM-DD`) it went [score] out of 10, 10 being great, with an optional
/// [note]. A thought has at most one exposure per day. It is deleted with its
/// thought. Timestamps are epoch milliseconds.
@TableIndex(
  name: 'exposures_thought_day_idx',
  columns: {#thoughtId, #day},
  unique: true,
)
@TableIndex(name: 'exposures_day_idx', columns: {#day})
class Exposures extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get thoughtId =>
      integer().references(Thoughts, #id, onDelete: KeyAction.cascade)();
  TextColumn get day => text()();
  // A column may refer to itself inside its own check; Drift expects this.
  // ignore: recursive_getters
  IntColumn get score => integer().check(score.isBetweenValues(0, 10))();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
