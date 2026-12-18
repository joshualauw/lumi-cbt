import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';

/// Material dropdown for picking which thought the Thoughts summary shows,
/// matching the app's thought picker pattern.
class ThoughtChooser extends StatelessWidget {
  const ThoughtChooser({
    super.key,
    required this.selected,
    required this.thoughts,
    required this.onSelected,
  });

  final ThoughtSummary selected;
  final List<ThoughtSummary> thoughts;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final validSelection = thoughts.any((t) => t.id == selected.id)
        ? selected.id
        : thoughts.first.id;

    return DropdownButtonFormField<int>(
      key: const ValueKey('summary-thought-dropdown'),
      initialValue: validSelection,
      isExpanded: true,
      itemHeight: null,
      decoration: const InputDecoration(
        labelText: 'Thought',
        border: OutlineInputBorder(),
      ),
      selectedItemBuilder: (context) => [
        for (final t in thoughts)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              t.anxiousThought,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      items: [
        for (final t in thoughts)
          DropdownMenuItem<int>(
            value: t.id,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.situation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.anxiousThought,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
      onChanged: (id) {
        if (id != null) onSelected(id);
      },
    );
  }
}
