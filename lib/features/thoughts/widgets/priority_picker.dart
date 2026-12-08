import 'package:material_ui/material_ui.dart';

import '../../../db/tables/thoughts.dart' show ThoughtPriority;
import '../../../theme/spacing.dart';

/// Three equal boxes, Low, Medium and High, side by side. With no [value]
/// none is chosen. The chosen box gets a primary-color border and text.
class PriorityPicker extends StatelessWidget {
  const PriorityPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ThoughtPriority? value;
  final ValueChanged<ThoughtPriority> onChanged;

  static String label(ThoughtPriority priority) => switch (priority) {
    ThoughtPriority.low => 'Low',
    ThoughtPriority.medium => 'Medium',
    ThoughtPriority.high => 'High',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final priority in ThoughtPriority.values) ...[
          if (priority != ThoughtPriority.values.first)
            const SizedBox(width: Spacing.sm),
          Expanded(
            child: _PriorityBox(
              priority: priority,
              selected: priority == value,
              onTap: () => onChanged(priority),
            ),
          ),
        ],
      ],
    );
  }
}

class _PriorityBox extends StatelessWidget {
  const _PriorityBox({
    required this.priority,
    required this.selected,
    required this.onTap,
  });

  final ThoughtPriority priority;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(12);

    return Semantics(
      button: true,
      selected: selected,
      label: PriorityPicker.label(priority),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? colors.primary : colors.outline,
                width: selected ? 2 : 1,
              ),
            ),
            child: Text(
              PriorityPicker.label(priority),
              style: theme.textTheme.titleSmall?.copyWith(
                color: selected ? colors.primary : colors.onSurface,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
