import 'package:material_ui/material_ui.dart';

/// The key under which the theme choice is stored in the app settings.
const String themeModeKey = 'theme_mode';

/// The choice a stored text stands for. Anything missing or unknown is System
/// default, so a bad value can never leave the app without a theme.
ThemeMode themeModeFromStored(String? stored) => switch (stored) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

/// The text stored for a choice, the inverse of [themeModeFromStored].
String storedThemeMode(ThemeMode mode) => switch (mode) {
  ThemeMode.light => 'light',
  ThemeMode.dark => 'dark',
  ThemeMode.system => 'system',
};

/// What the user reads for a choice.
String themeChoiceLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.system => 'System default',
  ThemeMode.light => 'Light',
  ThemeMode.dark => 'Dark',
};
