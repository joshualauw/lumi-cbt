import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/daos/exercise_records_dao.dart';
import '../../../db/database_provider.dart';
import '../logic/body_feelings_answers.dart';
import '../logic/control_check_answers.dart';
import '../logic/detective_answers.dart';
import '../logic/exercise_keys.dart';
import '../logic/predict_and_test_answers.dart';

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

/// The ids of the thoughts that already have the exercise with this key.
final exerciseDoneIdsProvider = StreamProvider.family<Set<int>, String>(
  (ref, exercise) =>
      ref.watch(exerciseRecordsDaoProvider).watchDoneThoughtIds(exercise),
);
