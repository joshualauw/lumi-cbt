import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../logic/thought_date.dart';

/// Icon in front of the belief rating line.
const IconData thoughtRatingIcon = Icons.psychology_outlined;

/// One thought in the list, top to bottom: the anxious thought, its belief
/// rating right under it, a small gap, then the capture date and time.
class ThoughtRow extends StatelessWidget {
  const ThoughtRow({super.key, required this.thought, required this.onTap});

  final ThoughtSummary thought;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date = formatThoughtDate(thought.createdAt);

    return Semantics(
      button: true,
      excludeSemantics: true,
      label:
          '${thought.situation}. ${thought.anxiousThought}. '
          'Belief rating ${thought.currentRating} out of 10. $date.',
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The situation: context, so it is muted, one line, and a
                  // size smaller than the thought.
                  Text(
                    thought.situation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    thought.anxiousThought,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge,
                  ),
                  // The rating stays tight under the thought.
                  const SizedBox(height: Spacing.xs),
                  Row(
                    children: [
                      Icon(thoughtRatingIcon, size: 18, color: colors.primary),
                      const SizedBox(width: Spacing.sm),
                      Flexible(
                        child: Text(
                          'Belief rating: ${thought.currentRating}/10',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // The small gap sits between the rating and the date.
                  const SizedBox(height: Spacing.md),
                  Text(
                    date,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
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
