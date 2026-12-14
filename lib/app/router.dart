import 'package:go_router/go_router.dart';

import '../features/diary/screens/daily_basics_screen.dart';
import '../features/diary/screens/diary_entry_screen.dart';
import '../features/diary/screens/diary_screen.dart';
import '../features/exercises/widgets/exercise_catalog.dart';
import '../features/exposures/screens/exercise_comparison_screen.dart';
import '../features/exposures/screens/exposure_detail_screen.dart';
import '../features/exposures/screens/exposure_form_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/summary/screens/summary_screen.dart';
import '../features/supplements/screens/person_form_screen.dart';
import '../features/supplements/screens/supplements_screen.dart';
import '../features/supplements/widgets/supplement_catalog.dart';
import '../features/thoughts/screens/edit_thought_screen.dart';
import '../features/thoughts/screens/new_thought_screen.dart';
import '../features/thoughts/screens/thought_detail_screen.dart';
import '../features/thoughts/screens/thoughts_screen.dart';
import 'app_shell.dart';

/// Builds a fresh router that opens on [initialLocation], the Diary unless
/// told otherwise. Called once per app start.
GoRouter buildRouter({String initialLocation = '/diary'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/diary',
                builder: (context, state) => const DiaryScreen(),
              ),
            ],
          ),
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
                path: '/supplements',
                builder: (context, state) => const SupplementsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/summary',
                builder: (context, state) => const SummaryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      for (final exercise in exerciseCatalog) ...[
        GoRoute(
          path: exercise.viewPath,
          builder: (context, state) => exercise.viewBuilder(
            int.tryParse(state.pathParameters['thoughtId'] ?? '') ?? -1,
          ),
        ),
        GoRoute(
          path: exercise.editPath,
          builder: (context, state) => exercise.formBuilder(
            int.tryParse(state.pathParameters['thoughtId'] ?? '') ?? -1,
          ),
        ),
      ],
      for (final supplement in supplementCatalog) ...[
        GoRoute(
          path: supplement.openRoute,
          builder: (context, state) => supplement.openBuilder(),
        ),
        if (supplement.editBuilder case final editBuilder?)
          GoRoute(
            path: supplement.editRoute,
            builder: (context, state) => editBuilder(),
          ),
      ],
      GoRoute(
        path: '/supplements/people-around-me/open/add',
        builder: (context, state) => const PersonFormScreen(),
      ),
      GoRoute(
        path: '/supplements/people-around-me/open/:id/edit',
        builder: (context, state) => PersonFormScreen(
          personId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
      GoRoute(
        path: '/diary/:day/edit',
        builder: (context, state) =>
            DiaryEntryScreen(day: state.pathParameters['day'] ?? ''),
      ),
      GoRoute(
        path: '/diary/:day/basics',
        builder: (context, state) =>
            DailyBasicsScreen(day: state.pathParameters['day'] ?? ''),
      ),
      GoRoute(
        path: '/diary/:day/exposures/new',
        builder: (context, state) =>
            ExposureFormScreen.add(day: state.pathParameters['day'] ?? ''),
      ),
      GoRoute(
        path: '/exposures/:id',
        builder: (context, state) => ExposureDetailScreen(
          exposureId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
      GoRoute(
        path: '/exposures/:id/edit',
        builder: (context, state) => ExposureFormScreen.edit(
          exposureId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
      GoRoute(
        path: '/exposures/:id/compare/:slug',
        builder: (context, state) => ExerciseComparisonScreen(
          exposureId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
          exerciseSlug: state.pathParameters['slug'] ?? '',
        ),
      ),
      GoRoute(
        path: '/thoughts/new',
        builder: (context, state) => const NewThoughtScreen(),
      ),
      // After /thoughts/new, so "new" is never read as an id.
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
