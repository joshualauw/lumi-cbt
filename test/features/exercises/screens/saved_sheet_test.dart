import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/widgets/saved_checkmark.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:lumi_cbt/features/thoughts/widgets/rating_history_card.dart';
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

  // ES-005
  testWidgets('the sheet has Rescore now and Not now', (tester) async {
    await saveAndShowSheet(tester);

    expect(find.widgetWithText(FilledButton, 'Rescore now'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Not now'), findsOneWidget);
    expect(find.text('Go to Thoughts'), findsNothing);
  });

  // ES-008
  testWidgets('Not now opens Thoughts', (tester) async {
    final app = await saveAndShowSheet(tester);

    await tester.tap(find.text('Not now'));
    await app.settle();

    expect(find.text('Saved'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(location(app), '/thoughts');
  });

  // ES-009
  testWidgets('Rescore now closes the sheet, then opens the dialog', (
    tester,
  ) async {
    final app = await saveAndShowSheet(tester);

    await tester.tap(find.text('Rescore now'));
    await app.settle();

    expect(find.text('Saved'), findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('I will fail'),
      ),
      findsOneWidget,
    );
  });

  // ES-010
  testWidgets('cancelling the dialog opens Thoughts', (tester) async {
    final app = await saveAndShowSheet(tester);
    await tester.tap(find.text('Rescore now'));
    await app.settle();

    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(location(app), '/thoughts');
    expect(await app.ratingCount(), 1);
  });

  // ES-011, ES-012
  testWidgets('saving opens the detail, and Back from it opens Thoughts', (
    tester,
  ) async {
    final app = await saveAndShowSheet(tester);
    await tester.tap(find.text('Rescore now'));
    await app.settle();

    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Save'),
      ),
    );
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(location(app), startsWith('/thoughts/'));
    final history = find.byType(RatingHistoryCard);
    expect(history, findsNWidgets(2));
    expect(
      find.descendant(of: history.first, matching: find.text('0')),
      findsOneWidget,
    );

    await tester.binding.handlePopRoute();
    await app.settle();

    expect(location(app), '/thoughts');
    expect(find.byType(ThoughtsScreen), findsOneWidget);
  });

  // ES-007
  group('dismissing the sheet opens Thoughts', () {
    testWidgets('by tapping outside it', (tester) async {
      final app = await saveAndShowSheet(tester);

      await tester.tapAt(const Offset(500, 20));
      await app.settle();

      expect(find.text('Saved'), findsNothing);
      expect(location(app), '/thoughts');
    });

    testWidgets('by swiping it down', (tester) async {
      final app = await saveAndShowSheet(tester);

      await tester.fling(find.text('Saved'), const Offset(0, 800), 2000);
      await app.settle();

      expect(find.text('Saved'), findsNothing);
      expect(location(app), '/thoughts');
    });

    testWidgets('by going back', (tester) async {
      final app = await saveAndShowSheet(tester);

      await tester.binding.handlePopRoute();
      await app.settle();

      expect(find.text('Saved'), findsNothing);
      expect(location(app), '/thoughts');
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
    for (final text in ['Saved', 'Rescore now', 'Not now']) {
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

  // ES-015
  testWidgets('the buttons work while the checkmark is still animating', (
    tester,
  ) async {
    final app = await saveAndShowSheet(tester, settle: false);
    expect(find.text('Not now'), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.tap(find.text('Not now'));
    await app.settle();

    expect(find.text('Saved'), findsNothing);
    expect(location(app), '/thoughts');
  });
}
