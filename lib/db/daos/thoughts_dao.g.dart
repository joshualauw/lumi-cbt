// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'thoughts_dao.dart';

// ignore_for_file: type=lint
mixin _$ThoughtsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ThoughtsTable get thoughts => attachedDatabase.thoughts;
  $BeliefRatingsTable get beliefRatings => attachedDatabase.beliefRatings;
  ThoughtsDaoManager get managers => ThoughtsDaoManager(this);
}

class ThoughtsDaoManager {
  final _$ThoughtsDaoMixin _db;
  ThoughtsDaoManager(this._db);
  $$ThoughtsTableTableManager get thoughts =>
      $$ThoughtsTableTableManager(_db.attachedDatabase, _db.thoughts);
  $$BeliefRatingsTableTableManager get beliefRatings =>
      $$BeliefRatingsTableTableManager(_db.attachedDatabase, _db.beliefRatings);
}
