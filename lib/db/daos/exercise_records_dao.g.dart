// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_records_dao.dart';

// ignore_for_file: type=lint
mixin _$ExerciseRecordsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ThoughtsTable get thoughts => attachedDatabase.thoughts;
  $ExerciseRecordsTable get exerciseRecords => attachedDatabase.exerciseRecords;
  $ExposuresTable get exposures => attachedDatabase.exposures;
  $ExposureComparisonsTable get exposureComparisons =>
      attachedDatabase.exposureComparisons;
  ExerciseRecordsDaoManager get managers => ExerciseRecordsDaoManager(this);
}

class ExerciseRecordsDaoManager {
  final _$ExerciseRecordsDaoMixin _db;
  ExerciseRecordsDaoManager(this._db);
  $$ThoughtsTableTableManager get thoughts =>
      $$ThoughtsTableTableManager(_db.attachedDatabase, _db.thoughts);
  $$ExerciseRecordsTableTableManager get exerciseRecords =>
      $$ExerciseRecordsTableTableManager(
        _db.attachedDatabase,
        _db.exerciseRecords,
      );
  $$ExposuresTableTableManager get exposures =>
      $$ExposuresTableTableManager(_db.attachedDatabase, _db.exposures);
  $$ExposureComparisonsTableTableManager get exposureComparisons =>
      $$ExposureComparisonsTableTableManager(
        _db.attachedDatabase,
        _db.exposureComparisons,
      );
}
