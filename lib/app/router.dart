import 'package:go_router/go_router.dart';

import '../features/exercises/screens/exercises_screen.dart';
import '../features/thoughts/screens/thoughts_screen.dart';
import 'app_shell.dart';

/// Builds a fresh router that opens on Thoughts. Called once per app start.
GoRouter buildRouter() {
  return GoRouter(
    initialLocation: '/thoughts',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/thoughts',
                builder: (context, state) => const ThoughtsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/exercises',
                builder: (context, state) => const ExercisesScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
