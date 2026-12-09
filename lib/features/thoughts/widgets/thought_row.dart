import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../theme/spacing.dart';
import '../logic/rating_chain.dart';
import '../logic/thought_date.dart';
import '../providers/thought_providers.dart';
import 'priority_flag.dart';

/// What the card menu can do with a thought.
enum ThoughtAction { edit, rescore, delete }

/// Room kept on the right of the text for the menu button (a 48dp target).
const double _menuWidth = 48;

/// Height of the date line (`bodySmall`), kept free at the bottom of the text.
const double _dateLineHeight = 16;

/// One thought in the list. Tapping the card opens its detail; the ellipsis
/// menu has Edit, Rescore and Delete. With [expanded], the rating shows every
/// rating instead of the first and latest.
class ThoughtRow extends StatelessWidget {
  const ThoughtRow({
    super.key,
    required this.thought,
    required this.expanded,
    required this.onToggleRatings,
    required this.onOpen,
    required this.onEdit,
    required this.onRescore,
    required this.onDelete,
  });

  final ThoughtSummary thought;
  final bool expanded;
  final VoidCallback onToggleRatings;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onRescore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date = formatThoughtDate(thought.createdAt);
    final priority = thought.priority;
    final ratingLabel = thought.ratingCount > 1
        ? 'Belief rating went from ${thought.firstRating} to '
              '${thought.currentRating}'
        : 'Belief rating ${thought.currentRating}';

    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        // The text's Semantics below carries the tap for screen readers.
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  Spacing.lg,
                  _menuWidth,
                  Spacing.lg,
                ),
                // The texts are read as one label; the Expand button stays
                // reachable on its own.
                child: Semantics(
                  container: true,
                  button: true,
                  onTap: onOpen,
                  label:
                      '${thought.situation}. ${thought.anxiousThought}. '
                      '$ratingLabel. '
                      '${priority == null ? '' : '${PriorityFlag.spoken(priority)}. '}'
                      '$date.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          thought.situation,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      ExcludeSemantics(
                        child: Text(
                          thought.anxiousThought,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      _RatingLine(
                        thought: thought,
                        expanded: expanded,
                        onToggle: onToggleRatings,
                      ),
                      // Room for the date, which sits on this line at the card's
                      // right edge (below), not inside the text column.
                      const SizedBox(height: Spacing.md + _dateLineHeight),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: Spacing.lg,
                bottom: Spacing.lg,
                child: ExcludeSemantics(
                  child: Text(
                    date,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              if (priority != null)
                // Below the 48dp menu button, centered under its icon.
                Positioned(
                  top: Spacing.xs + _menuWidth,
                  right: 0,
                  width: _menuWidth,
                  child: Center(child: PriorityFlag(priority: priority)),
                ),
              Positioned(
                top: Spacing.xs,
                right: 0,
                child: PopupMenuButton<ThoughtAction>(
                  tooltip: 'Thought actions',
                  icon: const Icon(Icons.more_vert),
                  iconSize: 20,
                  onSelected: (action) => switch (action) {
                    ThoughtAction.edit => onEdit(),
                    ThoughtAction.rescore => onRescore(),
                    ThoughtAction.delete => onDelete(),
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: ThoughtAction.edit,
                      child: _MenuLabel(icon: editIcon, text: 'Edit'),
                    ),
                    PopupMenuItem(
                      value: ThoughtAction.rescore,
                      child: _MenuLabel(
                        icon: Icons.psychology_outlined,
                        text: 'Rescore',
                      ),
                    ),
                    PopupMenuItem(
                      value: ThoughtAction.delete,
                      child: _MenuLabel(icon: deleteIcon, text: 'Delete'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Belief rating: 8 → 4", with Expand or Collapse for three or more ratings.
/// Only an expanded line reads the full history.
class _RatingLine extends ConsumerWidget {
  const _RatingLine({
    required this.thought,
    required this.expanded,
    required this.onToggle,
  });

  final ThoughtSummary thought;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final canExpand = thought.ratingCount >= 3;

    var values = collapsedRatings(
      first: thought.firstRating,
      latest: thought.currentRating,
      count: thought.ratingCount,
    );
    if (canExpand && expanded) {
      final history = ref.watch(ratingHistoryProvider(thought.id)).value;
      // Newest first from the provider; until it loads, stay collapsed.
      if (history != null) {
        values = [for (final r in history.reversed) r.value];
      }
    }

    return Row(
      children: [
        Flexible(
          child: ExcludeSemantics(
            child: Text(
              'Belief rating: ${formatRatingChain(values)}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        if (canExpand) ...[
          const SizedBox(width: Spacing.md),
          // Small pill; the padded tap target keeps the touch area at 48dp.
          FilledButton.tonal(
            onPressed: onToggle,
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 24),
              tapTargetSize: MaterialTapTargetSize.padded,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              textStyle: theme.textTheme.labelSmall,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
              foregroundColor: theme.colorScheme.primary,
              shape: const StadiumBorder(),
            ),
            child: Text(expanded ? 'Collapse' : 'Expand'),
          ),
        ],
      ],
    );
  }
}

class _MenuLabel extends StatelessWidget {
  const _MenuLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: Spacing.md),
        Text(text),
      ],
    );
  }
}
