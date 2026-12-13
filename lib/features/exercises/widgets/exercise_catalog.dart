import 'package:material_ui/material_ui.dart';

import '../logic/body_feelings_answers.dart';
import '../logic/body_feelings_parts.dart';
import '../logic/brace_yourself_answers.dart';
import '../logic/brace_yourself_parts.dart';
import '../logic/control_check_answers.dart';
import '../logic/control_check_parts.dart';
import '../logic/detective_answers.dart';
import '../logic/detective_parts.dart';
import '../logic/doneness.dart';
import '../logic/predict_outcome_answers.dart';
import '../logic/predict_outcome_parts.dart';
import '../logic/exercise_keys.dart';
import '../screens/body_feelings_form_screen.dart';
import '../screens/body_feelings_screen.dart';
import '../screens/brace_yourself_form_screen.dart';
import '../screens/brace_yourself_screen.dart';
import '../screens/control_check_form_screen.dart';
import '../screens/control_check_screen.dart';
import '../screens/detective_form_screen.dart';
import '../screens/detective_screen.dart';
import '../screens/predict_outcome_form_screen.dart';
import '../screens/predict_outcome_screen.dart';

/// What the thought detail, intro sheet and router need to know about an
/// exercise. A new exercise is one entry here: its form route comes from
/// [slug] and its form from [formBuilder].
class ExerciseInfo {
  const ExerciseInfo({
    required this.key,
    required this.slug,
    required this.name,
    required this.icon,
    required this.about,
    required this.parts,
    required this.viewBuilder,
    required this.formBuilder,
    required this.readOnlySectionsBuilder,
  });

  final String key;

  /// The exercise's name in paths, for example `detective`.
  final String slug;
  final String name;
  final IconData icon;
  final String about;

  /// The exercise's named parts: the intro sheet lists their labels and
  /// doneness counts them.
  final ExercisePartList parts;

  /// Builds this exercise's read-only view screen for one thought.
  final Widget Function(int thoughtId) viewBuilder;

  /// Builds this exercise's edit form for one thought.
  final Widget Function(int thoughtId) formBuilder;

  /// Builds this exercise's read-only answer sections from stored JSON text.
  final List<Widget> Function(String rawAnswers) readOnlySectionsBuilder;

  /// The prefix of this exercise's routes.
  String get basePath => '/exercises/$slug';

  /// The view screen's route pattern, with the thought id as a path parameter.
  String get viewPath => '$basePath/thought/:thoughtId';

  /// The edit form's route pattern, with the thought id as a path parameter.
  String get editPath => '$basePath/thought/:thoughtId/edit';

  /// The path of this exercise's view screen for one thought.
  String viewRoute(int thoughtId) => '$basePath/thought/$thoughtId';

  /// The path of this exercise's edit form for one thought.
  String editRoute(int thoughtId) => '$basePath/thought/$thoughtId/edit';
}

Widget _bodyFeelingsView(int thoughtId) =>
    BodyFeelingsScreen(thoughtId: thoughtId);

Widget _bodyFeelingsForm(int thoughtId) =>
    BodyFeelingsFormScreen(thoughtId: thoughtId);

Widget _controlCheckView(int thoughtId) =>
    ControlCheckScreen(thoughtId: thoughtId);

Widget _controlCheckForm(int thoughtId) =>
    ControlCheckFormScreen(thoughtId: thoughtId);

Widget _braceYourselfView(int thoughtId) =>
    BraceYourselfScreen(thoughtId: thoughtId);

Widget _braceYourselfForm(int thoughtId) =>
    BraceYourselfFormScreen(thoughtId: thoughtId);

Widget _detectiveView(int thoughtId) => DetectiveScreen(thoughtId: thoughtId);

Widget _detectiveForm(int thoughtId) =>
    DetectiveFormScreen(thoughtId: thoughtId);

Widget _predictOutcomeView(int thoughtId) =>
    PredictOutcomeScreen(thoughtId: thoughtId);

Widget _predictOutcomeForm(int thoughtId) =>
    PredictOutcomeFormScreen(thoughtId: thoughtId);

List<Widget> _controlCheckSections(String raw) =>
    buildControlCheckSections(ControlCheckAnswers.fromJson(raw));

List<Widget> _bodyFeelingsSections(String raw) =>
    buildBodyFeelingsSections(BodyFeelingsAnswers.fromJson(raw));

List<Widget> _detectiveSections(String raw) =>
    buildDetectiveSections(DetectiveAnswers.fromJson(raw));

List<Widget> _predictOutcomeSections(String raw) =>
    buildPredictOutcomeSections(PredictOutcomeAnswers.fromJson(raw));

List<Widget> _braceYourselfSections(String raw) =>
    buildBraceYourselfSections(BraceYourselfAnswers.fromJson(raw));

/// Control check: sort out how much of a thought is in the user's control.
const ExerciseInfo controlCheckExercise = ExerciseInfo(
  key: ExerciseKeys.controlCheck,
  slug: 'control-check',
  name: 'Control check',
  icon: Icons.tune,
  about:
      'Some worries are about things you can change and some are not. Take '
      'one anxious thought and work out how much of it is in your control.',
  parts: controlCheckParts,
  viewBuilder: _controlCheckView,
  formBuilder: _controlCheckForm,
  readOnlySectionsBuilder: _controlCheckSections,
);

/// Body feelings: notice where a thought is felt in the body and what it
/// feels like there.
const ExerciseInfo bodyFeelingsExercise = ExerciseInfo(
  key: ExerciseKeys.bodyFeelings,
  slug: 'body-feelings',
  name: 'Body feelings',
  icon: Icons.accessibility_new,
  about:
      'Thoughts often show up in the body before we can name them. Take one '
      'anxious thought and notice where you feel it and what it feels like.',
  parts: bodyFeelingsParts,
  viewBuilder: _bodyFeelingsView,
  formBuilder: _bodyFeelingsForm,
  readOnlySectionsBuilder: _bodyFeelingsSections,
);

/// Detective: look for clues for and against a thought, then write a more
/// realistic one.
const ExerciseInfo detectiveExercise = ExerciseInfo(
  key: ExerciseKeys.detective,
  slug: 'detective',
  name: 'Detective',
  icon: Icons.search,
  about:
      'Pretend to be a detective. Take one anxious thought and look for '
      'clues, then put them together into a more realistic thought.',
  parts: detectiveParts,
  viewBuilder: _detectiveView,
  formBuilder: _detectiveForm,
  readOnlySectionsBuilder: _detectiveSections,
);

/// Predict the outcome: think through the worst, best and most likely thing
/// that could happen.
const ExerciseInfo predictOutcomeExercise = ExerciseInfo(
  key: ExerciseKeys.predictOutcome,
  slug: 'predict-the-outcome',
  name: 'Predict the outcome',
  icon: Icons.visibility_outlined,
  about:
      'Worry often jumps straight to the worst case. Take one anxious thought '
      'and write what could happen at worst, at best and most likely.',
  parts: predictOutcomeParts,
  viewBuilder: _predictOutcomeView,
  formBuilder: _predictOutcomeForm,
  readOnlySectionsBuilder: _predictOutcomeSections,
);

/// Brace yourself: think ahead about a situation, what to do if forced into
/// it again, and possible solutions with their pros and cons.
const ExerciseInfo braceYourselfExercise = ExerciseInfo(
  key: ExerciseKeys.braceYourself,
  slug: 'brace-yourself',
  name: 'Brace yourself',
  icon: Icons.shield_outlined,
  about:
      'Facing a situation again is easier when you have thought it through. '
      'Take one anxious thought, write what you would do, and weigh possible '
      'solutions with their pros and cons.',
  parts: braceYourselfParts,
  viewBuilder: _braceYourselfView,
  formBuilder: _braceYourselfForm,
  readOnlySectionsBuilder: _braceYourselfSections,
);

/// Looks up an exercise by its route [slug], or returns null if unknown.
ExerciseInfo? exerciseBySlug(String slug) {
  for (final exercise in exerciseCatalog) {
    if (exercise.slug == slug) return exercise;
  }
  return null;
}

/// Every exercise, in the order the app lists them on a thought.
const List<ExerciseInfo> exerciseCatalog = [
  controlCheckExercise,
  bodyFeelingsExercise,
  detectiveExercise,
  predictOutcomeExercise,
  braceYourselfExercise,
];
