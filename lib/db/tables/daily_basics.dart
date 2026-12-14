import 'package:drift/drift.dart';

/// One day's daily basics log: optional sleep hours (`> 0` to `24.0`), optional
/// bedtime/wake-up epoch-ms timestamps ([sleepStart], [sleepEnd]), movement
/// (`none`, `light`, `active`), eating (`bad`, `okay`, `good`), and an optional
/// note for each. [day] is the phone's local date (`YYYY-MM-DD`).
@DataClassName('DailyBasicsLog')
class DailyBasics extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text().unique()();
  RealColumn get sleepHours => real().nullable()();
  IntColumn get sleepStart => integer().nullable()();
  IntColumn get sleepEnd => integer().nullable()();
  TextColumn get sleepNote => text().withDefault(const Constant(''))();
  TextColumn get movement => text().nullable()();
  TextColumn get movementNote => text().withDefault(const Constant(''))();
  TextColumn get eating => text().nullable()();
  TextColumn get eatingNote => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}
