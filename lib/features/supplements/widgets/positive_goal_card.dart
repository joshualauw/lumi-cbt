import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../shared/menu_label.dart';
import '../../../theme/spacing.dart';
import '../logic/positive_goals.dart';

/// Actions available from a positive goal card's ellipsis menu.
enum PositiveGoalAction { edit, delete }

/// One positive goal row: a 48x48 checkbox that toggles completion in place,
/// the full goal title (never truncated), and a 48x48 Edit/Delete menu.
class PositiveGoalCard extends StatelessWidget {
  const PositiveGoalCard({
    super.key,
    required this.entry,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final PositiveGoalEntry entry;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final done = entry.done;

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.xs,
          vertical: Spacing.xs,
        ),
        child: Row(
          children: [
            Semantics(
              label: entry.title,
              checked: done,
              child: Checkbox(
                value: done,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onChanged: (value) => onToggle(value ?? !done),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
                child: Text(
                  entry.title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: done ? colors.onSurfaceVariant : colors.onSurface,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 48,
              height: 48,
              child: PopupMenuButton<PositiveGoalAction>(
                tooltip: 'Goal actions',
                icon: const Icon(Icons.more_vert),
                iconSize: 20,
                onSelected: (action) => switch (action) {
                  PositiveGoalAction.edit => onEdit(),
                  PositiveGoalAction.delete => onDelete(),
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: PositiveGoalAction.edit,
                    child: MenuLabel(icon: editIcon, text: 'Edit'),
                  ),
                  PopupMenuItem(
                    value: PositiveGoalAction.delete,
                    child: MenuLabel(icon: deleteIcon, text: 'Delete'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
