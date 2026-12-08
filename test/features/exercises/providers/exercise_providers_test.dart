import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/providers/exercise_providers.dart';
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

  // DE-016
  test(
    'the done set gains a thought after a save and loses it on delete',
    () async {
      final id = await newThought();
      final sets = <Set<int>>[];
      final provider = exerciseDoneIdsProvider(ExerciseKeys.detective);
      container.listen(provider, (_, next) {
        final value = next.value;
        if (value != null) sets.add(value);
      }, fireImmediately: true);

      expect(await container.read(provider.future), isEmpty);

      await saveDetective(id, const DetectiveAnswers(statement: 'x'));
      await pumpEventQueue();
      expect(sets.last, {id});

      await db.thoughtsDao.deleteThought(id);
      await pumpEventQueue();
      expect(sets.last, isEmpty);
    },
  );
}
