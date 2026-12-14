import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/diary_entries.dart';

part 'diary_entries_dao.g.dart';

/// All reads and writes for diary entries. An entry belongs to a day, given as
/// a `YYYY-MM-DD` key, and a day holds at most one.
@DriftAccessor(tables: [DiaryEntries])
class DiaryEntriesDao extends DatabaseAccessor<AppDatabase>
    with _$DiaryEntriesDaoMixin {
  DiaryEntriesDao(super.attachedDatabase);

  /// The entries whose day falls in [month] (1 to 12) of [year], by day.
  /// Day keys are fixed width, so a text range is a date range.
  Stream<List<DiaryEntry>> watchMonth(int year, int month) {
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
    final query = select(diaryEntries)
      ..where((e) => e.day.isBetweenValues('$prefix-01', '$prefix-31'))
      ..orderBy([(e) => OrderingTerm.asc(e.day)]);
    return query.watch();
  }

  /// The entries whose day falls between [startDay] and [endDay] inclusive,
  /// ordered ascending by day (`YYYY-MM-DD`).
  Stream<List<DiaryEntry>> watchRange(String startDay, String endDay) {
    final query = select(diaryEntries)
      ..where((e) => e.day.isBetweenValues(startDay, endDay))
      ..orderBy([(e) => OrderingTerm.asc(e.day)]);
    return query.watch();
  }

  /// The entry of [day], or null when the day has none.
  Stream<DiaryEntry?> watchDay(String day) {
    return (select(
      diaryEntries,
    )..where((e) => e.day.equals(day))).watchSingleOrNull();
  }

  /// Saves the entry of [day]: changes it in place when there is one, keeping
  /// its created time, otherwise adds it. [mood] must be 0 to 5. [now] is for
  /// tests.
  Future<void> saveEntry({
    required String day,
    required int mood,
    String text = '',
    int? now,
  }) {
    if (mood < 0 || mood > 5) {
      throw ArgumentError.value(mood, 'mood', 'must be from 0 to 5');
    }
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return transaction(() async {
      final updated =
          await (update(diaryEntries)..where((e) => e.day.equals(day))).write(
            DiaryEntriesCompanion(
              mood: Value(mood),
              body: Value(text),
              updatedAt: Value(timestamp),
            ),
          );
      if (updated == 0) {
        await into(diaryEntries).insert(
          DiaryEntriesCompanion.insert(
            day: day,
            mood: mood,
            body: Value(text),
            createdAt: timestamp,
            updatedAt: timestamp,
          ),
        );
      }
    });
  }

  Future<void> deleteEntry(String day) async {
    await (delete(diaryEntries)..where((e) => e.day.equals(day))).go();
  }
}
