import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';

/// A 0 to 10 slider for how strongly the user believes the thought. The
/// slider alone shows the rating (Material adds a value bubble while dragging).
class RatingPicker extends StatelessWidget {
  const RatingPicker({super.key, required this.value, required this.onChanged});

  static const int min = 0;
  static const int max = 10;

  /// Where the slider starts, so a rating is always set.
  static const int initial = 5;

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Belief rating',
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            label: '$value',
            onChanged: (next) => onChanged(next.round()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0 = not at all', style: theme.textTheme.bodySmall),
              Text('10 = completely', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
