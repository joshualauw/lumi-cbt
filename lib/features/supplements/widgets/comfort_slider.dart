import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/people_around_me.dart';

/// A 1 to 5 comfort level slider (higher = higher comfort) with Low and High
/// end labels and no word labels for individual scores. Starts muted at 3
/// until the user moves it.
class ComfortSlider extends StatelessWidget {
  const ComfortSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.error,
  });

  final int? value;
  final ValueChanged<int> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final chosen = value;
    final isSet = chosen != null;

    var sliderTheme = SliderTheme.of(context);
    if (!isSet) {
      sliderTheme = sliderTheme.copyWith(
        activeTrackColor: colors.onSurface.withValues(alpha: 0.24),
        thumbColor: colors.onSurface.withValues(alpha: 0.38),
        activeTickMarkColor: Colors.transparent,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Comfort level',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                ),
              ),
            ),
            Text(
              isSet ? '$chosen/$maxComfortLevel' : 'Not set',
              style: isSet
                  ? theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    )
                  : theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
            ),
          ],
        ),
        Semantics(
          label: 'Comfort level',
          child: SliderTheme(
            data: sliderTheme,
            child: Slider(
              value: (chosen ?? defaultComfortLevel).toDouble(),
              min: minComfortLevel.toDouble(),
              max: maxComfortLevel.toDouble(),
              divisions: maxComfortLevel - minComfortLevel,
              label: isSet ? '$chosen' : null,
              semanticFormatterCallback: (current) =>
                  isSet ? '${current.round()} of $maxComfortLevel' : 'Not set',
              onChanged: (next) => onChanged(next.round()),
              onChangeEnd: (end) {
                if (!isSet) onChanged(end.round());
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Low',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                'High',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: Spacing.xs),
          Text(
            error!,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
          ),
        ],
      ],
    );
  }
}
