// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_basics_dao.dart';

// ignore_for_file: type=lint
mixin _$DailyBasicsDaoMixin on DatabaseAccessor<AppDatabase> {
  $DailyBasicsTable get dailyBasics => attachedDatabase.dailyBasics;
  DailyBasicsDaoManager get managers => DailyBasicsDaoManager(this);
}

class DailyBasicsDaoManager {
  final _$DailyBasicsDaoMixin _db;
  DailyBasicsDaoManager(this._db);
  $$DailyBasicsTableTableManager get dailyBasics =>
      $$DailyBasicsTableTableManager(_db.attachedDatabase, _db.dailyBasics);
}
