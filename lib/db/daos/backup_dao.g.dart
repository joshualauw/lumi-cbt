// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_dao.dart';

// ignore_for_file: type=lint
mixin _$BackupDaoMixin on DatabaseAccessor<AppDatabase> {
  $ThoughtsTable get thoughts => attachedDatabase.thoughts;
  $BeliefRatingsTable get beliefRatings => attachedDatabase.beliefRatings;
  $ExerciseRecordsTable get exerciseRecords => attachedDatabase.exerciseRecords;
  $SupplementItemsTable get supplementItems => attachedDatabase.supplementItems;
  $DiaryEntriesTable get diaryEntries => attachedDatabase.diaryEntries;
  $ExposuresTable get exposures => attachedDatabase.exposures;
  $ExposureComparisonsTable get exposureComparisons =>
      attachedDatabase.exposureComparisons;
  $DailyBasicsTable get dailyBasics => attachedDatabase.dailyBasics;
  BackupDaoManager get managers => BackupDaoManager(this);
}

class BackupDaoManager {
  final _$BackupDaoMixin _db;
  BackupDaoManager(this._db);
  $$ThoughtsTableTableManager get thoughts =>
      $$ThoughtsTableTableManager(_db.attachedDatabase, _db.thoughts);
  $$BeliefRatingsTableTableManager get beliefRatings =>
      $$BeliefRatingsTableTableManager(_db.attachedDatabase, _db.beliefRatings);
  $$ExerciseRecordsTableTableManager get exerciseRecords =>
      $$ExerciseRecordsTableTableManager(
        _db.attachedDatabase,
        _db.exerciseRecords,
      );
  $$SupplementItemsTableTableManager get supplementItems =>
      $$SupplementItemsTableTableManager(
        _db.attachedDatabase,
        _db.supplementItems,
      );
  $$DiaryEntriesTableTableManager get diaryEntries =>
      $$DiaryEntriesTableTableManager(_db.attachedDatabase, _db.diaryEntries);
  $$ExposuresTableTableManager get exposures =>
      $$ExposuresTableTableManager(_db.attachedDatabase, _db.exposures);
  $$ExposureComparisonsTableTableManager get exposureComparisons =>
      $$ExposureComparisonsTableTableManager(
        _db.attachedDatabase,
        _db.exposureComparisons,
      );
  $$DailyBasicsTableTableManager get dailyBasics =>
      $$DailyBasicsTableTableManager(_db.attachedDatabase, _db.dailyBasics);
}
