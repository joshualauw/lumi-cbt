import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/thought_date.dart';

/// One belief rating in a thought's history: the value and when it was given.
class RatingHistoryCard extends StatelessWidget {
  const RatingHistoryCard({
    super.key,
    required this.value,
    required this.givenAt,
  });

  final int value;
  final int givenAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = formatThoughtDate(givenAt);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Belief rating $value, $date',
      child: Card.outlined(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.md,
          ),
          child: Row(
            children: [
              Text('$value', style: theme.textTheme.titleLarge),
              const Spacer(),
              Text(
                date,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
