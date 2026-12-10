import 'package:material_ui/material_ui.dart';

import '../logic/doneness/body_feelings_parts.dart';
import '../logic/doneness/brace_yourself_parts.dart';
import '../logic/doneness/control_check_parts.dart';
import '../logic/doneness/detective_parts.dart';
import '../logic/doneness/doneness.dart';
import '../logic/exercise_keys.dart';
import '../screens/body_feelings_form_screen.dart';
import '../screens/brace_yourself_form_screen.dart';
import '../screens/control_check_form_screen.dart';
import '../screens/detective_form_screen.dart';

/// What the Exercises area, an exercise's picker and the router need to
/// know about an exercise. A new exercise is one entry here: its routes come
/// from [slug] and its form from [formBuilder].
class ExerciseInfo {
  const ExerciseInfo({
    required this.key,
    required this.slug,
    required this.name,
    required this.description,
    required this.icon,
    required this.about,
    required this.parts,
    required this.formBuilder,
  });

  final String key;

  /// The exercise's name in paths, for example `detective`.
  final String slug;
  final String name;
  final String description;
  final IconData icon;
  final String about;

  /// The exercise's named parts: the intro sheet lists their labels and
  /// doneness counts them.
  final ExercisePartList parts;

  /// Builds this exercise's form for one thought.
  final Widget Function(int thoughtId) formBuilder;

  /// The prefix of this exercise's routes.
  String get basePath => '/exercises/$slug';
  String get pickRoute => '$basePath/pick';

  /// The form's route pattern, with the thought id as a path parameter.
  String get formPath => '$basePath/thought/:thoughtId';

  /// The path of this exercise's form for one thought. The picker opens it
  /// when a thought is chosen or created.
  String formRoute(int thoughtId) => '$basePath/thought/$thoughtId';
}

Widget _bodyFeelingsForm(int thoughtId) =>
    BodyFeelingsFormScreen(thoughtId: thoughtId);

Widget _controlCheckForm(int thoughtId) =>
    ControlCheckFormScreen(thoughtId: thoughtId);

Widget _braceYourselfForm(int thoughtId) =>
    BraceYourselfFormScreen(thoughtId: thoughtId);

Widget _detectiveForm(int thoughtId) =>
    DetectiveFormScreen(thoughtId: thoughtId);

/// Control check: sort out how much of a thought is in the user's control.
const ExerciseInfo controlCheckExercise = ExerciseInfo(
  key: ExerciseKeys.controlCheck,
  slug: 'control-check',
  name: 'Control check',
  description: 'Sort out how much of a thought is in your control.',
  icon: Icons.tune,
  about:
      'Some worries are about things you can change and some are not. Take '
      'one anxious thought and work out how much of it is in your control.',
  parts: controlCheckParts,
  formBuilder: _controlCheckForm,
);

/// Body feelings: notice where a thought is felt in the body and what it
/// feels like there.
const ExerciseInfo bodyFeelingsExercise = ExerciseInfo(
  key: ExerciseKeys.bodyFeelings,
  slug: 'body-feelings',
  name: 'Body feelings',
  description: 'Notice where a thought shows up in your body.',
  icon: Icons.accessibility_new,
  about:
      'Thoughts often show up in the body before we can name them. Take one '
      'anxious thought and notice where you feel it and what it feels like.',
  parts: bodyFeelingsParts,
  formBuilder: _bodyFeelingsForm,
);

/// Detective: look for clues for and against a thought, then write a more
/// realistic one.
const ExerciseInfo detectiveExercise = ExerciseInfo(
  key: ExerciseKeys.detective,
  slug: 'detective',
  name: 'Detective',
  description: 'Look for clues for and against a thought.',
  icon: Icons.search,
  about:
      'Pretend to be a detective. Take one anxious thought and look for '
      'clues, then put them together into a more realistic thought.',
  parts: detectiveParts,
  formBuilder: _detectiveForm,
);

/// Brace yourself: think ahead about a situation, what to do if forced into
/// it again, and what could happen at worst, at best and most likely.
const ExerciseInfo braceYourselfExercise = ExerciseInfo(
  key: ExerciseKeys.braceYourself,
  slug: 'brace-yourself',
  name: 'Brace yourself',
  description: 'Think ahead about what could happen and what you would do.',
  icon: Icons.shield_outlined,
  about:
      'Facing a situation again is easier when you have thought it through. '
      'Take one anxious thought and write what you would do, and what could '
      'happen at worst, at best and most likely.',
  parts: braceYourselfParts,
  formBuilder: _braceYourselfForm,
);

/// Every exercise, in the order the Exercises area shows them.
const List<ExerciseInfo> exerciseCatalog = [
  controlCheckExercise,
  bodyFeelingsExercise,
  detectiveExercise,
  braceYourselfExercise,
];

/// The exercise stored under [key], or null when no exercise has that key.
ExerciseInfo? exerciseByKey(String key) {
  for (final exercise in exerciseCatalog) {
    if (exercise.key == key) return exercise;
  }
  return null;
}
