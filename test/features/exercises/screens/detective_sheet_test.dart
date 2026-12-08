import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:lumi_cbt/features/thoughts/widgets/rating_history_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  /// Saves a valid Detective and leaves the bottom sheet on screen.
  Future<ThoughtsTestApp> saveAndShowSheet(WidgetTester tester) async {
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
    await app.settle();
    return app;
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  // DE-017
  testWidgets('the sheet appears after a valid save', (tester) async {
    await saveAndShowSheet(tester);

    expect(find.text('Saved'), findsOneWidget);
  });

  // DE-018
  testWidgets('the sheet stays when the user does nothing', (tester) async {
    final app = await saveAndShowSheet(tester);

    await tester.pump(const Duration(minutes: 10));

    expect(find.text('Saved'), findsOneWidget);
    expect(location(app), startsWith('/exercises/detective/thought/'));
  });

  // DE-029
  testWidgets('the sheet has Rescore now and Not now', (tester) async {
    await saveAndShowSheet(tester);

    expect(find.widgetWithText(FilledButton, 'Rescore now'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Not now'), findsOneWidget);
    expect(find.text('Go to Thoughts'), findsNothing);
  });

  // DE-030
  testWidgets('Not now opens Thoughts', (tester) async {
    final app = await saveAndShowSheet(tester);

    await tester.tap(find.text('Not now'));
    await app.settle();

    expect(find.text('Saved'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(location(app), '/thoughts');
  });

  // DE-031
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

  // DE-032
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

  // DE-033, DE-034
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

  // DE-020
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
}
