import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/spacing.dart';
import '../../providers/exercise_providers.dart';
import 'not_yet_attempted_section.dart';
import 'thought_exercise_card.dart';

/// The exercises a thought has a record of, as cards under an Exercises
/// title, then the rest in a collapsed Not yet attempted section. Each part
/// is left out when it would be empty, and nothing is shown while loading or
/// on an error.
class ThoughtExercisesSection extends ConsumerWidget {
  const ThoughtExercisesSection({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all =
        ref.watch(thoughtExercisesProvider(thoughtId)).value ??
        const <ThoughtExercise>[];
    final attempted = [
      for (final e in all)
        if (e.doneness != null) e,
    ];
    final notYet = [
      for (final e in all)
        if (e.doneness == null) e.exercise,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (attempted.isNotEmpty) ...[
          const SizedBox(height: Spacing.xl),
          Text('Exercises', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Spacing.sm),
          for (var i = 0; i < attempted.length; i++) ...[
            if (i > 0) const SizedBox(height: Spacing.lg),
            ThoughtExerciseCard(
              exercise: attempted[i].exercise,
              doneness: attempted[i].doneness!,
              onTap: () =>
                  context.push(attempted[i].exercise.formRoute(thoughtId)),
            ),
          ],
        ],
        if (notYet.isNotEmpty)
          NotYetAttemptedSection(exercises: notYet, thoughtId: thoughtId),
      ],
    );
  }
}
