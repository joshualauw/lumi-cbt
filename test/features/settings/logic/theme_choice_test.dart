import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/settings/logic/theme_choice.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // AT-009
  test('a missing, unknown or empty stored value is System default', () {
    for (final stored in [null, '', 'system', 'purple', 'DARK', ' dark']) {
      expect(themeModeFromStored(stored), ThemeMode.system, reason: '$stored');
    }
  });

  test('light and dark read as themselves', () {
    expect(themeModeFromStored('light'), ThemeMode.light);
    expect(themeModeFromStored('dark'), ThemeMode.dark);
  });

  test('what is stored reads back as the same choice', () {
    for (final mode in ThemeMode.values) {
      expect(themeModeFromStored(storedThemeMode(mode)), mode);
    }
  });

  test('the labels are System default, Light and Dark', () {
    expect(themeChoiceLabel(ThemeMode.system), 'System default');
    expect(themeChoiceLabel(ThemeMode.light), 'Light');
    expect(themeChoiceLabel(ThemeMode.dark), 'Dark');
  });
}
