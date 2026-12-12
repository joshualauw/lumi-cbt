import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lumi_cbt/app/lumi_material_app.dart';
import 'package:lumi_cbt/app/router.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/supplements/logic/positive_goals.dart';
import 'package:lumi_cbt/features/supplements/logic/supplement_keys.dart';
import 'package:lumi_cbt/features/supplements/providers/supplement_providers.dart';
import 'package:lumi_cbt/features/supplements/screens/positive_goals_screen.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:material_ui/material_ui.dart';

class _PositiveGoalsApp {
  _PositiveGoalsApp(this.tester, this.db, this.router);

  final WidgetTester tester;
  final AppDatabase db;
  final GoRouter router;

  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
  }

  Future<int> addGoal(
    String title, {
    GoalScope scope = GoalScope.monthly,
    String period = '2026-12',
    bool done = false,
    int? now,
  }) async {
    final details = PositiveGoalDetails(
      scope: scope,
      period: period,
      done: done,
    );
    return (await tester.runAsync(
      () => db.supplementItemsDao.addItem(
        supplement: SupplementKeys.positiveGoals,
        title: title,
        details: details.toJsonString(),
        now: now,
      ),
    ))!;
  }
}

Future<_PositiveGoalsApp> _openScreen(
  WidgetTester tester, {
  Future<void> Function(AppDatabase db)? seed,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final db = AppDatabase(NativeDatabase.memory());
  final router = buildRouter(initialLocation: '/supplements');
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    router.dispose();
    await tester.runAsync(db.close);
  });

  if (seed != null) {
    await tester.runAsync(() => seed(db));
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        databaseReadyProvider.overrideWith((ref) async {}),
        positiveGoalsClockProvider.overrideWithValue(
          () => DateTime(2026, 12, 12, 10, 0),
        ),
      ],
      child: LumiMaterialApp(routerConfig: router),
    ),
  );

  final app = _PositiveGoalsApp(tester, db, router);
  router.push('/supplements/positive-goals/open');
  await app.settle();
  expect(find.byType(PositiveGoalsScreen), findsOneWidget);
  return app;
}

void main() {
  // PG-001, PG-002, PG-007, PG-016
  testWidgets('title bar, default Monthly December 2026, empty state, and FAB', (
    tester,
  ) async {
    await _openScreen(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Positive goals'),
      ),
      findsOneWidget,
    );
    expect(find.byType(BackButton), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PositiveGoalsScreen),
        matching: find.byIcon(Icons.info_outline),
      ),
      findsOneWidget,
    );
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(
      find.text('No goals for December 2026 yet. Tap + to add one.'),
      findsOneWidget,
    );
    expect(find.byTooltip('Add goal'), findsOneWidget);
  });

  // PG-003, PG-004, PG-005, PG-006, PG-008
  testWidgets('stepping months and switching to Yearly isolates periods', (
    tester,
  ) async {
    final app = await _openScreen(tester);
    await app.addGoal('December goal', period: '2026-12', now: 1000);
    await app.settle();
    expect(find.text('December goal'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pump();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('December goal'), findsNothing);

    await tester.tap(find.byTooltip('Next month'));
    await tester.pump();
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('December goal'), findsOneWidget);

    await tester.tap(find.byTooltip('Next month'));
    await tester.pump();
    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('December goal'), findsNothing);

    await tester.tap(find.text('Yearly'));
    await tester.pump();
    expect(find.text('2027'), findsOneWidget);
    expect(
      find.text('No goals for 2027 yet. Tap + to add one.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Previous year'));
    await tester.pump();
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('December goal'), findsNothing);
    expect(
      find.text('No goals for 2026 yet. Tap + to add one.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Previous year'));
    await tester.pump();
    expect(find.text('2025'), findsOneWidget);
  });

  // PG-009, PG-010, PG-011, PG-012, PG-013, PG-014, PG-015
  testWidgets('order, full text, completion count, and 1-tap toggle persist', (
    tester,
  ) async {
    const longGoal =
        'Take a calm twenty-minute walk outdoors at least three afternoons '
        'each week even when the schedule gets busy with work and therapy';
    final app = await _openScreen(tester);
    await app.addGoal('First goal', now: 1000);
    await app.addGoal(longGoal, now: 2000);
    await app.settle();

    expect(find.text('0 of 2 done'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('First goal')).dy,
      lessThan(tester.getTopLeft(find.text(longGoal)).dy),
    );

    final longTextWidget = tester.widget<Text>(find.text(longGoal));
    expect(longTextWidget.maxLines, isNull);
    expect(longTextWidget.overflow, isNull);

    // Check first goal in view mode
    await tester.tap(find.byType(Checkbox).first);
    await app.settle();
    expect(find.text('1 of 2 done'), findsOneWidget);
    final checkedText = tester.widget<Text>(find.text('First goal'));
    expect(checkedText.style?.decoration, TextDecoration.lineThrough);
    expect(
      tester.getTopLeft(find.text('First goal')).dy,
      lessThan(tester.getTopLeft(find.text(longGoal)).dy),
    );

    // Persists across stepping away and back
    await tester.tap(find.byTooltip('Next month'));
    await tester.pump();
    await tester.tap(find.byTooltip('Previous month'));
    await app.settle();
    expect(find.text('1 of 2 done'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);

    // Uncheck
    await tester.tap(find.byType(Checkbox).first);
    await app.settle();
    expect(find.text('0 of 2 done'), findsOneWidget);
  });

  // PG-017, PG-018, PG-019, PG-020, PG-021, PG-022
  testWidgets('add dialog validates, trims, cancels, and saves', (
    tester,
  ) async {
    final app = await _openScreen(tester);

    await tester.tap(find.byTooltip('Add goal'));
    await app.settle();
    expect(find.text('Add goal'), findsOneWidget);
    expect(find.text('Goal'), findsOneWidget);

    // Empty / spaces validation
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a goal'), findsOneWidget);

    // Error clears on typing
    await tester.enterText(find.byType(TextField), 'Read');
    await tester.pump();
    expect(find.text('Enter a goal'), findsNothing);

    // Cancel discards
    await tester.tap(find.text('Cancel'));
    await app.settle();
    expect(find.text('Read'), findsNothing);

    // Save trimmed
    await tester.tap(find.byTooltip('Add goal'));
    await app.settle();
    await tester.enterText(find.byType(TextField), '  Call a friend  ');
    await tester.tap(find.text('Save'));
    await app.settle();
    expect(find.text('Call a friend'), findsOneWidget);
    expect(find.text('0 of 1 done'), findsOneWidget);
  });

  // PG-023, PG-024, PG-025, PG-026, PG-027, PG-028
  testWidgets('edit keeps done state and delete asks confirmation', (
    tester,
  ) async {
    final app = await _openScreen(tester);
    await app.addGoal('Original goal', done: true, now: 1000);
    await app.addGoal('Second goal', now: 2000);
    await app.settle();

    // Open menu and check Edit + Delete (with trash icon)
    await tester.tap(find.byTooltip('Goal actions').first);
    await app.settle();
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.byIcon(deleteIcon), findsOneWidget);

    // Edit validation + save keeping checked state and position
    await tester.tap(find.text('Edit'));
    await app.settle();
    expect(find.text('Edit goal'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a goal'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Updated goal');
    await tester.tap(find.text('Save'));
    await app.settle();
    expect(find.text('Updated goal'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);
    expect(
      tester.getTopLeft(find.text('Updated goal')).dy,
      lessThan(tester.getTopLeft(find.text('Second goal')).dy),
    );

    // Delete cancel
    await tester.tap(find.byTooltip('Goal actions').first);
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();
    expect(find.text('Delete goal?'), findsOneWidget);
    expect(
      find.text('“Updated goal” will be deleted. This cannot be undone.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await app.settle();
    expect(find.text('Updated goal'), findsOneWidget);

    // Delete confirm
    await tester.tap(find.byTooltip('Goal actions').first);
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await app.settle();
    expect(find.text('Updated goal'), findsNothing);
    expect(find.text('Second goal'), findsOneWidget);
  });

  // PG-029, PG-030
  testWidgets('independent of thoughts and meets 48x48 accessibility targets', (
    tester,
  ) async {
    final app = await _openScreen(tester);
    await app.addGoal('Stay steady', now: 1000);
    final thoughtId = (await tester.runAsync(
      () => app.db.thoughtsDao.createThought(
        situation: 'Test',
        anxiousThought: 'Worry',
        rating: 6,
        priority: ThoughtPriority.medium,
      ),
    ))!;
    await tester.runAsync(() => app.db.thoughtsDao.deleteThought(thoughtId));
    await app.settle();

    expect(find.text('Stay steady'), findsOneWidget);

    for (final finder in [
      find.byTooltip('Previous month'),
      find.byTooltip('Next month'),
      find.byTooltip('Add goal'),
      find.byTooltip('Goal actions'),
      find.byType(Checkbox),
    ]) {
      final size = tester.getSize(finder.first);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });
}
