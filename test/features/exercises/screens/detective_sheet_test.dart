import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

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
    expect(find.text('Go to Thoughts'), findsOneWidget);
  });

  // DE-018
  testWidgets('the sheet stays when the user does nothing', (tester) async {
    final app = await saveAndShowSheet(tester);

    await tester.pump(const Duration(minutes: 10));

    expect(find.text('Saved'), findsOneWidget);
    expect(location(app), startsWith('/exercises/detective/thought/'));
  });

  // DE-019
  testWidgets('the button opens Thoughts', (tester) async {
    final app = await saveAndShowSheet(tester);

    await tester.tap(find.text('Go to Thoughts'));
    await app.settle();

    expect(find.text('Saved'), findsNothing);
    expect(location(app), '/thoughts');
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
