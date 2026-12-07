import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';

/// A 0 to 10 slider for how strongly the user believes the thought. The
/// slider alone shows the rating (Material adds a value bubble while dragging).
///
/// With no [value] the slider rests at [unsetPosition] in a muted look and a
/// short hint asks the user to move it; nothing is chosen until they do.
class RatingPicker extends StatelessWidget {
  const RatingPicker({super.key, required this.value, required this.onChanged});

  static const int min = 0;
  static const int max = 10;

  /// Where the slider rests while no rating is chosen. It is a resting place,
  /// not a chosen value.
  static const int unsetPosition = 5;

  /// The chosen rating, or null when none is chosen yet.
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final chosen = value;
    final isSet = chosen != null;

    final slider = Slider(
      value: (chosen ?? unsetPosition).toDouble(),
      min: min.toDouble(),
      max: max.toDouble(),
      divisions: max - min,
      // No label while unset, so no value bubble appears.
      label: isSet ? '$chosen' : null,
      semanticFormatterCallback: (current) =>
          isSet ? '${current.round()}' : 'Not chosen yet',
      onChanged: (next) => onChanged(next.round()),
      // A tap on the resting thumb may not move it; still count it as a choice.
      onChangeEnd: (end) {
        if (!isSet) onChanged(end.round());
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Belief rating',
          child: isSet
              ? slider
              : SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: colors.onSurface.withValues(alpha: 0.24),
                    thumbColor: colors.onSurface.withValues(alpha: 0.38),
                    activeTickMarkColor: Colors.transparent,
                  ),
                  child: slider,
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
        if (!isSet)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.sm),
            child: Text(
              'Move the slider to choose a rating',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
