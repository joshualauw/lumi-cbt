import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../logic/thought_date.dart';

/// The thought shown read-only in a grey card: situation, anxious thought and
/// when it happened.
class ThoughtQuoteCard extends StatelessWidget {
  const ThoughtQuoteCard({super.key, required this.thought});

  final ThoughtSummary thought;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            thought.situation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(thought.anxiousThought, style: theme.textTheme.bodyLarge),
          const SizedBox(height: Spacing.md),
          Text(
            formatThoughtDate(thought.happenedAt),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
