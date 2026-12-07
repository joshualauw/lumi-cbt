import 'package:material_ui/material_ui.dart';

/// Seed for the Material 3 color scheme: a dark matte green (provisional,
/// see ARCHITECTURE.md Open).
const Color lumiSeedColor = Color(0xFF3F6148);

/// Height of the bottom navigation bar (Material 3 default is 80).
const double lumiNavigationBarHeight = 64;

/// The app's light theme. One place to change the look.
ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(seedColor: lumiSeedColor);
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    navigationBarTheme: NavigationBarThemeData(
      height: lumiNavigationBarHeight,
      backgroundColor: colorScheme.surfaceContainer,
    ),
  );
}
