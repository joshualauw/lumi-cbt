// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exposures_dao.dart';

// ignore_for_file: type=lint
mixin _$ExposuresDaoMixin on DatabaseAccessor<AppDatabase> {
  $ThoughtsTable get thoughts => attachedDatabase.thoughts;
  $ExposuresTable get exposures => attachedDatabase.exposures;
  ExposuresDaoManager get managers => ExposuresDaoManager(this);
}

class ExposuresDaoManager {
  final _$ExposuresDaoMixin _db;
  ExposuresDaoManager(this._db);
  $$ThoughtsTableTableManager get thoughts =>
      $$ThoughtsTableTableManager(_db.attachedDatabase, _db.thoughts);
  $$ExposuresTableTableManager get exposures =>
      $$ExposuresTableTableManager(_db.attachedDatabase, _db.exposures);
}
