import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/daily_basics.dart';
import '../tables/diary_entries.dart';
import '../tables/exercise_records.dart';
import '../tables/exposure_comparisons.dart';
import '../tables/exposures.dart';
import '../tables/supplement_items.dart';
import '../tables/thoughts.dart';

part 'backup_dao.g.dart';

/// Every row of the data tables, as they are stored, ids included.
class DatabaseSnapshot {
  const DatabaseSnapshot({
    required this.thoughts,
    required this.beliefRatings,
    required this.exerciseRecords,
    this.supplementItems = const [],
    this.diaryEntries = const [],
    this.exposures = const [],
    this.exposureComparisons = const [],
    this.dailyBasics = const [],
  });

  final List<Thought> thoughts;
  final List<BeliefRating> beliefRatings;
  final List<ExerciseRecord> exerciseRecords;
  final List<SupplementItem> supplementItems;
  final List<DiaryEntry> diaryEntries;
  final List<Exposure> exposures;
  final List<ExposureComparison> exposureComparisons;
  final List<DailyBasicsLog> dailyBasics;
}

/// Whole-database reads and writes for backup: read everything, replace
/// everything, delete everything. Each runs as one transaction.
@DriftAccessor(
  tables: [
    Thoughts,
    BeliefRatings,
    ExerciseRecords,
    SupplementItems,
    DiaryEntries,
    Exposures,
    ExposureComparisons,
    DailyBasics,
  ],
)
class BackupDao extends DatabaseAccessor<AppDatabase> with _$BackupDaoMixin {
  BackupDao(super.attachedDatabase);

  /// Everything stored, read together so the lists agree with each other.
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
        supplementItems: await (select(
          supplementItems,
        )..orderBy([(i) => OrderingTerm.asc(i.id)])).get(),
        diaryEntries: await (select(
          diaryEntries,
        )..orderBy([(e) => OrderingTerm.asc(e.id)])).get(),
        exposures: await (select(
          exposures,
        )..orderBy([(e) => OrderingTerm.asc(e.id)])).get(),
        exposureComparisons: await (select(
          exposureComparisons,
        )..orderBy([(c) => OrderingTerm.asc(c.id)])).get(),
        dailyBasics: await (select(
          dailyBasics,
        )..orderBy([(b) => OrderingTerm.asc(b.id)])).get(),
      );
    });
  }

  /// Removes everything stored and loads [snapshot]
  /// with its ids, in one transaction: either all of it happens or none of
  /// it does.
  Future<void> replaceAll(DatabaseSnapshot snapshot) {
    return transaction(() async {
      await deleteAll();
      await batch((b) {
        b.insertAll(thoughts, snapshot.thoughts);
        b.insertAll(beliefRatings, snapshot.beliefRatings);
        b.insertAll(exerciseRecords, snapshot.exerciseRecords);
        b.insertAll(supplementItems, snapshot.supplementItems);
        b.insertAll(diaryEntries, snapshot.diaryEntries);
        b.insertAll(exposures, snapshot.exposures);
        b.insertAll(exposureComparisons, snapshot.exposureComparisons);
        b.insertAll(dailyBasics, snapshot.dailyBasics);
      });
    });
  }

  /// Removes everything stored in one transaction: either all of it goes or
  /// none of it does.
  Future<void> deleteAll() {
    return transaction(() async {
      await delete(exposureComparisons).go();
      await delete(exposures).go();
      await delete(exerciseRecords).go();
      await delete(beliefRatings).go();
      await delete(thoughts).go();
      await delete(supplementItems).go();
      await delete(diaryEntries).go();
      await delete(dailyBasics).go();
    });
  }
}
