import 'package:material_ui/material_ui.dart';

import '../../../../theme/spacing.dart';
import '../../logic/doneness/doneness.dart';
import '../exercise_catalog.dart';

/// One exercise on a thought. With a record: its icon, name and `m/n done`,
/// and a line for every part that applies. A filled part has a filled check
/// in the primary green; a missing one an outlined check in a soft green, so
/// the two never differ by colour alone. Without a record ([doneness] null):
/// a muted icon, the name and "Not yet attempted" on a line below it.
/// Tapping the card calls [onTap].
class ThoughtExerciseCard extends StatelessWidget {
  const ThoughtExerciseCard({
    super.key,
    required this.exercise,
    required this.doneness,
    required this.onTap,
  });

  final ExerciseInfo exercise;
  final Doneness? doneness;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final doneness = this.doneness;
    final softGreen = Color.alphaBlend(
      colors.primary.withValues(alpha: 0.7),
      colors.surface,
    );

    return Semantics(
      container: true,
      button: true,
      label: doneness == null
          ? '${exercise.name}, not yet attempted'
          : '${exercise.name}, ${doneness.done} of ${doneness.total} done',
      onTap: onTap,
      child: Card.outlined(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: doneness == null
                              ? colors.surfaceContainerHigh
                              : colors.primaryContainer,
                          foregroundColor: doneness == null
                              ? colors.onSurfaceVariant.withValues(alpha: 0.7)
                              : colors.onPrimaryContainer,
                          child: Icon(exercise.icon),
                        ),
                        const SizedBox(width: Spacing.md),
                        Expanded(
                          child: Text(
                            exercise.name,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (doneness != null)
                          Text(
                            '${doneness.done}/${doneness.total} done',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  if (doneness == null)
                    Padding(
                      // Aligned under the name, like the part lines.
                      padding: const EdgeInsets.only(
                        left: 52,
                        top: Spacing.xs,
                        bottom: Spacing.xs,
                      ),
                      child: Text(
                        'Not yet attempted',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    for (final part in doneness.parts)
                      if (part.state != PartState.notApplicable)
                        _PartLine(
                          part: part,
                          filledColor: colors.primary,
                          missingColor: softGreen,
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PartLine extends StatelessWidget {
  const _PartLine({
    required this.part,
    required this.filledColor,
    required this.missingColor,
  });

  final PartStatus part;
  final Color filledColor;
  final Color missingColor;

  @override
  Widget build(BuildContext context) {
    final filled = part.state == PartState.filled;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '${part.label}, ${filled ? 'filled' : 'missing'}',
      child: Padding(
        // Lines align under the exercise name, after the icon circle.
        padding: const EdgeInsets.only(
          left: 52,
          top: Spacing.xs,
          bottom: Spacing.xs,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              filled ? Icons.check_circle : Icons.check_circle_outline,
              size: 20,
              color: filled ? filledColor : missingColor,
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: Text(
                part.label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
