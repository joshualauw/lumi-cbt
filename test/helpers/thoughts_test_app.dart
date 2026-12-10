import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lumi_cbt/app/lumi_material_app.dart';
import 'package:lumi_cbt/app/router.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/settings/providers/theme_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The app's real routes over an in-memory database, for widget tests that
/// save and read thoughts.
///
/// Drift does its work outside the test clock, so database calls go through
/// [tester.runAsync]; [settle] gives pending database events time to arrive.
class ThoughtsTestApp {
  ThoughtsTestApp._(this.tester, this.db, this.router);

  final WidgetTester tester;
  final AppDatabase db;
  final GoRouter router;

  ThoughtsDao get dao => db.thoughtsDao;

  /// Opens the app on Thoughts (not the real default, the Diary), with [seed] run against the database first.
  static Future<ThoughtsTestApp> pump(
    WidgetTester tester, {
    Future<void> Function(ThoughtsDao dao)? seed,

    /// A theme choice to use instead of the stored one, for theme tests.
    ThemeMode? themeMode,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    final router = buildRouter(initialLocation: '/thoughts');
    addTearDown(() async {
      // Unmount, then let the cancelled database streams finish closing on the
      // test clock. Closing earlier deadlocks or throws, because stream
      // clean-up is scheduled with a timer.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      router.dispose();
      await tester.runAsync(db.close);
    });

    if (seed != null) {
      await tester.runAsync(() => seed(db.thoughtsDao));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          databaseReadyProvider.overrideWith((ref) async {}),
          if (themeMode != null)
            themeModeProvider.overrideWith((ref) => Stream.value(themeMode)),
        ],
        child: LumiMaterialApp(routerConfig: router),
      ),
    );

    final app = ThoughtsTestApp._(tester, db, router);
    await app.settle();
    return app;
  }

  /// Lets database events arrive and animations finish.
  ///
  /// Not `pumpAndSettle`: a loading spinner animates forever and would never
  /// return, so pump fixed fake time and give the database real time in between.
  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Every thought currently stored, newest first.
  Future<List<ThoughtSummary>> thoughts() async {
    final list = await tester.runAsync(() => dao.watchThoughts().first);
    return list!;
  }

  /// Number of belief rating rows currently stored.
  Future<int> ratingCount() async {
    final rows = await tester.runAsync(() => db.select(db.beliefRatings).get());
    return rows!.length;
  }
}
