import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/belief_colors.dart';
import 'package:lumi_cbt/theme/priority_colors.dart';
import 'package:lumi_cbt/theme/summary_colors.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

// AT-013: the fixed colors keep one value in both themes, so each must be
// readable on the surfaces of both.
void main() {
  const fixed = <String, Color>{
    'beliefLow': beliefLowRingColor,
    'beliefMedium': beliefMediumRingColor,
    'beliefHigh': beliefHighRingColor,
    'priorityHigh': priorityHighColor,
    'priorityMedium': priorityMediumColor,
    'priorityLow': priorityLowColor,
    'summaryMood': summaryMoodColor,
    'summarySleep': summarySleepColor,
    'summaryMovement': summaryMovementColor,
    'summaryEating': summaryEatingColor,
    'summaryBeliefLow': summaryBeliefLowColor,
    'summaryBeliefMedium': summaryBeliefMediumColor,
    'summaryBeliefHigh': summaryBeliefHighColor,
    'summaryExposureVeryRough': summaryExposureVeryRoughColor,
    'summaryExposureRough': summaryExposureRoughColor,
    'summaryExposureMixed': summaryExposureMixedColor,
    'summaryExposureGood': summaryExposureGoodColor,
    'summaryExposureGreat': summaryExposureGreatColor,
  };

  for (final brightness in Brightness.values) {
    final scheme = ColorScheme.fromSeed(
      seedColor: lumiSeedColor,
      brightness: brightness,
    );
    final surfaces = {
      'surface': scheme.surface,
      'surfaceContainerLow': scheme.surfaceContainerLow,
    };
    for (final f in fixed.entries) {
      for (final s in surfaces.entries) {
        test('${f.key} on ${s.key} (${brightness.name}) is at least 3:1', () {
          final ratio = _contrast(f.value, s.value);
          // ignore: avoid_print
          print(
            '${f.key} on ${s.key} ${brightness.name}: '
            '${ratio.toStringAsFixed(2)}',
          );
          expect(ratio, greaterThanOrEqualTo(3.0));
        });
      }
    }
  }
}
