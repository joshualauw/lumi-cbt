import 'package:go_router/go_router.dart';

import '../features/exercises/screens/detective_form_screen.dart';
import '../features/exercises/screens/detective_pick_screen.dart';
import '../features/exercises/screens/exercise_intro_screen.dart';
import '../features/exercises/screens/exercises_screen.dart';
import '../features/exercises/widgets/exercise_catalog.dart';
import '../features/thoughts/screens/edit_thought_screen.dart';
import '../features/thoughts/screens/new_thought_screen.dart';
import '../features/thoughts/screens/thought_detail_screen.dart';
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
      // Full-screen routes: they cover the bottom bar.
      GoRoute(
        path: '/exercises/detective',
        builder: (context, state) =>
            const ExerciseIntroScreen(exercise: detectiveExercise),
      ),
      GoRoute(
        path: '/exercises/detective/pick',
        builder: (context, state) => const DetectivePickScreen(),
      ),
      GoRoute(
        path: '/exercises/detective/thought/:thoughtId',
        builder: (context, state) => DetectiveFormScreen(
          thoughtId:
              int.tryParse(state.pathParameters['thoughtId'] ?? '') ?? -1,
        ),
      ),
      GoRoute(
        path: '/thoughts/new',
        builder: (context, state) => const NewThoughtScreen(),
      ),
      GoRoute(
        path: '/thoughts/:id',
        builder: (context, state) => ThoughtDetailScreen(
          thoughtId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
      GoRoute(
        path: '/thoughts/:id/edit',
        builder: (context, state) => EditThoughtScreen(
          thoughtId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
    ],
  );
}
