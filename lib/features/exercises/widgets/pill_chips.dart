import 'package:material_ui/material_ui.dart';

import '../../../shared/choice_boxes.dart' show ChoiceOption;
import '../../../theme/spacing.dart';

/// A wrapped group of compact pills where several can be chosen. The widget
/// keeps no selection of its own: [selected] says which are chosen and
/// [onToggle] reports a tap. A chosen pill gets a primary-color border and
/// bold text, like the other pickers.
class PillChips<T> extends StatelessWidget {
  const PillChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final List<ChoiceOption<T>> options;
  final List<T> selected;
  final ValueChanged<T> onToggle;

  Widget _pill(BuildContext context, ChoiceOption<T> option) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSelected = selected.contains(option.value);

    return FilterChip(
      label: Text(option.label),
      selected: isSelected,
      showCheckmark: false,
      onSelected: (_) => onToggle(option.value),
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? colors.primary : colors.outline,
          width: isSelected ? 2 : 1,
        ),
      ),
      // The pill looks small; its tap area stays 48dp tall.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
      labelPadding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
      backgroundColor: Colors.transparent,
      selectedColor: Colors.transparent,
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: isSelected ? colors.primary : colors.onSurface,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Spacing.sm,
      children: [for (final option in options) _pill(context, option)],
    );
  }
}
