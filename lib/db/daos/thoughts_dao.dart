import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/thoughts.dart';

part 'thoughts_dao.g.dart';

/// A thought as the app shows it: its text, when it happened, when it was
/// saved, and its first and current (most recent) belief ratings.
class ThoughtSummary {
  const ThoughtSummary({
    required this.id,
    required this.situation,
    required this.anxiousThought,
    required this.happenedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.currentRating,
    required this.firstRating,
    required this.ratingCount,
    this.priority,
  });

  final int id;
  final String situation;
  final String anxiousThought;

  /// When the situation happened, as the user says. Epoch milliseconds. This
  /// is the date the app shows and sorts by.
  final int happenedAt;

  /// When the thought was saved. Epoch milliseconds. The user never changes it.
  final int createdAt;
  final int updatedAt;
  final int currentRating;
  final int firstRating;
  final int ratingCount;

  /// Null for thoughts saved before priority existed.
  final ThoughtPriority? priority;
}

// The latest and the first rating rows for a thought; the id breaks ties on
// the same millisecond.
const _summarySql = '''
SELECT
  t.id AS id,
  t.situation AS situation,
  t.anxious_thought AS anxious_thought,
  t.happened_at AS happened_at,
  t.priority AS priority,
  t.created_at AS created_at,
  t.updated_at AS updated_at,
  (
    SELECT r.value FROM belief_ratings AS r
    WHERE r.thought_id = t.id
    ORDER BY r.created_at DESC, r.id DESC
    LIMIT 1
  ) AS current_rating,
  (
    SELECT r.value FROM belief_ratings AS r
    WHERE r.thought_id = t.id
    ORDER BY r.created_at ASC, r.id ASC
    LIMIT 1
  ) AS first_rating,
  (
    SELECT COUNT(*) FROM belief_ratings AS r WHERE r.thought_id = t.id
  ) AS rating_count
FROM thoughts AS t
''';

/// All reads and writes for thoughts and their belief ratings.
@DriftAccessor(tables: [Thoughts, BeliefRatings])
class ThoughtsDao extends DatabaseAccessor<AppDatabase>
    with _$ThoughtsDaoMixin {
  ThoughtsDao(super.attachedDatabase);

  ThoughtSummary _toSummary(QueryRow row) => ThoughtSummary(
    id: row.read<int>('id'),
    situation: row.read<String>('situation'),
    anxiousThought: row.read<String>('anxious_thought'),
    happenedAt: row.read<int>('happened_at'),
    createdAt: row.read<int>('created_at'),
    updatedAt: row.read<int>('updated_at'),
    currentRating: row.read<int>('current_rating'),
    firstRating: row.read<int>('first_rating'),
    ratingCount: row.read<int>('rating_count'),
    priority: switch (row.readNullable<String>('priority')) {
      final name? => ThoughtPriority.values.byName(name),
      null => null,
    },
  );

  /// Saves a thought and its first rating together, returning the id. [happenedAt]
  /// defaults to the save time; the save time and first rating always use the real
  /// moment. [now] is for tests.
  Future<int> createThought({
    required String situation,
    required String anxiousThought,
    required int rating,
    required ThoughtPriority priority,
    int? happenedAt,
    int? now,
  }) {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return transaction(() async {
      final id = await into(thoughts).insert(
        ThoughtsCompanion.insert(
          situation: situation,
          anxiousThought: anxiousThought,
          happenedAt: happenedAt ?? timestamp,
          priority: Value(priority),
          createdAt: timestamp,
          updatedAt: timestamp,
        ),
      );
      await into(beliefRatings).insert(
        BeliefRatingsCompanion.insert(
          thoughtId: id,
          value: rating,
          createdAt: timestamp,
        ),
      );
      return id;
    });
  }

  /// Every thought, newest first by when it happened. Thoughts that happened
  /// at the same moment keep a stable order: later saved first, then by id.
  Stream<List<ThoughtSummary>> watchThoughts() {
    return customSelect(
      '$_summarySql '
      'ORDER BY t.happened_at DESC, t.created_at DESC, t.id DESC',
      readsFrom: {thoughts, beliefRatings},
    ).map(_toSummary).watch();
  }

  /// One thought, or null when there is none with this id.
  Stream<ThoughtSummary?> watchThought(int id) {
    return customSelect(
      '$_summarySql WHERE t.id = ?',
      variables: [Variable.withInt(id)],
      readsFrom: {thoughts, beliefRatings},
    ).map(_toSummary).watchSingleOrNull();
  }

  /// Changes the two text fields and the priority, and when it happened if
  /// [happenedAt] is given; the save time and the ratings are never touched
  /// here.
  Future<void> updateThoughtText(
    int id, {
    required String situation,
    required String anxiousThought,
    required ThoughtPriority priority,
    int? happenedAt,
    int? now,
  }) async {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    await (update(thoughts)..where((t) => t.id.equals(id))).write(
      ThoughtsCompanion(
        situation: Value(situation),
        anxiousThought: Value(anxiousThought),
        priority: Value(priority),
        happenedAt: happenedAt == null
            ? const Value.absent()
            : Value(happenedAt),
        updatedAt: Value(timestamp),
      ),
    );
  }

  /// Adds a belief rating at the real moment it is given. The thought row is
  /// left alone: rescoring is not editing.
  Future<void> addRating({
    required int thoughtId,
    required int value,
    int? now,
  }) async {
    await into(beliefRatings).insert(
      BeliefRatingsCompanion.insert(
        thoughtId: thoughtId,
        value: value,
        createdAt: now ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  /// A thought's belief ratings, newest first, with the same tie-break as the
  /// current rating, so the first item is always the current one.
  Stream<List<BeliefRating>> watchRatings(int thoughtId) {
    final query = select(beliefRatings)
      ..where((r) => r.thoughtId.equals(thoughtId))
      ..orderBy([
        (r) => OrderingTerm.desc(r.createdAt),
        (r) => OrderingTerm.desc(r.id),
      ]);
    return query.watch();
  }

  /// Removes a thought; its belief ratings go with it (cascade).
  Future<void> deleteThought(int id) async {
    await (delete(thoughts)..where((t) => t.id.equals(id))).go();
  }
}
