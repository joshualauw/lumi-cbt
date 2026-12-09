// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_entries_dao.dart';

// ignore_for_file: type=lint
mixin _$DiaryEntriesDaoMixin on DatabaseAccessor<AppDatabase> {
  $DiaryEntriesTable get diaryEntries => attachedDatabase.diaryEntries;
  DiaryEntriesDaoManager get managers => DiaryEntriesDaoManager(this);
}

class DiaryEntriesDaoManager {
  final _$DiaryEntriesDaoMixin _db;
  DiaryEntriesDaoManager(this._db);
  $$DiaryEntriesTableTableManager get diaryEntries =>
      $$DiaryEntriesTableTableManager(_db.attachedDatabase, _db.diaryEntries);
}
