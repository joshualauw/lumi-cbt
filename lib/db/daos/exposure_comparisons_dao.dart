import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/exposure_comparisons.dart';

part 'exposure_comparisons_dao.g.dart';

/// Reads and writes for per-exposure exercise comparisons. An exposure has at
/// most one comparison per exercise key.
@DriftAccessor(tables: [ExposureComparisons])
class ExposureComparisonsDao extends DatabaseAccessor<AppDatabase>
    with _$ExposureComparisonsDaoMixin {
  ExposureComparisonsDao(super.attachedDatabase);

  /// Every comparison of [exposureId], keyed by exercise key.
  Stream<Map<String, ExposureComparison>> watchForExposure(int exposureId) {
    final query = select(exposureComparisons)
      ..where((c) => c.exposureId.equals(exposureId));
    return query.watch().map((rows) => {for (final r in rows) r.exercise: r});
  }

  /// One comparison for [exposureId] and [exercise], or null when not compared.
  Stream<ExposureComparison?> watchOne(int exposureId, String exercise) {
    final query = select(exposureComparisons)
      ..where(
        (c) => c.exposureId.equals(exposureId) & c.exercise.equals(exercise),
      );
    return query.watchSingleOrNull();
  }

  /// Saves trimmed [text] for [exposureId] and [exercise]. Empty or
  /// whitespace-only text removes any existing comparison. Updates preserve
  /// `createdAt`. [now] is for tests.
  Future<void> saveComparison({
    required int exposureId,
    required String exercise,
    required String text,
    int? now,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return deleteComparison(exposureId, exercise);
    }
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return transaction(() async {
      final updated =
          await (update(exposureComparisons)..where(
                (c) =>
                    c.exposureId.equals(exposureId) &
                    c.exercise.equals(exercise),
              ))
              .write(
                ExposureComparisonsCompanion(
                  body: Value(trimmed),
                  updatedAt: Value(timestamp),
                ),
              );
      if (updated == 0) {
        await into(exposureComparisons).insert(
          ExposureComparisonsCompanion.insert(
            exposureId: exposureId,
            exercise: exercise,
            body: trimmed,
            createdAt: timestamp,
            updatedAt: timestamp,
          ),
        );
      }
    });
  }

  Future<void> deleteComparison(int exposureId, String exercise) async {
    await (delete(exposureComparisons)..where(
          (c) => c.exposureId.equals(exposureId) & c.exercise.equals(exercise),
        ))
        .go();
  }
}
