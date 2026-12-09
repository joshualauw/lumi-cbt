import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/exercises/logic/body_feelings_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/doneness.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_and_test_answers.dart';
import 'package:lumi_cbt/features/exercises/providers/exercise_providers.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<int> newThought() => db.thoughtsDao.createThought(
    priority: ThoughtPriority.medium,
    situation: 's',
    anxiousThought: 't',
    rating: 4,
  );

  Future<void> saveDetective(int thoughtId, DetectiveAnswers answers) =>
      db.exerciseRecordsDao.saveRecord(
        thoughtId: thoughtId,
        exercise: ExerciseKeys.detective,
        answers: answers.toJson(),
      );

  // DE-013
  test(
    'the record is null before a save and shows the answers after',
    () async {
      final id = await newThought();
      final seen = <DetectiveAnswers?>[];
      container.listen(detectiveRecordProvider(id), (_, next) {
        if (next.hasValue) seen.add(next.value);
      }, fireImmediately: true);

      expect(await container.read(detectiveRecordProvider(id).future), isNull);

      await saveDetective(
        id,
        const DetectiveAnswers(
          trueClues: ['no reply'],
          disproveClues: ['Sam texted'],
          statement: 'Some people like me',
        ),
      );
      await pumpEventQueue();

      final latest = seen.last!;
      expect(latest.trueClues, ['no reply']);
      expect(latest.disproveClues, ['Sam texted']);
      expect(latest.statement, 'Some people like me');
    },
  );

  // ED-011, ED-026, ED-027, ED-028
  test(
    'doneness follows saves, clears and deletes, and skips no record',
    () async {
      final id = await newThought();
      final other = await newThought();
      final maps = <Map<int, Doneness>>[];
      final provider = exerciseDonenessProvider(ExerciseKeys.detective);
      container.listen(provider, (_, next) {
        final value = next.value;
        if (value != null) maps.add(value);
      }, fireImmediately: true);

      expect(await container.read(provider.future), isEmpty);

      await saveDetective(id, const DetectiveAnswers(statement: 'x'));
      await pumpEventQueue();
      expect(maps.last.keys, [id]);
      expect(maps.last[id]!.done, 1);
      expect(maps.last[id]!.total, 3);
      expect(maps.last.containsKey(other), isFalse);

      await saveDetective(
        id,
        const DetectiveAnswers(trueClues: ['a'], statement: 'x'),
      );
      await pumpEventQueue();
      expect(maps.last[id]!.done, 2);

      await saveDetective(id, const DetectiveAnswers(trueClues: ['a']));
      await pumpEventQueue();
      expect(maps.last[id]!.done, 1);

      await db.exerciseRecordsDao.deleteRecord(id, ExerciseKeys.detective);
      await pumpEventQueue();
      expect(maps.last, isEmpty);
    },
  );

  test('an unknown exercise key gives an empty map', () async {
    final id = await newThought();
    await db.exerciseRecordsDao.saveRecord(
      thoughtId: id,
      exercise: 'unknown',
      answers: '{}',
    );

    final provider = exerciseDonenessProvider('unknown');
    container.listen(provider, (_, _) {}, fireImmediately: true);

    expect(await container.read(provider.future), isEmpty);
  });

  // CC-013, CC-014
  test(
    'the Control check record is null before a save and follows saves',
    () async {
      final id = await newThought();
      final seen = <ControlCheckAnswers?>[];
      container.listen(controlCheckRecordProvider(id), (_, next) {
        if (next.hasValue) seen.add(next.value);
      }, fireImmediately: true);
      await pumpEventQueue();
      expect(seen.last, isNull);

      Future<void> save(ControlLevel level) => db.exerciseRecordsDao.saveRecord(
        thoughtId: id,
        exercise: ExerciseKeys.controlCheck,
        answers: ControlCheckAnswers(control: level, reason: 'why').toJson(),
      );
      await save(ControlLevel.partly);
      await pumpEventQueue();
      expect(seen.last!.control, ControlLevel.partly);
      expect(seen.last!.reason, 'why');

      await save(ControlLevel.outside);
      await pumpEventQueue();
      expect(seen.last!.control, ControlLevel.outside);
      final rows = await db.select(db.exerciseRecords).get();
      expect(rows, hasLength(1));
    },
  );

  test('a Control check does not show up as a Detective', () async {
    final id = await newThought();
    await db.exerciseRecordsDao.saveRecord(
      thoughtId: id,
      exercise: ExerciseKeys.controlCheck,
      answers: const ControlCheckAnswers(control: ControlLevel.partly).toJson(),
    );

    final detective = container.listen(detectiveRecordProvider(id), (_, _) {});
    await pumpEventQueue();

    expect(detective.read().value, isNull);
    detective.close();
  });

  // BF-023, BF-024
  test(
    'the Body feelings record is null before a save and follows saves',
    () async {
      final id = await newThought();
      final seen = <BodyFeelingsAnswers?>[];
      container.listen(bodyFeelingsRecordProvider(id), (_, next) {
        if (next.hasValue) seen.add(next.value);
      }, fireImmediately: true);
      await pumpEventQueue();
      expect(seen.last, isNull);

      Future<void> save(BodyFeelingsAnswers answers) =>
          db.exerciseRecordsDao.saveRecord(
            thoughtId: id,
            exercise: ExerciseKeys.bodyFeelings,
            answers: answers.toJson(),
          );
      await save(
        const BodyFeelingsAnswers(places: [PlaceText(BodyPlace.head, 'numb')]),
      );
      await pumpEventQueue();
      expect(seen.last!.places.single.text, 'numb');

      await save(const BodyFeelingsAnswers(strength: BodyStrength.strong));
      await pumpEventQueue();
      expect(seen.last!.strength, BodyStrength.strong);
      expect(await db.select(db.exerciseRecords).get(), hasLength(1));
    },
  );

  // PA-016, PA-017
  test(
    'the Predict and test record is null before a save and follows saves',
    () async {
      final id = await newThought();
      final seen = <PredictAndTestAnswers?>[];
      container.listen(predictAndTestRecordProvider(id), (_, next) {
        if (next.hasValue) seen.add(next.value);
      }, fireImmediately: true);
      await pumpEventQueue();
      expect(seen.last, isNull);

      Future<void> save(PredictAndTestAnswers answers) =>
          db.exerciseRecordsDao.saveRecord(
            thoughtId: id,
            exercise: ExerciseKeys.predictAndTest,
            answers: answers.toJson(),
          );
      await save(const PredictAndTestAnswers(plan: 'p', prediction: 'q'));
      await pumpEventQueue();
      expect(seen.last!.plan, 'p');
      expect(seen.last!.tested, isFalse);

      await save(
        const PredictAndTestAnswers(
          plan: 'p',
          prediction: 'q',
          tested: true,
          outcome: 'o',
        ),
      );
      await pumpEventQueue();
      expect(seen.last!.tested, isTrue);
      expect(seen.last!.outcome, 'o');
      expect(await db.select(db.exerciseRecords).get(), hasLength(1));
    },
  );

  group('thoughtExercisesProvider', () {
    Future<List<ThoughtExercise>> Function() watch(
      int id,
      List<List<ThoughtExercise>> seen,
    ) {
      final provider = thoughtExercisesProvider(id);
      container.listen(provider, (_, next) {
        final value = next.value;
        if (value != null) seen.add(value);
      }, fireImmediately: true);
      return () => container.read(provider.future);
    }

    List<String> keys(List<ThoughtExercise> list) => [
      for (final e in list) e.exercise.key,
    ];

    // TD-041, TD-043
    test('a thought with no record lists every exercise, none done', () async {
      final id = await newThought();
      final read = watch(id, []);

      final list = await read();
      expect(keys(list), [for (final e in exerciseCatalog) e.key]);
      expect(list.every((e) => e.doneness == null), isTrue);
    });

    // TD-042
    test('exercises come in catalog order, whatever was saved first', () async {
      final id = await newThought();
      await saveDetective(id, const DetectiveAnswers(statement: 'x'));
      await db.exerciseRecordsDao.saveRecord(
        thoughtId: id,
        exercise: ExerciseKeys.controlCheck,
        answers: const ControlCheckAnswers(control: ControlLevel.partly)
            .toJson(),
      );
      final read = watch(id, []);

      final list = await read();
      expect(keys(list), [for (final e in exerciseCatalog) e.key]);
      expect(
        keys(list).indexOf(ExerciseKeys.controlCheck),
        lessThan(keys(list).indexOf(ExerciseKeys.detective)),
      );
    });

    // TD-046, TD-047, TD-067
    test('each carries its doneness, an empty record being 0 of n', () async {
      final id = await newThought();
      await saveDetective(
        id,
        const DetectiveAnswers(disproveClues: ['a'], statement: 'b'),
      );
      await db.exerciseRecordsDao.saveRecord(
        thoughtId: id,
        exercise: ExerciseKeys.bodyFeelings,
        answers: BodyFeelingsAnswers.empty.toJson(),
      );
      final read = watch(id, []);

      final byKey = {for (final e in await read()) e.exercise.key: e.doneness};
      expect(byKey[ExerciseKeys.detective]!.done, 2);
      expect(byKey[ExerciseKeys.detective]!.total, 3);
      expect(byKey[ExerciseKeys.bodyFeelings]!.done, 0);
      expect(byKey[ExerciseKeys.bodyFeelings]!.total, 3);
      expect(byKey[ExerciseKeys.controlCheck], isNull);
    });

    // TD-048, TD-052
    test(
      'a Control check in my control is 2 of 2 with let-go not applicable',
      () async {
        final id = await newThought();
        await db.exerciseRecordsDao.saveRecord(
          thoughtId: id,
          exercise: ExerciseKeys.controlCheck,
          answers: const ControlCheckAnswers(
            control: ControlLevel.inControl,
            reason: 'I can decide',
          ).toJson(),
        );
        final read = watch(id, []);

        final doneness = (await read())
            .firstWhere((e) => e.exercise.key == ExerciseKeys.controlCheck)
            .doneness!;
        expect(doneness.done, 2);
        expect(doneness.total, 2);
        expect(doneness.isComplete, isTrue);
        expect(doneness.parts.last.state, PartState.notApplicable);
      },
    );

    // TD-060, TD-061
    test(
      'a save changes the doneness, a new record fills its entry and a delete '
      'clears it',
      () async {
        final id = await newThought();
        final seen = <List<ThoughtExercise>>[];
        final read = watch(id, seen);
        await read();
        Doneness? of(String key) =>
            seen.last.firstWhere((e) => e.exercise.key == key).doneness;

        expect(of(ExerciseKeys.detective), isNull);

        await saveDetective(id, const DetectiveAnswers(statement: 'x'));
        await pumpEventQueue();
        expect(of(ExerciseKeys.detective)!.done, 1);

        await saveDetective(
          id,
          const DetectiveAnswers(trueClues: ['a'], statement: 'x'),
        );
        await pumpEventQueue();
        expect(of(ExerciseKeys.detective)!.done, 2);
        expect(of(ExerciseKeys.predictAndTest), isNull);

        await db.exerciseRecordsDao.saveRecord(
          thoughtId: id,
          exercise: ExerciseKeys.predictAndTest,
          answers: const PredictAndTestAnswers(plan: 'p').toJson(),
        );
        await pumpEventQueue();
        expect(of(ExerciseKeys.predictAndTest), isNotNull);
        expect(seen.last, hasLength(exerciseCatalog.length));

        await db.exerciseRecordsDao.deleteRecord(id, ExerciseKeys.detective);
        await pumpEventQueue();
        expect(of(ExerciseKeys.detective), isNull);
      },
    );

    test('a record of an unknown exercise is ignored', () async {
      final id = await newThought();
      await db.exerciseRecordsDao.saveRecord(
        thoughtId: id,
        exercise: 'unknown',
        answers: '{}',
      );
      final read = watch(id, []);

      final list = await read();
      expect(keys(list), [for (final e in exerciseCatalog) e.key]);
      expect(list.every((e) => e.doneness == null), isTrue);
    });
  });
}
