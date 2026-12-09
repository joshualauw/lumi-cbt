// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supplement_items_dao.dart';

// ignore_for_file: type=lint
mixin _$SupplementItemsDaoMixin on DatabaseAccessor<AppDatabase> {
  $SupplementItemsTable get supplementItems => attachedDatabase.supplementItems;
  SupplementItemsDaoManager get managers => SupplementItemsDaoManager(this);
}

class SupplementItemsDaoManager {
  final _$SupplementItemsDaoMixin _db;
  SupplementItemsDaoManager(this._db);
  $$SupplementItemsTableTableManager get supplementItems =>
      $$SupplementItemsTableTableManager(
        _db.attachedDatabase,
        _db.supplementItems,
      );
}
