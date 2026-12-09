import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../shared/menu_label.dart';
import '../../../theme/spacing.dart';

/// What the card menu can do with a coping method.
enum CopingMethodAction { edit, delete }

/// Room kept on the right of the text for the menu button (a 48dp target).
const double _menuWidth = 48;

/// One coping method: its name and, when there are any, its details. Nothing
/// is cut off, so a long name or long details run over as many lines as they
/// need. The ellipsis menu has Edit and Delete.
class CopingMethodCard extends StatelessWidget {
  const CopingMethodCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final SupplementItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasDetails = item.details.isNotEmpty;

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Stack(
        children: [
          // The menu button stays out of the card's spoken text.
          Semantics(
            container: true,
            label: hasDetails ? '${item.title}. ${item.details}' : item.title,
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.lg,
                Spacing.lg,
                _menuWidth,
                Spacing.lg,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: theme.textTheme.titleMedium),
                    if (hasDetails) ...[
                      const SizedBox(height: Spacing.xs),
                      Text(
                        item.details,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: Spacing.xs,
            right: 0,
            child: PopupMenuButton<CopingMethodAction>(
              tooltip: 'Coping method actions',
              icon: const Icon(Icons.more_vert),
              iconSize: 20,
              onSelected: (action) => switch (action) {
                CopingMethodAction.edit => onEdit(),
                CopingMethodAction.delete => onDelete(),
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: CopingMethodAction.edit,
                  child: MenuLabel(icon: editIcon, text: 'Edit'),
                ),
                PopupMenuItem(
                  value: CopingMethodAction.delete,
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
