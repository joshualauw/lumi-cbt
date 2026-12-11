import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/daily_basics.dart';

/// A 1 to 12 hour sleep slider in 0.5-hour steps. Starts muted at
/// [unsetPosition] with "Not set" until the user moves it; once set, a Clear
/// button lets the user unset it again.
class SleepSlider extends StatelessWidget {
  const SleepSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const double unsetPosition = 7.0;

  final double? value;
  final ValueChanged<double?> onChanged;

  double _snap(double raw) => (raw * 2).round() / 2;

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
                'Sleep',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                ),
              ),
            ),
            if (isSet) ...[
              Text(
                formatSleepHours(chosen),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: Spacing.xs),
              TextButton(
                onPressed: () => onChanged(null),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: const Text('Clear'),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
                child: Text(
                  'Not set',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        Semantics(
          label: 'Sleep hours',
          child: SliderTheme(
            data: sliderTheme,
            child: Slider(
              value: chosen ?? unsetPosition,
              min: minSleepHours,
              max: maxSleepHours,
              divisions: sleepSliderDivisions,
              label: isSet ? formatSleepHours(chosen) : null,
              semanticFormatterCallback: (current) =>
                  isSet ? formatSleepHours(_snap(current)) : 'Not set',
              onChanged: (next) => onChanged(_snap(next)),
              onChangeEnd: (end) {
                if (!isSet) onChanged(_snap(end));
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
                '1 h',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                '12 h',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
