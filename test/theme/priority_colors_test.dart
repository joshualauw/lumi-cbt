import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/priority_colors.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final lighter = a.computeLuminance() > b.computeLuminance() ? a : b;
  final darker = identical(lighter, a) ? b : a;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

void main() {
  test('each flag color is visible on the card surface (3:1)', () {
    final surface = buildAppTheme().colorScheme.surface;

    for (final color in [
      priorityHighColor,
      priorityMediumColor,
      priorityLowColor,
    ]) {
      expect(_contrast(color, surface), greaterThanOrEqualTo(3));
    }
  });

  test('the three flag colors are red, yellow and blue, and muted', () {
    final high = HSLColor.fromColor(priorityHighColor);
    final medium = HSLColor.fromColor(priorityMediumColor);
    final low = HSLColor.fromColor(priorityLowColor);

    expect(high.hue, anyOf(lessThan(20), greaterThan(340)));
    expect(medium.hue, inInclusiveRange(35, 65));
    expect(low.hue, inInclusiveRange(200, 240));
    for (final c in [high, medium, low]) {
      expect(c.saturation, lessThan(0.6));
    }
  });
}
