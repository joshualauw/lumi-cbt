import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> createThought(String text) => db.thoughtsDao.createThought(
    priority: ThoughtPriority.medium,
    situation: 'Stand-up',
    anxiousThought: text,
    rating: 7,
    now: 1000,
  );

  Future<Exposure> createExposure(int thoughtId, String day, {int score = 8}) async {
    await db.exposuresDao.saveExposure(
      thoughtId: thoughtId,
      day: day,
      score: score,
      note: 'Went fine',
      now: 2000,
    );
    return (await db.exposuresDao.findForDay(thoughtId, day))!;
  }

  test('ExposuresDao.watchById emits live updates and null after delete', () async {
    final t = await createThought('Freeze up');
    final e = await createExposure(t, '2026-12-08', score: 6);

    final first = await db.exposuresDao.watchById(e.id).first;
    expect(first?.score, 6);

    await db.exposuresDao.saveExposure(
      thoughtId: t,
      day: '2026-12-08',
      score: 9,
      note: 'Updated',
      now: 3000,
    );
    final updated = await db.exposuresDao.watchById(e.id).first;
    expect(updated?.id, e.id);
    expect(updated?.score, 9);

    await db.exposuresDao.deleteExposure(e.id);
    expect(await db.exposuresDao.watchById(e.id).first, isNull);
  });

  // EC-015
  test('saveComparison inserts, trims, and updates in place preserving createdAt', () async {
    final t = await createThought('Freeze up');
    final e = await createExposure(t, '2026-12-08');

    await db.exposureComparisonsDao.saveComparison(
      exposureId: e.id,
      exercise: ExerciseKeys.detective,
      text: '  First version  ',
      now: 4000,
    );
    final created = await db.exposureComparisonsDao
        .watchOne(e.id, ExerciseKeys.detective)
        .first;
    expect(created?.body, 'First version');
    expect(created?.createdAt, 4000);
    expect(created?.updatedAt, 4000);

    await db.exposureComparisonsDao.saveComparison(
      exposureId: e.id,
      exercise: ExerciseKeys.detective,
      text: 'Updated version',
      now: 5000,
    );
    final updated = await db.exposureComparisonsDao
        .watchOne(e.id, ExerciseKeys.detective)
        .first;
    expect(updated?.id, created?.id);
    expect(updated?.body, 'Updated version');
    expect(updated?.createdAt, 4000);
    expect(updated?.updatedAt, 5000);
  });

  // EC-016
  test('saving blank or whitespace-only text removes the comparison', () async {
    final t = await createThought('Freeze up');
    final e = await createExposure(t, '2026-12-08');

    await db.exposureComparisonsDao.saveComparison(
      exposureId: e.id,
      exercise: ExerciseKeys.detective,
      text: 'Held up well',
      now: 4000,
    );
    expect(
      await db.exposureComparisonsDao.watchForExposure(e.id).first,
      hasLength(1),
    );

    await db.exposureComparisonsDao.saveComparison(
      exposureId: e.id,
      exercise: ExerciseKeys.detective,
      text: '   ',
      now: 5000,
    );
    expect(
      await db.exposureComparisonsDao.watchForExposure(e.id).first,
      isEmpty,
    );
  });

  // EC-018
  test('comparisons are isolated per exposure', () async {
    final t = await createThought('Freeze up');
    final e1 = await createExposure(t, '2026-12-07');
    final e2 = await createExposure(t, '2026-12-08');

    await db.exposureComparisonsDao.saveComparison(
      exposureId: e1.id,
      exercise: ExerciseKeys.detective,
      text: 'Day 1 comparison',
      now: 4000,
    );

    final map1 = await db.exposureComparisonsDao.watchForExposure(e1.id).first;
    final map2 = await db.exposureComparisonsDao.watchForExposure(e2.id).first;
    expect(map1[ExerciseKeys.detective]?.body, 'Day 1 comparison');
    expect(map2, isEmpty);
  });

  // EC-019
  test('deleting an exposure cascades and deletes its comparisons', () async {
    final t = await createThought('Freeze up');
    final e = await createExposure(t, '2026-12-08');
    await db.exposureComparisonsDao.saveComparison(
      exposureId: e.id,
      exercise: ExerciseKeys.detective,
      text: 'A',
    );
    await db.exposureComparisonsDao.saveComparison(
      exposureId: e.id,
      exercise: ExerciseKeys.controlCheck,
      text: 'B',
    );

    await db.exposuresDao.deleteExposure(e.id);
    final remaining = await db.select(db.exposureComparisons).get();
    expect(remaining, isEmpty);
  });

  // EC-020
  test('deleting a thought cascades and deletes its exposures comparisons', () async {
    final t = await createThought('Freeze up');
    final e = await createExposure(t, '2026-12-08');
    await db.exposureComparisonsDao.saveComparison(
      exposureId: e.id,
      exercise: ExerciseKeys.detective,
      text: 'A',
    );

    await db.thoughtsDao.deleteThought(t);
    final remaining = await db.select(db.exposureComparisons).get();
    expect(remaining, isEmpty);
  });

  // EC-021, EC-022
  test('deleting an exercise record removes only its comparisons; editing keeps them', () async {
    final t1 = await createThought('Thought 1');
    final t2 = await createThought('Thought 2');
    await db.exerciseRecordsDao.saveRecord(
      thoughtId: t1,
      exercise: ExerciseKeys.detective,
      answers: '{}',
    );
    await db.exerciseRecordsDao.saveRecord(
      thoughtId: t1,
      exercise: ExerciseKeys.controlCheck,
      answers: '{}',
    );
    await db.exerciseRecordsDao.saveRecord(
      thoughtId: t2,
      exercise: ExerciseKeys.detective,
      answers: '{}',
    );

    final e1 = await createExposure(t1, '2026-12-08');
    final e2 = await createExposure(t2, '2026-12-08');

    await db.exposureComparisonsDao.saveComparison(
      exposureId: e1.id,
      exercise: ExerciseKeys.detective,
      text: 'T1 detective',
    );
    await db.exposureComparisonsDao.saveComparison(
      exposureId: e1.id,
      exercise: ExerciseKeys.controlCheck,
      text: 'T1 control',
    );
    await db.exposureComparisonsDao.saveComparison(
      exposureId: e2.id,
      exercise: ExerciseKeys.detective,
      text: 'T2 detective',
    );

    // Editing exercise keeps comparison intact
    await db.exerciseRecordsDao.saveRecord(
      thoughtId: t1,
      exercise: ExerciseKeys.detective,
      answers: '{"statement":"Updated"}',
    );
    expect(
      (await db.exposureComparisonsDao
              .watchOne(e1.id, ExerciseKeys.detective)
              .first)
          ?.body,
      'T1 detective',
    );

    // Deleting Detective on t1 removes only t1's Detective comparison
    await db.exerciseRecordsDao.deleteRecord(t1, ExerciseKeys.detective);
    expect(
      await db.exposureComparisonsDao
          .watchOne(e1.id, ExerciseKeys.detective)
          .first,
      isNull,
    );
    expect(
      (await db.exposureComparisonsDao
              .watchOne(e1.id, ExerciseKeys.controlCheck)
              .first)
          ?.body,
      'T1 control',
    );
    expect(
      (await db.exposureComparisonsDao
              .watchOne(e2.id, ExerciseKeys.detective)
              .first)
          ?.body,
      'T2 detective',
    );
  });
}
