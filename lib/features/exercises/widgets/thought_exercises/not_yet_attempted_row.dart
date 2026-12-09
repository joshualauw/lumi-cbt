import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/spacing.dart';
import '../exercise_catalog.dart';

/// One exercise the thought has no record of: a muted icon and the name,
/// nothing more. Tapping opens the exercise's empty form for the thought.
class NotYetAttemptedRow extends StatelessWidget {
  const NotYetAttemptedRow({
    super.key,
    required this.exercise,
    required this.thoughtId,
  });

  final ExerciseInfo exercise;
  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    void open() => context.push(exercise.formRoute(thoughtId));

    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: '${exercise.name}, not yet attempted',
      onTap: open,
      child: InkWell(
        onTap: open,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: colors.surfaceContainerHigh,
                  foregroundColor: colors.onSurfaceVariant.withValues(
                    alpha: 0.7,
                  ),
                  child: Icon(exercise.icon, size: 20),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Text(exercise.name, style: theme.textTheme.bodyLarge),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
