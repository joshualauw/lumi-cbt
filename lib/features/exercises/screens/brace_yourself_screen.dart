import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/brace_yourself_answers.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';
import '../widgets/exercise_view_scaffold.dart';
import '../widgets/exercise_view_sections.dart';

/// Read-only sections for Brace yourself, shared by the exercise view and
/// exposure comparison screens.
List<Widget> buildBraceYourselfSections(BraceYourselfAnswers answers) => [
  ExerciseTextSection(
    heading:
        'What will you do if you are forced into this situation again?',
    value: answers.action,
  ),
  _SolutionsViewSection(solutions: answers.solutions),
];

/// Read-only view of a saved Brace yourself on one thought.
class BraceYourselfScreen extends StatelessWidget {
  const BraceYourselfScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseViewScaffold<BraceYourselfAnswers>(
      thoughtId: thoughtId,
      exercise: braceYourselfExercise,
      recordProvider: braceYourselfRecordProvider.call,
      deleteTitle: 'Delete this Brace yourself?',
      deleteMessage:
          'Your answers are deleted. The thought stays. This cannot be undone.',
      sectionsBuilder: buildBraceYourselfSections,
    );
  }
}

class _SolutionsViewSection extends StatelessWidget {
  const _SolutionsViewSection({required this.solutions});

  final List<BraceSolution> solutions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Possible solutions', style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        if (solutions.isEmpty)
          const ExerciseMutedEmpty('None written yet')
        else
          for (var i = 0; i < solutions.length; i++) ...[
            if (i > 0) const SizedBox(height: Spacing.sm),
            _SolutionViewCard(number: i + 1, item: solutions[i]),
          ],
      ],
    );
  }
}

class _SolutionViewCard extends StatelessWidget {
  const _SolutionViewCard({required this.number, required this.item});

  final int number;
  final BraceSolution item;

  Widget _part(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Spacing.xs),
        if (value.isEmpty)
          const ExerciseMutedEmpty('Not written yet')
        else
          Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Solution $number', style: theme.textTheme.titleSmall),
            const SizedBox(height: Spacing.md),
            _part(context, 'Solution', item.solution),
            const SizedBox(height: Spacing.md),
            _part(context, 'Pros', item.pros),
            const SizedBox(height: Spacing.md),
            _part(context, 'Cons', item.cons),
          ],
        ),
      ),
    );
  }
}
