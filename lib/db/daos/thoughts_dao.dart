import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/thoughts.dart';

part 'thoughts_dao.g.dart';

/// A thought as the app shows it: its text, when it was captured, and its
/// current (most recent) belief rating.
class ThoughtSummary {
  const ThoughtSummary({
    required this.id,
    required this.situation,
    required this.anxiousThought,
    required this.createdAt,
    required this.updatedAt,
    required this.currentRating,
  });

  final int id;
  final String situation;
  final String anxiousThought;

  /// Epoch milliseconds.
  final int createdAt;

  /// Epoch milliseconds.
  final int updatedAt;
  final int currentRating;
}

// The latest rating row for a thought; the highest id breaks ties on the same
// millisecond.
const _summarySql = '''
SELECT
  t.id AS id,
  t.situation AS situation,
  t.anxious_thought AS anxious_thought,
  t.created_at AS created_at,
  t.updated_at AS updated_at,
  (
    SELECT r.value FROM belief_ratings AS r
    WHERE r.thought_id = t.id
    ORDER BY r.created_at DESC, r.id DESC
    LIMIT 1
  ) AS current_rating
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
    createdAt: row.read<int>('created_at'),
    updatedAt: row.read<int>('updated_at'),
    currentRating: row.read<int>('current_rating'),
  );

  /// Saves a thought and its first belief rating together. Returns the new
  /// thought's id. [now] is for tests; it defaults to the current time.
  Future<int> createThought({
    required String situation,
    required String anxiousThought,
    required int rating,
    int? now,
  }) {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return transaction(() async {
      final id = await into(thoughts).insert(
        ThoughtsCompanion.insert(
          situation: situation,
          anxiousThought: anxiousThought,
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

  /// Every thought, newest first.
  Stream<List<ThoughtSummary>> watchThoughts() {
    return customSelect(
      '$_summarySql ORDER BY t.created_at DESC, t.id DESC',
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

  /// Changes the two text fields only; ratings are never touched here.
  Future<void> updateThoughtText(
    int id, {
    required String situation,
    required String anxiousThought,
    int? now,
  }) async {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    await (update(thoughts)..where((t) => t.id.equals(id))).write(
      ThoughtsCompanion(
        situation: Value(situation),
        anxiousThought: Value(anxiousThought),
        updatedAt: Value(timestamp),
      ),
    );
  }

  /// Removes a thought; its belief ratings go with it (cascade).
  Future<void> deleteThought(int id) async {
    await (delete(thoughts)..where((t) => t.id.equals(id))).go();
  }
}
