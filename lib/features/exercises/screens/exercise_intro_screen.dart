import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/intro_page.dart';
import '../widgets/exercise_catalog.dart';

/// What an exercise is and what its parts are, with Start. Start always
/// works: the picker it opens lets the user create a thought on the spot when
/// none is saved yet.
class ExerciseIntroScreen extends StatelessWidget {
  const ExerciseIntroScreen({super.key, required this.exercise});

  final ExerciseInfo exercise;

  @override
  Widget build(BuildContext context) {
    return IntroPage(
      title: exercise.name,
      icon: exercise.icon,
      about: exercise.about,
      sectionTitle: 'You will write down',
      lines: exercise.parts.labels,
      numbered: true,
      actionLabel: 'Start',
      onAction: () => context.push(exercise.pickRoute),
    );
  }
}
