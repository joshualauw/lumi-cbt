import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lumi_cbt/app/lumi_material_app.dart';
import 'package:lumi_cbt/app/router.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/diary_entries_dao.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/diary/providers/diary_providers.dart';
import 'package:lumi_cbt/features/diary/widgets/day_cell.dart';
import 'package:lumi_cbt/features/settings/providers/theme_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The app's real routes over an in-memory database, opened on Diary with a
/// fixed "today", for widget tests of the diary.
///
/// Drift works outside the test clock, so database calls go through
/// [tester.runAsync]; [settle] gives pending database events time to arrive.
class DiaryTestApp {
  DiaryTestApp._(this.tester, this.db, this.router);

  final WidgetTester tester;
  final AppDatabase db;
  final GoRouter router;

  DiaryEntriesDao get dao => db.diaryEntriesDao;

  /// 9 December 2026, a Wednesday.
  static final DateTime defaultToday = DateTime(2026, 12, 9, 14, 30);

  static Future<DiaryTestApp> pump(
    WidgetTester tester, {
    DateTime? today,
    Future<void> Function(DiaryEntriesDao dao)? seed,
    Future<void> Function(AppDatabase db)? seedDb,

    /// A theme choice to use instead of the stored one, for theme tests.
    ThemeMode? themeMode,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    final router = buildRouter(initialLocation: '/thoughts');
    addTearDown(() async {
      // Unmount, then let cancelled streams finish closing on the test clock
      // before the database closes.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      router.dispose();
      await tester.runAsync(db.close);
    });

    // Seeding happens before the app is mounted: a second write made while
    // streams are listening waits for a refresh that needs the test clock.
    if (seed != null) {
      await tester.runAsync(() => seed(db.diaryEntriesDao));
    }
    if (seedDb != null) {
      await tester.runAsync(() => seedDb(db));
    }

    tester.view.physicalSize = const Size(360 * 3, 800 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final now = today ?? defaultToday;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          databaseReadyProvider.overrideWith((ref) async {}),
          diaryClockProvider.overrideWithValue(() => now),
          if (themeMode != null)
            themeModeProvider.overrideWith((ref) => Stream.value(themeMode)),
        ],
        child: LumiMaterialApp(routerConfig: router),
      ),
    );
    router.go('/diary');

    final app = DiaryTestApp._(tester, db, router);
    await app.settle();
    return app;
  }

  /// Lets database events arrive and animations finish.
  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Runs a database call outside the test clock, then settles.
  Future<void> write(Future<void> Function(DiaryEntriesDao dao) action) async {
    await tester.runAsync(() => action(dao));
    await settle();
  }

  /// The cell of [day] in the grid shown, for [month] and [year].
  Finder cell(int day, {int month = 12, int year = 2026}) =>
      find.byWidgetPredicate(
        (w) => w is DayCell && w.date == DateTime(year, month, day),
      );
}
