import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/providers/diary_reminder_providers.dart';
import 'database_gate.dart';
import 'lumi_material_app.dart';
import 'router.dart';

/// The app root: routes, the theme, and the wait for the database.
class LumiApp extends ConsumerStatefulWidget {
  const LumiApp({super.key});

  @override
  ConsumerState<LumiApp> createState() => _LumiAppState();
}

class _LumiAppState extends ConsumerState<LumiApp> {
  final GoRouter _router = buildRouter();

  @override
  void initState() {
    super.initState();
    unawaited(
      ref
          .read(diaryReminderSchedulerProvider)
          .initialize(onTap: () => _router.go('/diary')),
    );
  }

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
