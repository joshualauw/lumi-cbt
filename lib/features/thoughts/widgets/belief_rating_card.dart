import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../logic/belief_band.dart';
import 'belief_band_colors.dart';
import 'belief_gauge.dart';

/// How strongly the user believes a thought right now. A plain card with a
/// gauge ring showing the latest belief rating, and View history and Rescore
/// below it.
class BeliefRatingCard extends StatelessWidget {
  const BeliefRatingCard({
    super.key,
    required this.thought,
    required this.onViewHistory,
    required this.onRescore,
  });

  final ThoughtSummary thought;
  final VoidCallback onViewHistory;
  final VoidCallback onRescore;

  /// View history and Rescore of equal width, or one above the other when
  /// the text is large.
  Widget _buttons(BuildContext context) {
    final viewHistory = FilledButton.tonalIcon(
      onPressed: onViewHistory,
      icon: const Icon(Icons.history),
      label: const Text('View history'),
      style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
    );
    final rescore = FilledButton(
      onPressed: onRescore,
      style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
      child: const Text('Rescore'),
    );

    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          viewHistory,
          const SizedBox(height: Spacing.sm),
          rescore,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: viewHistory),
        const SizedBox(width: Spacing.sm),
        Expanded(child: rescore),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rating = thought.currentRating;
    final band = beliefBandOf(rating);
    final bandColor = beliefRingColorFor(rating);

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The header reads as one label; the buttons stay reachable.
            Semantics(
              container: true,
              excludeSemantics: true,
              label: 'Belief rating $rating out of 10, ${band.label}',
              child: Row(
                children: [
                  BeliefGauge(rating: rating),
                  const SizedBox(width: Spacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: Spacing.sm,
                          runSpacing: Spacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Belief rating',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              band.label,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: bandColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Spacing.xs),
                        Text(
                          'How strongly you believe it now',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Spacing.lg),
            _buttons(context),
          ],
        ),
      ),
    );
  }
}
