import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/daos/exercise_records_dao.dart';
import '../../../db/database_provider.dart';
import '../logic/body_feelings_answers.dart';
import '../logic/control_check_answers.dart';
import '../logic/detective_answers.dart';
import '../logic/doneness/doneness.dart';
import '../logic/exercise_keys.dart';
import '../logic/predict_and_test_answers.dart';
import '../widgets/exercise_catalog.dart';

/// The exercise records DAO of the app database.
final exerciseRecordsDaoProvider = Provider<ExerciseRecordsDao>(
  (ref) => ref.watch(databaseProvider).exerciseRecordsDao,
);

/// A thought's saved Detective, or null when it has none yet.
final detectiveRecordProvider = StreamProvider.family<DetectiveAnswers?, int>(
  (ref, thoughtId) => ref
      .watch(exerciseRecordsDaoProvider)
      .watchRecord(thoughtId, ExerciseKeys.detective)
      .map((json) => json == null ? null : DetectiveAnswers.fromJson(json)),
);

/// A thought's saved Body feelings, or null when it has none yet.
final bodyFeelingsRecordProvider =
    StreamProvider.family<BodyFeelingsAnswers?, int>(
      (ref, thoughtId) => ref
          .watch(exerciseRecordsDaoProvider)
          .watchRecord(thoughtId, ExerciseKeys.bodyFeelings)
          .map(
            (json) => json == null ? null : BodyFeelingsAnswers.fromJson(json),
          ),
    );

/// A thought's saved Predict and test, or null when it has none yet.
final predictAndTestRecordProvider =
    StreamProvider.family<PredictAndTestAnswers?, int>(
      (ref, thoughtId) => ref
          .watch(exerciseRecordsDaoProvider)
          .watchRecord(thoughtId, ExerciseKeys.predictAndTest)
          .map(
            (json) =>
                json == null ? null : PredictAndTestAnswers.fromJson(json),
          ),
    );

/// A thought's saved Control check, or null when it has none yet.
final controlCheckRecordProvider =
    StreamProvider.family<ControlCheckAnswers?, int>(
      (ref, thoughtId) => ref
          .watch(exerciseRecordsDaoProvider)
          .watchRecord(thoughtId, ExerciseKeys.controlCheck)
          .map(
            (json) => json == null ? null : ControlCheckAnswers.fromJson(json),
          ),
    );

/// The doneness of the exercise with this key, by thought id. A thought
/// with no record of it is not in the map; an unknown key gives an empty map.
final exerciseDonenessProvider =
    StreamProvider.family<Map<int, Doneness>, String>((ref, exercise) {
      final parts = exerciseByKey(exercise)?.parts;
      return ref
          .watch(exerciseRecordsDaoProvider)
          .watchAnswersByThought(exercise)
          .map(
            (answers) => parts == null
                ? const <int, Doneness>{}
                : {
                    for (final e in answers.entries)
                      e.key: parts.evaluate(e.value),
                  },
          );
    });

/// One exercise on a thought's page. [doneness] is null when the thought has
/// no record of it, which is not the same as a record with nothing filled.
class ThoughtExercise {
  const ThoughtExercise(this.exercise, this.doneness);

  final ExerciseInfo exercise;
  final Doneness? doneness;
}

/// Every exercise, in the order the app lists exercises, each with its
/// doneness for the thought or null when the thought has no record of it.
final thoughtExercisesProvider =
    StreamProvider.family<List<ThoughtExercise>, int>(
      (ref, thoughtId) => ref
          .watch(exerciseRecordsDaoProvider)
          .watchRecordsForThought(thoughtId)
          .map(
            (records) => [
              for (final exercise in exerciseCatalog)
                ThoughtExercise(exercise, switch (records[exercise.key]) {
                  final answers? => exercise.parts.evaluate(answers),
                  null => null,
                }),
            ],
          ),
    );
