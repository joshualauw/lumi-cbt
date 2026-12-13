import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/daos/exercise_records_dao.dart';
import '../../../db/database_provider.dart';
import '../logic/body_feelings_answers.dart';
import '../logic/control_check_answers.dart';
import '../logic/detective_answers.dart';
import '../logic/brace_yourself_answers.dart';
import '../logic/predict_outcome_answers.dart';
import '../logic/doneness.dart';
import '../logic/exercise_keys.dart';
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

/// A thought's saved Brace yourself, or null when it has none yet.
final braceYourselfRecordProvider =
    StreamProvider.family<BraceYourselfAnswers?, int>(
      (ref, thoughtId) => ref
          .watch(exerciseRecordsDaoProvider)
          .watchRecord(thoughtId, ExerciseKeys.braceYourself)
          .map(
            (json) => json == null ? null : BraceYourselfAnswers.fromJson(json),
          ),
    );

/// A thought's saved Predict the outcome, or null when it has none yet.
final predictOutcomeRecordProvider =
    StreamProvider.family<PredictOutcomeAnswers?, int>(
      (ref, thoughtId) => ref
          .watch(exerciseRecordsDaoProvider)
          .watchRecord(thoughtId, ExerciseKeys.predictOutcome)
          .map(
            (json) => json == null ? null : PredictOutcomeAnswers.fromJson(json),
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

/// The raw saved JSON answers of one exercise on a thought, or null when
/// unattempted.
final rawExerciseRecordProvider =
    StreamProvider.family<String?, ({int thoughtId, String exerciseKey})>(
      (ref, key) => ref
          .watch(exerciseRecordsDaoProvider)
          .watchRecord(key.thoughtId, key.exerciseKey),
    );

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
