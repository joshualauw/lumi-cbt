import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/providers/theme_providers.dart';
import '../theme/app_theme.dart';

/// The app's `MaterialApp`: the light and dark themes and the saved choice
/// between them. Production and the tests build the app through this, so they
/// share one theme wiring. Until the saved choice is known the phone's own
/// theme is used.
class LumiMaterialApp extends ConsumerWidget {
  const LumiMaterialApp({super.key, required this.routerConfig, this.builder});

  final GoRouter routerConfig;
  final TransitionBuilder? builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Lumi',
      theme: buildAppTheme(),
      darkTheme: buildAppTheme(brightness: Brightness.dark),
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      routerConfig: routerConfig,
      builder: builder,
    );
  }
}
