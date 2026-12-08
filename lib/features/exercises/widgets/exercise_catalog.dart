import 'package:material_ui/material_ui.dart';

import '../logic/exercise_keys.dart';

/// What the Exercises area and an exercise's intro page need to know about an
/// exercise. A new exercise adds an entry here and its own routes.
class ExerciseInfo {
  const ExerciseInfo({
    required this.key,
    required this.name,
    required this.description,
    required this.icon,
    required this.about,
    required this.parts,
    required this.introRoute,
    required this.pickRoute,
    required this.formRoute,
  });

  /// The key its records are stored under.
  final String key;
  final String name;

  /// One line, shown on the card.
  final String description;
  final IconData icon;

  /// A short paragraph for the intro page.
  final String about;

  /// The exercise's parts, in order, named on the intro page.
  final List<String> parts;

  final String introRoute;

  /// Where Start goes: choosing a thought to run the exercise on.
  final String pickRoute;

  /// The path of this exercise's form for one thought. The picker opens it
  /// when a thought is chosen or created.
  final String Function(int thoughtId) formRoute;
}

String _detectiveFormRoute(int thoughtId) =>
    '/exercises/detective/thought/$thoughtId';

/// Detective: look for clues for and against a thought, then write a more
/// realistic one.
const ExerciseInfo detectiveExercise = ExerciseInfo(
  key: ExerciseKeys.detective,
  name: 'Detective',
  description: 'Look for clues for and against a thought.',
  icon: Icons.search,
  about:
      'Pretend to be a detective. Take one anxious thought and look for '
      'clues, then put them together into a more realistic thought.',
  parts: [
    'Clues that make it feel true',
    'Clues that disprove it',
    'A realistic thought',
  ],
  introRoute: '/exercises/detective',
  pickRoute: '/exercises/detective/pick',
  formRoute: _detectiveFormRoute,
);

/// Every exercise, in the order the Exercises area shows them.
const List<ExerciseInfo> exerciseCatalog = [detectiveExercise];
