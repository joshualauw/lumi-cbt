import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'database_gate.dart';
import 'lumi_material_app.dart';
import 'router.dart';

/// The app root: routes, the theme, and the wait for the database.
class LumiApp extends StatefulWidget {
  const LumiApp({super.key});

  @override
  State<LumiApp> createState() => _LumiAppState();
}

class _LumiAppState extends State<LumiApp> {
  final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LumiMaterialApp(
      routerConfig: _router,
      builder: (context, child) =>
          DatabaseGate(child: child ?? const SizedBox.shrink()),
    );
  }
}
