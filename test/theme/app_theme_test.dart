import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('theme is Material 3 with the seeded light color scheme', () {
    final theme = buildAppTheme();

    expect(theme.useMaterial3, isTrue);
    expect(theme.brightness, Brightness.light);
    expect(theme.colorScheme, ColorScheme.fromSeed(seedColor: lumiSeedColor));
  });

  test('bottom bar is shorter than the default and uses a scheme color', () {
    final theme = buildAppTheme();

    expect(theme.navigationBarTheme.height, lumiNavigationBarHeight);
    expect(lumiNavigationBarHeight, lessThan(80));
    expect(
      theme.navigationBarTheme.backgroundColor,
      theme.colorScheme.surfaceContainer,
    );
  });

  test('spacing scale is ascending', () {
    final sorted = [...Spacing.scale]..sort();

    expect(Spacing.scale, sorted);
    expect(Spacing.scale.toSet().length, Spacing.scale.length);
  });
}
