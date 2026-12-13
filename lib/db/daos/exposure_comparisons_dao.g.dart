// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exposure_comparisons_dao.dart';

// ignore_for_file: type=lint
mixin _$ExposureComparisonsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ThoughtsTable get thoughts => attachedDatabase.thoughts;
  $ExposuresTable get exposures => attachedDatabase.exposures;
  $ExposureComparisonsTable get exposureComparisons =>
      attachedDatabase.exposureComparisons;
  ExposureComparisonsDaoManager get managers =>
      ExposureComparisonsDaoManager(this);
}

class ExposureComparisonsDaoManager {
  final _$ExposureComparisonsDaoMixin _db;
  ExposureComparisonsDaoManager(this._db);
  $$ThoughtsTableTableManager get thoughts =>
      $$ThoughtsTableTableManager(_db.attachedDatabase, _db.thoughts);
  $$ExposuresTableTableManager get exposures =>
      $$ExposuresTableTableManager(_db.attachedDatabase, _db.exposures);
  $$ExposureComparisonsTableTableManager get exposureComparisons =>
      $$ExposureComparisonsTableTableManager(
        _db.attachedDatabase,
        _db.exposureComparisons,
      );
}
