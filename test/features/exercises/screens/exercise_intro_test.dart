import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/screens/exercise_intro_screen.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_card.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> openIntro(
    WidgetTester tester, {
    bool withThought = true,
  }) async {
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: withThought
          ? (dao) async {
              await dao.createThought(
                situation: 'Before the exam',
                anxiousThought: 'I will fail',
                rating: 7,
                now: 1000,
              );
            }
          : null,
    );
    app.router.go('/exercises');
    await app.settle();
    await tester.tap(find.byType(ExerciseCard));
    await app.settle();
    return app;
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  // EL-004
  testWidgets('the intro names the three parts and shows Start', (
    tester,
  ) async {
    await openIntro(tester);

    expect(find.text(detectiveExercise.about), findsOneWidget);
    expect(find.text('1. Clues that make it feel true'), findsOneWidget);
    expect(find.text('2. Clues that disprove it'), findsOneWidget);
    expect(find.text('3. A realistic thought'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text(needAThoughtMessage), findsNothing);
  });

  // EL-005
  testWidgets('Start opens the thought picker', (tester) async {
    final app = await openIntro(tester);

    await tester.tap(find.text('Start'));
    await app.settle();

    expect(location(app), '/exercises/detective/pick');
  });

  // EL-006
  testWidgets('leaving the intro shows the cards again', (tester) async {
    final app = await openIntro(tester);
    expect(find.byType(ExerciseCard), findsNothing);

    await tester.binding.handlePopRoute();
    await app.settle();

    expect(location(app), '/exercises');
    expect(find.byType(ExerciseCard), findsOneWidget);
  });

  // EL-007
  testWidgets('with no thoughts it shows the message instead of Start', (
    tester,
  ) async {
    await openIntro(tester, withThought: false);

    expect(find.text(needAThoughtMessage), findsOneWidget);
    expect(find.text('Capture a thought'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
  });

  // EL-008
  testWidgets('the capture button opens the capture form', (tester) async {
    final app = await openIntro(tester, withThought: false);

    await tester.tap(find.text('Capture a thought'));
    await app.settle();

    expect(location(app), '/thoughts/new');
    expect(find.text('New thought'), findsOneWidget);
  });

  // EL-009
  testWidgets('once a thought is saved, Start replaces the message', (
    tester,
  ) async {
    final app = await openIntro(tester, withThought: false);
    expect(find.text('Start'), findsNothing);

    await tester.runAsync(
      () => app.dao.createThought(
        situation: 'At the party',
        anxiousThought: 'Nobody likes me',
        rating: 6,
      ),
    );
    app.router.go('/exercises');
    await app.settle();
    await tester.tap(find.byType(ExerciseCard));
    await app.settle();

    expect(find.text('Start'), findsOneWidget);
    expect(find.text(needAThoughtMessage), findsNothing);
  });
}
