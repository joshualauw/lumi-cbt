import 'package:drift/drift.dart';

/// One diary entry: how a day felt. Not tied to a thought. [day] is the
/// phone's local date as `YYYY-MM-DD` and is unique, so a day holds at most one
/// entry. [mood] is 0 to 5. [body] is empty text when nothing was written.
/// Timestamps are epoch milliseconds.
class DiaryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text().unique()();
  IntColumn get mood => integer()();
  TextColumn get body => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
