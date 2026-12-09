import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/spacing.dart';
import '../../providers/exercise_providers.dart';
import 'thought_exercise_card.dart';

/// Every exercise as a card under an Exercises title, attempted or not.
/// Nothing is shown, title included, while loading or on an error.
class ThoughtExercisesSection extends ConsumerWidget {
  const ThoughtExercisesSection({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercises =
        ref.watch(thoughtExercisesProvider(thoughtId)).value ??
        const <ThoughtExercise>[];
    if (exercises.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Spacing.xl),
        Text('Exercises', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        for (var i = 0; i < exercises.length; i++) ...[
          if (i > 0) const SizedBox(height: Spacing.lg),
          ThoughtExerciseCard(
            exercise: exercises[i].exercise,
            doneness: exercises[i].doneness,
            onTap: () =>
                context.push(exercises[i].exercise.formRoute(thoughtId)),
          ),
        ],
      ],
    );
  }
}
