import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/belief_colors.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final lighter = a.computeLuminance() > b.computeLuminance() ? a : b;
  final darker = identical(lighter, a) ? b : a;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

const _all = [beliefLowRingColor, beliefMediumRingColor, beliefHighRingColor];

void main() {
  // TD-020, TD-021, TD-022
  test('the three ring colors are distinct', () {
    expect(_all.toSet(), hasLength(3));
  });

  test('the hues read as dusty blue-teal, sage green and dusty rose', () {
    final low = HSLColor.fromColor(beliefLowRingColor);
    final medium = HSLColor.fromColor(beliefMediumRingColor);
    final high = HSLColor.fromColor(beliefHighRingColor);

    expect(low.hue, inInclusiveRange(185, 215));
    expect(medium.hue, inInclusiveRange(90, 130));
    expect(high.hue, anyOf(lessThan(15), greaterThan(345)));
  });

  test('the colors are muted: nothing is saturated', () {
    for (final color in _all) {
      expect(HSLColor.fromColor(color).saturation, lessThan(0.5));
    }
  });

  // TD-023
  test('each ring color has at least 3:1 contrast against the surface', () {
    final surface = buildAppTheme().colorScheme.surface;

    for (final color in _all) {
      expect(_contrast(color, surface), greaterThanOrEqualTo(3));
    }
  });
}
