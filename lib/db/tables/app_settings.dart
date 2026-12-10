import 'package:drift/drift.dart';

/// One small preference of this phone, such as the theme choice. Not the
/// user's data: it is never part of a Backup and Delete everything leaves it.
/// [key] names the setting and is its identity; [value] is its text. Time is
/// epoch milliseconds.
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {key};
}
