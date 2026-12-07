import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../logic/thought_date.dart';

/// What the card menu can do with a thought.
enum ThoughtAction { edit, rescore, delete }

/// Room kept on the right of the text for the menu button (a 48dp target).
const double _menuWidth = 48;

/// One thought in the list. The card is not a button: tapping it gives only
/// the touch ripple. Top to bottom it shows the situation (quieter and
/// smaller) and the anxious thought, both in full, the belief rating as plain
/// text, a small gap, then the capture date and time. A small ellipsis button
/// opens a menu with Edit, Rescore and Delete.
class ThoughtRow extends StatelessWidget {
  const ThoughtRow({
    super.key,
    required this.thought,
    required this.onEdit,
    required this.onRescore,
    required this.onDelete,
  });

  final ThoughtSummary thought;
  final VoidCallback onEdit;
  final VoidCallback onRescore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date = formatThoughtDate(thought.createdAt);

    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // The ripple is all a tap gives. The empty callback only makes the
        // ripple show; it is hidden from assistive tools because there is
        // nothing to activate.
        onTap: () {},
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
                child: Semantics(
                  container: true,
                  excludeSemantics: true,
                  label:
                      '${thought.situation}. ${thought.anxiousThought}. '
                      'Belief rating ${thought.currentRating} out of 10. '
                      '$date.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The situation: context, so it is muted and a size
                      // smaller than the thought.
                      Text(
                        thought.situation,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        thought.anxiousThought,
                        style: theme.textTheme.bodyLarge,
                      ),
                      // The rating stays tight under the thought, at the
                      // same size.
                      const SizedBox(height: Spacing.xs),
                      Text(
                        'Belief rating: ${thought.currentRating}/10',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.primary,
                        ),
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
                      child: _MenuLabel(
                        icon: Icons.edit_outlined,
                        text: 'Edit',
                      ),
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
