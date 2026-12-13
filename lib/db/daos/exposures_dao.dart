import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/exposures.dart';
import '../tables/thoughts.dart';

part 'exposures_dao.g.dart';

/// An exposure with the text of the thought it was about, as it is now.
class ExposureOnDay {
  const ExposureOnDay({
    required this.exposure,
    required this.situation,
    required this.anxiousThought,
  });

  final Exposure exposure;
  final String situation;
  final String anxiousThought;
}

/// All reads and writes for exposures. A thought has at most one exposure on a
/// day, given as a `YYYY-MM-DD` key.
@DriftAccessor(tables: [Exposures, Thoughts])
class ExposuresDao extends DatabaseAccessor<AppDatabase>
    with _$ExposuresDaoMixin {
  ExposuresDao(super.attachedDatabase);

  /// The exposures of [day] with their thoughts' texts, in the order they were
  /// added (ties by id).
  Stream<List<ExposureOnDay>> watchDay(String day) {
    final query =
        select(exposures).join([
            innerJoin(thoughts, thoughts.id.equalsExp(exposures.thoughtId)),
          ])
          ..where(exposures.day.equals(day))
          ..orderBy([
            OrderingTerm.asc(exposures.createdAt),
            OrderingTerm.asc(exposures.id),
          ]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          ExposureOnDay(
            exposure: row.readTable(exposures),
            situation: row.readTable(thoughts).situation,
            anxiousThought: row.readTable(thoughts).anxiousThought,
          ),
      ],
    );
  }

  /// The exposures of one thought, newest day first.
  Stream<List<Exposure>> watchForThought(int thoughtId) {
    return (select(exposures)
          ..where((e) => e.thoughtId.equals(thoughtId))
          ..orderBy([(e) => OrderingTerm.desc(e.day)]))
        .watch();
  }

  /// One exposure by [id], or null when it does not exist.
  Stream<Exposure?> watchById(int id) {
    return (select(
      exposures,
    )..where((e) => e.id.equals(id))).watchSingleOrNull();
  }

  /// The exposure of [thoughtId] on [day], or null.
  Future<Exposure?> findForDay(int thoughtId, String day) {
    return (select(exposures)
          ..where((e) => e.thoughtId.equals(thoughtId) & e.day.equals(day)))
        .getSingleOrNull();
  }

  /// Saves the exposure of [thoughtId] on [day]: changes it in place when
  /// there is one, keeping its created time, otherwise adds it. [score] must be
  /// 0 to 10. [now] is for tests.
  Future<void> saveExposure({
    required int thoughtId,
    required String day,
    required int score,
    String note = '',
    int? now,
  }) {
    if (score < 0 || score > 10) {
      throw ArgumentError.value(score, 'score', 'must be from 0 to 10');
    }
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return transaction(() async {
      final updated =
          await (update(exposures)..where(
                (e) => e.thoughtId.equals(thoughtId) & e.day.equals(day),
              ))
              .write(
                ExposuresCompanion(
                  score: Value(score),
                  note: Value(note),
                  updatedAt: Value(timestamp),
                ),
              );
      if (updated == 0) {
        await into(exposures).insert(
          ExposuresCompanion.insert(
            thoughtId: thoughtId,
            day: day,
            score: score,
            note: Value(note),
            createdAt: timestamp,
            updatedAt: timestamp,
          ),
        );
      }
    });
  }

  Future<void> deleteExposure(int id) async {
    await (delete(exposures)..where((e) => e.id.equals(id))).go();
  }
}
