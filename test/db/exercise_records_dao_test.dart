import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/exercise_records_dao.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  late AppDatabase db;
  late ExerciseRecordsDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.exerciseRecordsDao;
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> newThought(String text) => db.thoughtsDao.createThought(
    priority: ThoughtPriority.medium,
    situation: 'Situation',
    anxiousThought: text,
    rating: 5,
    now: 1000,
  );

  Future<List<ExerciseRecord>> allRecords() =>
      db.select(db.exerciseRecords).get();

  // DE-012
  test('the first save creates the record', () async {
    final id = await newThought('I will fail');

    await dao.saveRecord(
      thoughtId: id,
      exercise: 'detective',
      answers: '{"a":1}',
      now: 2000,
    );

    final rows = await allRecords();
    expect(rows, hasLength(1));
    expect(rows.single.thoughtId, id);
    expect(rows.single.exercise, 'detective');
    expect(rows.single.answers, '{"a":1}');
    expect(rows.single.createdAt, 2000);
    expect(rows.single.updatedAt, 2000);
  });

  // DE-014
  test('saving again keeps one row with the new answers', () async {
    final id = await newThought('I will fail');
    await dao.saveRecord(
      thoughtId: id,
      exercise: 'detective',
      answers: 'first',
      now: 2000,
    );

    await dao.saveRecord(
      thoughtId: id,
      exercise: 'detective',
      answers: 'second',
      now: 3000,
    );

    final rows = await allRecords();
    expect(rows, hasLength(1));
    expect(rows.single.answers, 'second');
    expect(rows.single.createdAt, 2000);
    expect(rows.single.updatedAt, 3000);
  });

  // DE-013
  test(
    'watchRecord returns the saved answers, or null before a save',
    () async {
      final id = await newThought('I will fail');
      expect(await dao.watchRecord(id, 'detective').first, isNull);

      await dao.saveRecord(
        thoughtId: id,
        exercise: 'detective',
        answers: 'saved',
        now: 2000,
      );

      expect(await dao.watchRecord(id, 'detective').first, 'saved');
    },
  );

  // ED-011
  test('watchAnswersByThought maps only thoughts with a record', () async {
    final done = await newThought('Done one');
    final notDone = await newThought('Not done');
    final otherExercise = await newThought('Other exercise');
    await dao.saveRecord(
      thoughtId: done,
      exercise: 'detective',
      answers: 'x',
      now: 2000,
    );
    await dao.saveRecord(
      thoughtId: otherExercise,
      exercise: 'control-check',
      answers: 'y',
      now: 2000,
    );

    final answers = await dao.watchAnswersByThought('detective').first;

    expect(answers, {done: 'x'});
    expect(answers.containsKey(notDone), isFalse);
  });

  // ED-028
  test('watchAnswersByThought follows a save and a delete', () async {
    final id = await newThought('I will fail');
    final seen = <Map<int, String>>[];
    final sub = dao.watchAnswersByThought('detective').listen(seen.add);

    await dao.saveRecord(thoughtId: id, exercise: 'detective', answers: 'a');
    await pumpEventQueue();
    expect(seen.last, {id: 'a'});

    await dao.saveRecord(thoughtId: id, exercise: 'detective', answers: 'b');
    await pumpEventQueue();
    expect(seen.last, {id: 'b'});

    await dao.deleteRecord(id, 'detective');
    await pumpEventQueue();
    expect(seen.last, isEmpty);
    await sub.cancel();
  });

  test('another exercise on the same thought is a separate record', () async {
    final id = await newThought('I will fail');

    await dao.saveRecord(
      thoughtId: id,
      exercise: 'detective',
      answers: 'a',
      now: 2000,
    );
    await dao.saveRecord(
      thoughtId: id,
      exercise: 'control-check',
      answers: 'b',
      now: 2000,
    );

    expect(await allRecords(), hasLength(2));
    expect(await dao.watchRecord(id, 'detective').first, 'a');
    expect(await dao.watchRecord(id, 'control-check').first, 'b');
  });

  // DE-016
  test('deleting a thought removes its records', () async {
    final id = await newThought('I will fail');
    await dao.saveRecord(
      thoughtId: id,
      exercise: 'detective',
      answers: 'x',
      now: 2000,
    );

    await db.thoughtsDao.deleteThought(id);

    expect(await allRecords(), isEmpty);
  });

  group('deleting a record', () {
    // DE-026, DE-028
    test('removes only that thought and exercise', () async {
      final target = await newThought('I will fail');
      final other = await newThought('Nobody likes me');
      for (final (thought, exercise) in [
        (target, 'detective'),
        (target, 'control-check'),
        (other, 'detective'),
      ]) {
        await dao.saveRecord(
          thoughtId: thought,
          exercise: exercise,
          answers: 'x',
          now: 2000,
        );
      }

      await dao.deleteRecord(target, 'detective');

      expect(await dao.watchRecord(target, 'detective').first, isNull);
      expect(await dao.watchRecord(target, 'control-check').first, 'x');
      expect(await dao.watchRecord(other, 'detective').first, 'x');
      expect(await allRecords(), hasLength(2));
    });

    // DE-026
    test('leaves the thought and its belief ratings', () async {
      final id = await newThought('I will fail');
      await dao.saveRecord(
        thoughtId: id,
        exercise: 'detective',
        answers: 'x',
        now: 2000,
      );

      await dao.deleteRecord(id, 'detective');

      final thought = await db.thoughtsDao.watchThought(id).first;
      expect(thought, isNotNull);
      expect(thought!.currentRating, 5);
      expect(await db.select(db.beliefRatings).get(), hasLength(1));
    });

    test('a record that is not there is ignored', () async {
      final id = await newThought('I will fail');

      await dao.deleteRecord(id, 'detective');

      expect(await allRecords(), isEmpty);
    });

    // DE-028
    test('the thought can get a fresh Detective afterwards', () async {
      final id = await newThought('I will fail');
      await dao.saveRecord(
        thoughtId: id,
        exercise: 'detective',
        answers: 'old',
        now: 2000,
      );
      await dao.deleteRecord(id, 'detective');

      await dao.saveRecord(
        thoughtId: id,
        exercise: 'detective',
        answers: 'new',
        now: 3000,
      );

      final rows = await allRecords();
      expect(rows, hasLength(1));
      expect(rows.single.answers, 'new');
      expect(rows.single.createdAt, 3000);
    });
  });

  group('watchRecordsForThought', () {
    // TD-041
    test('maps only the given thought records by exercise key', () async {
      final id = await newThought('I will fail');
      final other = await newThought('Other');
      await dao.saveRecord(thoughtId: id, exercise: 'detective', answers: 'a');
      await dao.saveRecord(
        thoughtId: id,
        exercise: 'control_check',
        answers: 'b',
      );
      await dao.saveRecord(
        thoughtId: other,
        exercise: 'detective',
        answers: 'c',
      );

      expect(await dao.watchRecordsForThought(id).first, {
        'detective': 'a',
        'control_check': 'b',
      });
      expect(await dao.watchRecordsForThought(999).first, isEmpty);
    });

    // TD-059
    test('follows a save and a delete', () async {
      final id = await newThought('I will fail');
      final seen = <Map<String, String>>[];
      final sub = dao.watchRecordsForThought(id).listen(seen.add);

      await dao.saveRecord(thoughtId: id, exercise: 'detective', answers: 'a');
      await pumpEventQueue();
      expect(seen.last, {'detective': 'a'});

      await dao.deleteRecord(id, 'detective');
      await pumpEventQueue();
      expect(seen.last, isEmpty);
      await sub.cancel();
    });
  });
}
