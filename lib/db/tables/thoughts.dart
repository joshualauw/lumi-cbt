import 'package:drift/drift.dart';

/// How much attention a thought deserves. Stored by name, so never rename or
/// reorder these values.
enum ThoughtPriority { low, medium, high }

/// A captured thought: what was happening and what went through the mind.
/// Timestamps are epoch milliseconds. [happenedAt] is when the situation
/// happened, as the user says; [createdAt] is when the thought was saved, and
/// the user never changes it.
class Thoughts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get situation => text()();
  TextColumn get anxiousThought => text()();
  IntColumn get happenedAt => integer()();
  // Null for thoughts saved before priority existed.
  TextColumn get priority => textEnum<ThoughtPriority>().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

/// One row per belief rating. The rating given at capture is the first row;
/// a thought's current rating is its latest row.
@TableIndex(
  name: 'belief_ratings_thought_created_idx',
  columns: {#thoughtId, #createdAt},
)
class BeliefRatings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get thoughtId =>
      integer().references(Thoughts, #id, onDelete: KeyAction.cascade)();
  // A column may refer to itself inside its own check; Drift expects this.
  // ignore: recursive_getters
  IntColumn get value => integer().check(value.isBetweenValues(0, 10))();
  IntColumn get createdAt => integer()();
}
