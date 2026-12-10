import 'package:material_ui/material_ui.dart';

/// Seed for the Material 3 color scheme: a dark matte green (provisional,
/// see ARCHITECTURE.md Open).
const Color lumiSeedColor = Color(0xFF3F6148);

/// Height of the bottom navigation bar (Material 3 default is 80).
const double lumiNavigationBarHeight = 64;

/// The app's theme, light unless [brightness] says dark. One place to change
/// the look: both themes come from the same seed.
ThemeData buildAppTheme({Brightness brightness = Brightness.light}) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: lumiSeedColor,
    brightness: brightness,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    navigationBarTheme: NavigationBarThemeData(
      height: lumiNavigationBarHeight,
      backgroundColor: colorScheme.surfaceContainer,
    ),
  );
}
