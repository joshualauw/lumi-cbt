import 'package:drift/drift.dart';

import '../../features/diary/logic/daily_basics.dart';
import '../app_database.dart';
import '../tables/daily_basics.dart';

part 'daily_basics_dao.g.dart';

/// All reads and writes for daily basics logs. At most one log exists per day
/// (`YYYY-MM-DD`).
@DriftAccessor(tables: [DailyBasics])
class DailyBasicsDao extends DatabaseAccessor<AppDatabase>
    with _$DailyBasicsDaoMixin {
  DailyBasicsDao(super.attachedDatabase);

  /// The daily basics log of [day], or null when nothing is logged.
  Stream<DailyBasicsLog?> watchDay(String day) {
    return (select(
      dailyBasics,
    )..where((e) => e.day.equals(day))).watchSingleOrNull();
  }

  /// The daily basics logs whose day falls between [startDay] and [endDay]
  /// inclusive, ordered ascending by day (`YYYY-MM-DD`).
  Stream<List<DailyBasicsLog>> watchRange(String startDay, String endDay) {
    final query = select(dailyBasics)
      ..where((e) => e.day.isBetweenValues(startDay, endDay))
      ..orderBy([(e) => OrderingTerm.asc(e.day)]);
    return query.watch();
  }

  /// Saves the daily basics log of [day]: updates in place when one exists
  /// (preserving `createdAt`), inserts otherwise, or deletes any existing row
  /// when every value is unset and every trimmed note is empty.
  Future<void> saveForDay({
    required String day,
    double? sleepHours,
    int? sleepStart,
    int? sleepEnd,
    String sleepNote = '',
    String? movement,
    String movementNote = '',
    String? eating,
    String eatingNote = '',
    int? now,
  }) {
    if (sleepHours != null && !isValidSleepHours(sleepHours)) {
      throw ArgumentError.value(
        sleepHours,
        'sleepHours',
        'must be > 0 and <= 24.0',
      );
    }
    if (sleepStart != null && sleepEnd != null && sleepEnd <= sleepStart) {
      throw ArgumentError('sleepEnd must be after sleepStart');
    }
    if (movement != null && MovementLevel.fromName(movement) == null) {
      throw ArgumentError.value(movement, 'movement', 'invalid movement level');
    }
    if (eating != null && EatingQuality.fromName(eating) == null) {
      throw ArgumentError.value(eating, 'eating', 'invalid eating quality');
    }

    final cleanSleepNote = sleepNote.trim();
    final cleanMovementNote = movementNote.trim();
    final cleanEatingNote = eatingNote.trim();

    if (sleepHours == null &&
        sleepStart == null &&
        sleepEnd == null &&
        movement == null &&
        eating == null &&
        cleanSleepNote.isEmpty &&
        cleanMovementNote.isEmpty &&
        cleanEatingNote.isEmpty) {
      return deleteForDay(day);
    }

    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return transaction(() async {
      final updated =
          await (update(dailyBasics)..where((e) => e.day.equals(day))).write(
            DailyBasicsCompanion(
              sleepHours: Value(sleepHours),
              sleepStart: Value(sleepStart),
              sleepEnd: Value(sleepEnd),
              sleepNote: Value(cleanSleepNote),
              movement: Value(movement),
              movementNote: Value(cleanMovementNote),
              eating: Value(eating),
              eatingNote: Value(cleanEatingNote),
              updatedAt: Value(timestamp),
            ),
          );
      if (updated == 0) {
        await into(dailyBasics).insert(
          DailyBasicsCompanion.insert(
            day: day,
            sleepHours: Value(sleepHours),
            sleepStart: Value(sleepStart),
            sleepEnd: Value(sleepEnd),
            sleepNote: Value(cleanSleepNote),
            movement: Value(movement),
            movementNote: Value(cleanMovementNote),
            eating: Value(eating),
            eatingNote: Value(cleanEatingNote),
            createdAt: timestamp,
            updatedAt: timestamp,
          ),
        );
      }
    });
  }

  Future<void> deleteForDay(String day) async {
    await (delete(dailyBasics)..where((e) => e.day.equals(day))).go();
  }
}
