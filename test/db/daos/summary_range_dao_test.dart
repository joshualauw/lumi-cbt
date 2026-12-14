import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  // SU-036, SU-037
  test('DiaryEntriesDao.watchRange returns inclusive ascending entries and reacts live', () async {
    await db.diaryEntriesDao.saveEntry(day: '2026-11-29', mood: 1, now: 1);
    await db.diaryEntriesDao.saveEntry(day: '2026-11-30', mood: 2, now: 2);
    await db.diaryEntriesDao.saveEntry(day: '2026-12-06', mood: 5, now: 3);
    await db.diaryEntriesDao.saveEntry(day: '2026-12-07', mood: 4, now: 4);

    final initial = await db.diaryEntriesDao
        .watchRange('2026-11-30', '2026-12-06')
        .first;
    expect(initial.map((e) => e.day), ['2026-11-30', '2026-12-06']);

    await db.diaryEntriesDao.saveEntry(day: '2026-12-02', mood: 3, now: 5);
    final updated = await db.diaryEntriesDao
        .watchRange('2026-11-30', '2026-12-06')
        .first;
    expect(updated.map((e) => e.day), [
      '2026-11-30',
      '2026-12-02',
      '2026-12-06',
    ]);

    await db.diaryEntriesDao.deleteEntry('2026-12-02');
    final afterDelete = await db.diaryEntriesDao
        .watchRange('2026-11-30', '2026-12-06')
        .first;
    expect(afterDelete.map((e) => e.day), ['2026-11-30', '2026-12-06']);
  });

  // SU-036, SU-037
  test('DailyBasicsDao.watchRange returns inclusive cross-year range and reacts live', () async {
    await db.dailyBasicsDao.saveForDay(
      day: '2026-12-27',
      sleepHours: 7.0,
      now: 1,
    );
    await db.dailyBasicsDao.saveForDay(
      day: '2026-12-28',
      sleepHours: 8.0,
      now: 2,
    );
    await db.dailyBasicsDao.saveForDay(
      day: '2027-01-03',
      movement: 'active',
      now: 3,
    );
    await db.dailyBasicsDao.saveForDay(
      day: '2027-01-04',
      eating: 'good',
      now: 4,
    );

    final range = await db.dailyBasicsDao
        .watchRange('2026-12-28', '2027-01-03')
        .first;
    expect(range.map((e) => e.day), ['2026-12-28', '2027-01-03']);

    await db.dailyBasicsDao.deleteForDay('2026-12-28');
    await db.dailyBasicsDao.deleteForDay('2027-01-03');
    final empty = await db.dailyBasicsDao
        .watchRange('2026-12-28', '2027-01-03')
        .first;
    expect(empty, isEmpty);
  });
}
