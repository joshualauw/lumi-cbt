import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/belief_colors.dart';
import 'package:lumi_cbt/theme/priority_colors.dart';
import 'package:material_ui/material_ui.dart';

const _templatePath = 'openspec/schemas/lumi/templates/mockup.html';

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

Map<String, ({String light, String dark})> _templateTokens() {
  final file = File(_templatePath);
  if (!file.existsSync()) fail('Missing $_templatePath');
  final pair = RegExp(
    r'--m-([a-z0-9-]+):\s*light-dark\(\s*(#[0-9a-fA-F]{6})\s*,\s*(#[0-9a-fA-F]{6})\s*\)',
  );
  return {
    for (final m in pair.allMatches(file.readAsStringSync()))
      m.group(1)!: (
        light: m.group(2)!.toLowerCase(),
        dark: m.group(3)!.toLowerCase(),
      ),
  };
}

Map<String, Color> _roles(ColorScheme s) => {
  'primary': s.primary,
  'on-primary': s.onPrimary,
  'primary-container': s.primaryContainer,
  'on-primary-container': s.onPrimaryContainer,
  'secondary': s.secondary,
  'on-secondary': s.onSecondary,
  'secondary-container': s.secondaryContainer,
  'on-secondary-container': s.onSecondaryContainer,
  'tertiary': s.tertiary,
  'on-tertiary': s.onTertiary,
  'tertiary-container': s.tertiaryContainer,
  'on-tertiary-container': s.onTertiaryContainer,
  'error': s.error,
  'on-error': s.onError,
  'error-container': s.errorContainer,
  'on-error-container': s.onErrorContainer,
  'surface': s.surface,
  'on-surface': s.onSurface,
  'on-surface-variant': s.onSurfaceVariant,
  'surface-container-lowest': s.surfaceContainerLowest,
  'surface-container-low': s.surfaceContainerLow,
  'surface-container': s.surfaceContainer,
  'surface-container-high': s.surfaceContainerHigh,
  'surface-container-highest': s.surfaceContainerHighest,
  'outline': s.outline,
  'outline-variant': s.outlineVariant,
  'inverse-surface': s.inverseSurface,
  'on-inverse-surface': s.onInverseSurface,
  'inverse-primary': s.inversePrimary,
};

const _fixed = <String, Color>{
  'belief-low': beliefLowRingColor,
  'belief-medium': beliefMediumRingColor,
  'belief-high': beliefHighRingColor,
  'priority-high': priorityHighColor,
  'priority-medium': priorityMediumColor,
  'priority-low': priorityLowColor,
};

// Tokens that are mockup-only helpers, not app colors.
const _mockupOnly = {'ph-bg', 'ph-border', 'ph-fg'};

void main() {
  const fix =
      'Update the token skeleton in $_templatePath (and the lumi '
      'schema notes) to match the app theme.';
  final tokens = _templateTokens();
  final light = _roles(ColorScheme.fromSeed(seedColor: lumiSeedColor));
  final dark = _roles(
    ColorScheme.fromSeed(seedColor: lumiSeedColor, brightness: Brightness.dark),
  );

  test('every scheme role has a matching template token', () {
    final wrong = <String>[];
    for (final role in light.keys) {
      final t = tokens[role];
      if (t == null) {
        wrong.add('--m-$role missing');
        continue;
      }
      if (t.light != _hex(light[role]!)) {
        wrong.add('--m-$role light ${t.light} != ${_hex(light[role]!)}');
      }
      if (t.dark != _hex(dark[role]!)) {
        wrong.add('--m-$role dark ${t.dark} != ${_hex(dark[role]!)}');
      }
    }
    expect(wrong, isEmpty, reason: '$fix\n${wrong.join('\n')}');
  });

  test('fixed colors match in both modes', () {
    final wrong = <String>[];
    _fixed.forEach((name, color) {
      final t = tokens[name];
      if (t == null) {
        wrong.add('--m-$name missing');
      } else if (t.light != _hex(color) || t.dark != _hex(color)) {
        wrong.add('--m-$name ${t.light}/${t.dark} != ${_hex(color)}');
      }
    });
    expect(wrong, isEmpty, reason: '$fix\n${wrong.join('\n')}');
  });

  test('the template has no unknown color token', () {
    final known = {...light.keys, ..._fixed.keys, ..._mockupOnly};
    final unknown = tokens.keys.where((k) => !known.contains(k)).toList();
    expect(unknown, isEmpty, reason: '$fix\nUnknown: ${unknown.join(', ')}');
  });
}
