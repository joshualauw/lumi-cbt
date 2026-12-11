import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../shared/menu_label.dart';
import '../../../theme/spacing.dart';
import '../logic/belief_band.dart';
import '../logic/thought_date.dart';
import 'belief_gauge.dart';
import 'priority_flag.dart';

/// What the card menu can do with a thought.
enum ThoughtAction { edit, rescore, delete }

/// Room kept on the right of the text for the menu button (a 48dp target).
const double _menuWidth = 48;

/// One thought in the list: belief gauge on the left, then situation, anxious
/// thought and saved date. Tapping the card opens its detail; the ellipsis
/// menu has Edit, Rescore and Delete.
class ThoughtRow extends StatelessWidget {
  const ThoughtRow({
    super.key,
    required this.thought,
    required this.onOpen,
    required this.onEdit,
    required this.onRescore,
    required this.onDelete,
  });

  final ThoughtSummary thought;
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
    final rating = thought.currentRating;
    final band = beliefBandOf(rating);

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
                // The gauge and texts are read as one label.
                child: Semantics(
                  container: true,
                  button: true,
                  onTap: onOpen,
                  label:
                      'Belief rating $rating out of 10, ${band.label}. '
                      '${thought.situation}. ${thought.anxiousThought}. '
                      '${priority == null ? '' : '${PriorityFlag.spoken(priority)}. '}'
                      '$date.',
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ExcludeSemantics(child: BeliefGauge(rating: rating)),
                      const SizedBox(width: Spacing.lg),
                      Expanded(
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
                            const SizedBox(height: Spacing.md),
                            ExcludeSemantics(
                              child: Text(
                                date,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                      child: MenuLabel(icon: editIcon, text: 'Edit'),
                    ),
                    PopupMenuItem(
                      value: ThoughtAction.rescore,
                      child: MenuLabel(
                        icon: Icons.psychology_outlined,
                        text: 'Rescore',
                      ),
                    ),
                    PopupMenuItem(
                      value: ThoughtAction.delete,
                      child: MenuLabel(icon: deleteIcon, text: 'Delete'),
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
