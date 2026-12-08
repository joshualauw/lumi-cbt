import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/widgets/saved_checkmark.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:lumi_cbt/features/exercises/screens/exercises_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  /// Saves a valid Detective and leaves the bottom sheet on screen.
  Future<ThoughtsTestApp> saveAndShowSheet(
    WidgetTester tester, {
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late int thoughtId;
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        thoughtId = await dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 'Before the exam',
          anxiousThought: 'I will fail',
          rating: 7,
          now: 1000,
        );
      },
    );
    app.router.go('/exercises/detective/thought/$thoughtId');
    await app.settle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Realistic thought'),
      'It could go fine',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    if (settle) {
      await app.settle();
    } else {
      // Long enough for the database write and the sheet to open, short of
      // the end of the checkmark animation.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      // The sheet slides in first; its buttons are in place a moment later.
      await tester.pump(const Duration(milliseconds: 150));
    }
    return app;
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  // ES-001
  testWidgets('the sheet appears after a valid save', (tester) async {
    await saveAndShowSheet(tester);

    expect(find.text('Saved'), findsOneWidget);
  });

  // ES-003
  testWidgets('the sheet stays when the user does nothing', (tester) async {
    final app = await saveAndShowSheet(tester);

    await tester.pump(const Duration(minutes: 10));

    expect(find.text('Saved'), findsOneWidget);
    expect(location(app), startsWith('/exercises/detective/thought/'));
  });

  // ES-017, ES-023
  testWidgets('the sheet has Go to thought and Explore other exercises', (
    tester,
  ) async {
    await saveAndShowSheet(tester);

    expect(find.widgetWithText(FilledButton, 'Go to thought'), findsOneWidget);
    expect(
      find.widgetWithText(TextButton, 'Explore other exercises'),
      findsOneWidget,
    );
    expect(find.text('Rescore now'), findsNothing);
    expect(find.text('Not now'), findsNothing);
    expect(find.textContaining('Rescore'), findsNothing);
  });

  // ES-019, ES-023
  testWidgets('Go to thought opens the thought, which still has Rescore', (
    tester,
  ) async {
    final app = await saveAndShowSheet(tester);

    await tester.tap(find.text('Go to thought'));
    await app.settle();

    expect(find.text('Saved'), findsNothing);
    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(location(app), startsWith('/thoughts/'));
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text('Rescore'), findsOneWidget);
  });

  // ES-020
  testWidgets('Back from the thought opens Thoughts', (tester) async {
    final app = await saveAndShowSheet(tester);
    await tester.tap(find.text('Go to thought'));
    await app.settle();

    await tester.binding.handlePopRoute();
    await app.settle();

    expect(location(app), '/thoughts');
    expect(find.byType(ThoughtsScreen), findsOneWidget);
  });

  // ES-021
  testWidgets('Explore other exercises opens the Exercises list', (
    tester,
  ) async {
    final app = await saveAndShowSheet(tester);

    await tester.tap(find.text('Explore other exercises'));
    await app.settle();

    expect(find.text('Saved'), findsNothing);
    expect(location(app), '/exercises');
    expect(find.byType(ExercisesScreen), findsOneWidget);
  });

  // ES-022
  group('dismissing the sheet opens the Exercises list', () {
    testWidgets('by tapping outside it', (tester) async {
      final app = await saveAndShowSheet(tester);

      await tester.tapAt(const Offset(500, 20));
      await app.settle();

      expect(find.text('Saved'), findsNothing);
      expect(location(app), '/exercises');
    });

    testWidgets('by swiping it down', (tester) async {
      final app = await saveAndShowSheet(tester);

      await tester.fling(find.text('Saved'), const Offset(0, 800), 2000);
      await app.settle();

      expect(find.text('Saved'), findsNothing);
      expect(location(app), '/exercises');
    });

    testWidgets('by going back', (tester) async {
      final app = await saveAndShowSheet(tester);

      await tester.binding.handlePopRoute();
      await app.settle();

      expect(find.text('Saved'), findsNothing);
      expect(location(app), '/exercises');
    });
  });

  // ES-004
  testWidgets('the sheet is plain, with a small green checkmark on top', (
    tester,
  ) async {
    await saveAndShowSheet(tester);

    final sheet = tester.widget<BottomSheet>(find.byType(BottomSheet));
    // The theme's normal light sheet color, not a green fill.
    expect(sheet.backgroundColor!.computeLuminance(), greaterThan(0.85));
    expect(tester.getSize(find.byType(SavedCheckmark)).width, lessThan(56));

    final sheetCenter = tester.getCenter(find.byType(BottomSheet)).dx;
    expect(tester.getCenter(find.byType(SavedCheckmark)).dx, sheetCenter);
    expect(
      tester.getTopLeft(find.byType(SavedCheckmark)).dy,
      lessThan(tester.getTopLeft(find.text('Saved')).dy),
    );
    for (final text in ['Saved', 'Go to thought', 'Explore other exercises']) {
      expect(tester.getCenter(find.text(text)).dx, closeTo(sheetCenter, 1));
    }
    final message = find.textContaining('how strongly do you believe');
    expect(tester.widget<Text>(message).textAlign, TextAlign.center);
  });

  // ES-006
  testWidgets("Detective's message talks about the clues", (tester) async {
    await saveAndShowSheet(tester);

    expect(find.textContaining('looked at the clues'), findsOneWidget);
  });

  // ES-024
  testWidgets('the buttons work while the checkmark is still animating', (
    tester,
  ) async {
    final app = await saveAndShowSheet(tester, settle: false);
    expect(find.text('Explore other exercises'), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.tap(find.text('Explore other exercises'));
    await app.settle();

    expect(find.text('Saved'), findsNothing);
    expect(location(app), '/exercises');
  });

  testWidgets('Go to thought also works while the checkmark animates', (
    tester,
  ) async {
    final app = await saveAndShowSheet(tester, settle: false);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.tap(find.text('Go to thought'));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
  });
}
