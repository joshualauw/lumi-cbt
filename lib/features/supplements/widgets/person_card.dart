import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../shared/menu_label.dart';
import '../../../theme/spacing.dart';
import '../logic/people_around_me.dart';

enum _PersonAction { edit, delete }

/// Room kept on the right for the 48dp menu button, matching CopingMethodCard.
const double _menuWidth = 48;

/// One person in People around me: name, comfort score badge (`n/5`), optional
/// notes in full, and an ellipsis menu with Edit and Delete floated in a Stack
/// so the 48dp menu button never adds vertical space between the name and notes.
class PersonCard extends StatelessWidget {
  const PersonCard({
    super.key,
    required this.person,
    required this.onEdit,
    required this.onDelete,
  });

  final PersonEntry person;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasNotes = person.notes.isNotEmpty;
    final scoreText = '${person.comfort}/$maxComfortLevel';
    final isLow = person.comfort <= 2;

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.lg,
              Spacing.lg,
              _menuWidth,
              Spacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        container: true,
                        excludeSemantics: true,
                        label: hasNotes
                            ? '${person.name}, comfort ${person.comfort} of '
                                  '$maxComfortLevel. ${person.notes}'
                            : '${person.name}, comfort ${person.comfort} of '
                                  '$maxComfortLevel',
                        child: Text(
                          person.name,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
                    const SizedBox(width: Spacing.sm),
                    ExcludeSemantics(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.md,
                          vertical: Spacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: isLow
                              ? colors.errorContainer
                              : colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          scoreText,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: isLow
                                ? colors.onErrorContainer
                                : colors.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasNotes) ...[
                  const SizedBox(height: Spacing.sm),
                  ExcludeSemantics(
                    child: Text(
                      person.notes,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            top: Spacing.xs,
            right: 0,
            child: PopupMenuButton<_PersonAction>(
              tooltip: 'Person actions',
              icon: const Icon(Icons.more_vert),
              iconSize: 20,
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
              onSelected: (action) => switch (action) {
                _PersonAction.edit => onEdit(),
                _PersonAction.delete => onDelete(),
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _PersonAction.edit,
                  child: MenuLabel(icon: editIcon, text: 'Edit'),
                ),
                PopupMenuItem(
                  value: _PersonAction.delete,
                  child: MenuLabel(icon: deleteIcon, text: 'Delete'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
