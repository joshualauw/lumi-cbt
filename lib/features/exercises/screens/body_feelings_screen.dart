import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/body_feelings_answers.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';
import '../widgets/exercise_view_scaffold.dart';
import '../widgets/exercise_view_sections.dart';

/// Read-only sections for Body feelings, shared by the exercise view and
/// exposure comparison screens.
List<Widget> buildBodyFeelingsSections(BodyFeelingsAnswers answers) => [
  _BodyPlacesSection(places: answers.places),
  ExerciseChoiceSection(
    heading: 'How strong is it?',
    value: answers.strength?.label,
  ),
];

/// Read-only view of a saved Body feelings on one thought.
class BodyFeelingsScreen extends StatelessWidget {
  const BodyFeelingsScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseViewScaffold<BodyFeelingsAnswers>(
      thoughtId: thoughtId,
      exercise: bodyFeelingsExercise,
      recordProvider: bodyFeelingsRecordProvider.call,
      deleteTitle: 'Delete this Body feelings?',
      deleteMessage:
          'Your places and what you wrote are deleted. The thought stays. '
          'This cannot be undone.',
      sectionsBuilder: buildBodyFeelingsSections,
    );
  }
}

class _BodyPlacesSection extends StatelessWidget {
  const _BodyPlacesSection({required this.places});

  final List<PlaceText> places;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Where do you feel it?', style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        if (places.isEmpty)
          const ExerciseMutedEmpty('None chosen yet')
        else
          for (var i = 0; i < places.length; i++) ...[
            if (i > 0) const SizedBox(height: Spacing.sm),
            Card.outlined(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(Spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      places[i].place.label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    if (places[i].text.isNotEmpty) ...[
                      const SizedBox(height: Spacing.xs),
                      Text(places[i].text, style: theme.textTheme.bodyLarge),
                    ],
                  ],
                ),
              ),
            ),
          ],
      ],
    );
  }
}
