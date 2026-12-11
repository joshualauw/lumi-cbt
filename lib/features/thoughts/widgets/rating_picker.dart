import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/belief_band.dart';
import 'belief_band_colors.dart';

/// A whole-number rating slider (`[minValue]` to `10`). With no [value] it
/// rests muted at [unsetPosition] until the user moves it. When
/// [showBeliefBand] is true, the chosen score and its band name are shown in
/// the band's color above any [previousValue] line.
class RatingPicker extends StatelessWidget {
  const RatingPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.previousValue,
    this.minValue = min,
    this.showBeliefBand = false,
    this.lowLabel = '0 = not at all',
    this.highLabel = '10 = completely',
    this.semanticLabel = 'Belief rating',
    this.unsetHint = 'Move the slider to choose a rating',
  });

  static const int min = 0;
  static const int max = 10;

  /// Where the slider rests while no rating is chosen. It is a resting place,
  /// not a chosen value.
  static const int unsetPosition = 5;

  final int? value;
  final ValueChanged<int> onChanged;
  final int? previousValue;
  final int minValue;
  final bool showBeliefBand;

  /// The wording under the ends of the slider, its spoken name and the hint
  /// shown while nothing is chosen.
  final String lowLabel;
  final String highLabel;
  final String semanticLabel;
  final String unsetHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final chosen = value;
    final isSet = chosen != null;
    final clampedValue = (chosen ?? unsetPosition).clamp(minValue, max);
    final band = isSet && showBeliefBand ? beliefBandOf(chosen) : null;
    final bandColor = isSet && showBeliefBand
        ? beliefRingColorFor(chosen)
        : null;

    final slider = Slider(
      value: clampedValue.toDouble(),
      min: minValue.toDouble(),
      max: max.toDouble(),
      divisions: max - minValue,
      label: isSet ? '$chosen' : null,
      semanticFormatterCallback: (current) =>
          isSet ? '${current.round()}' : 'Not chosen yet',
      onChanged: (next) => onChanged(next.round()),
      onChangeEnd: (end) {
        if (!isSet) onChanged(end.round());
      },
    );

    var sliderTheme = SliderTheme.of(context);
    if (!isSet) {
      sliderTheme = sliderTheme.copyWith(
        activeTrackColor: colors.onSurface.withValues(alpha: 0.24),
        thumbColor: colors.onSurface.withValues(alpha: 0.38),
        activeTickMarkColor: Colors.transparent,
      );
    } else if (bandColor != null) {
      sliderTheme = sliderTheme.copyWith(
        activeTrackColor: bandColor,
        thumbColor: bandColor,
      );
    }
    final previous = previousValue;
    if (previous != null) {
      sliderTheme = sliderTheme.copyWith(
        trackShape: PreviousValueTrackShape(
          value: previous.clamp(minValue, max),
          min: minValue,
          color: colors.tertiary,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: semanticLabel,
          child: SliderTheme(data: sliderTheme, child: slider),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(lowLabel, style: theme.textTheme.bodySmall)),
              const SizedBox(width: Spacing.sm),
              Flexible(
                child: Text(
                  highLabel,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        if (!isSet)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.sm),
            child: Text(
              unsetHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        if (band != null && bandColor != null)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.sm),
            child: Text(
              '$chosen · ${band.label}',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: bandColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (previous != null)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.xs),
            child: Text(
              'Last rating: $previous',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.tertiary,
              ),
            ),
          ),
      ],
    );
  }
}

/// The default rounded track with a dot at [value], so the old rating stays
/// visible while the thumb moves.
class PreviousValueTrackShape extends RoundedRectSliderTrackShape {
  const PreviousValueTrackShape({
    required this.value,
    required this.color,
    this.min = RatingPicker.min,
  });

  final int value;
  final int min;
  final Color color;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    super.paint(
      context,
      offset,
      parentBox: parentBox,
      sliderTheme: sliderTheme,
      enableAnimation: enableAnimation,
      textDirection: textDirection,
      thumbCenter: thumbCenter,
      secondaryOffset: secondaryOffset,
      isDiscrete: isDiscrete,
      isEnabled: isEnabled,
      additionalActiveTrackHeight: additionalActiveTrackHeight,
    );
    final track = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final fraction = (value - min) / (RatingPicker.max - min);
    final dx = textDirection == TextDirection.rtl
        ? track.right - track.width * fraction
        : track.left + track.width * fraction;
    context.canvas.drawCircle(
      Offset(dx, track.center.dy),
      track.height + 2,
      Paint()..color = color,
    );
  }
}
