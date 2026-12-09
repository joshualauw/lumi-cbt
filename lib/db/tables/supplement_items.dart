import 'package:drift/drift.dart';

/// One item of a list-style supplement, such as a coping method in the Coping
/// kit. Not tied to any thought. [supplement] is a key owned by the
/// supplements feature (for example `coping_kit`); [details] is empty text
/// when there are none. Timestamps are epoch milliseconds.
@TableIndex(name: 'supplement_items_supplement_idx', columns: {#supplement})
class SupplementItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get supplement => text()();
  TextColumn get title => text()();
  TextColumn get details => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
