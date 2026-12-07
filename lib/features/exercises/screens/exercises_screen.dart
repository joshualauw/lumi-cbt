import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../widgets/exercise_card.dart';
import '../widgets/exercise_catalog.dart';

/// The Exercises area: one card per exercise. Tapping a card opens that
/// exercise's intro page.
class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Its own Scaffold and app bar, like the Thoughts area, so the cards
    // start below the status bar.
    return Scaffold(
      appBar: AppBar(title: const Text('Exercises')),
      body: ListView.separated(
        padding: const EdgeInsets.all(Spacing.lg),
        itemCount: exerciseCatalog.length,
        separatorBuilder: (_, _) => const SizedBox(height: Spacing.lg),
        itemBuilder: (context, index) {
          final exercise = exerciseCatalog[index];
          return ExerciseCard(
            exercise: exercise,
            onTap: () => context.push(exercise.introRoute),
          );
        },
      ),
    );
  }
}
