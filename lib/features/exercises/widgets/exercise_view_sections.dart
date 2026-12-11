import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';

/// Muted placeholder text for an unanswered section on an exercise view screen.
class ExerciseMutedEmpty extends StatelessWidget {
  const ExerciseMutedEmpty(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Read-only single-choice section: heading above a tonal pill when chosen, or
/// muted "Not chosen yet" when empty.
class ExerciseChoiceSection extends StatelessWidget {
  const ExerciseChoiceSection({
    super.key,
    required this.heading,
    required this.value,
  });

  final String heading;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        if (value == null)
          const ExerciseMutedEmpty('Not chosen yet')
        else
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              value!,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

/// Read-only text answer section: heading above a full-text outlined card, or
/// muted "Not written yet" when empty.
class ExerciseTextSection extends StatelessWidget {
  const ExerciseTextSection({
    super.key,
    required this.heading,
    required this.value,
  });

  final String heading;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(heading, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        if (value.isEmpty)
          const ExerciseMutedEmpty('Not written yet')
        else
          Card.outlined(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Text(value, style: theme.textTheme.bodyLarge),
            ),
          ),
      ],
    );
  }
}

/// Read-only list section: heading above stacked outlined cards in saved order,
/// or muted "None written yet" when empty.
class ExerciseListSection extends StatelessWidget {
  const ExerciseListSection({
    super.key,
    required this.heading,
    required this.items,
  });

  final String heading;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(heading, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        if (items.isEmpty)
          const ExerciseMutedEmpty('None written yet')
        else
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: Spacing.sm),
            Card.outlined(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(Spacing.lg),
                child: Text(items[i], style: theme.textTheme.bodyLarge),
              ),
            ),
          ],
      ],
    );
  }
}
