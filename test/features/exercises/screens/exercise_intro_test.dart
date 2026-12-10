import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_card.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  Future<ThoughtsTestApp> openIntro(
    WidgetTester tester, {
    bool withThought = true,
    ExerciseInfo exercise = detectiveExercise,
  }) async {
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: withThought
          ? (dao) async {
              await dao.createThought(
                priority: ThoughtPriority.medium,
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
    await tester.tap(find.widgetWithText(ExerciseCard, exercise.name));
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
  });

  // EL-005
  testWidgets('Start opens the thought picker', (tester) async {
    final app = await openIntro(tester);

    await tester.tap(find.text('Start'));
    await app.settle();

    expect(location(app), detectiveExercise.pickRoute);
  });

  // EL-006
  testWidgets('leaving the intro shows the cards again', (tester) async {
    final app = await openIntro(tester);
    expect(find.byType(ExerciseCard), findsNothing);

    await tester.binding.handlePopRoute();
    await app.settle();

    expect(location(app), '/exercises');
    expect(find.byType(ExerciseCard), findsNWidgets(exerciseCatalog.length));
  });

  // EL-011
  testWidgets('with no thoughts Start is still shown and opens the picker', (
    tester,
  ) async {
    final app = await openIntro(tester, withThought: false);

    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Capture a thought'), findsNothing);
    expect(find.textContaining('Capture one first'), findsNothing);

    await tester.tap(find.text('Start'));
    await app.settle();

    expect(location(app), detectiveExercise.pickRoute);
  });

  // EL-015
  testWidgets('the Control check intro names its three parts and shows Start', (
    tester,
  ) async {
    await openIntro(tester, exercise: controlCheckExercise);

    expect(find.text(controlCheckExercise.about), findsOneWidget);
    expect(find.text('1. Whether it is in your control'), findsOneWidget);
    expect(find.text('2. Why you think so'), findsOneWidget);
    expect(
      find.text('3. What could help you let go of the part you cannot control'),
      findsOneWidget,
    );
    expect(find.text('Start'), findsOneWidget);
  });

  // EL-016
  testWidgets('Start on the Control check intro opens its picker', (
    tester,
  ) async {
    final app = await openIntro(tester, exercise: controlCheckExercise);

    await tester.tap(find.text('Start'));
    await app.settle();

    expect(location(app), controlCheckExercise.pickRoute);
  });

  // EL-020
  testWidgets('the Body feelings intro names its three parts and shows Start', (
    tester,
  ) async {
    await openIntro(tester, exercise: bodyFeelingsExercise);

    expect(find.text(bodyFeelingsExercise.about), findsOneWidget);
    expect(find.text('1. Where you feel it'), findsOneWidget);
    expect(find.text('2. What it feels like'), findsOneWidget);
    expect(find.text('3. How strong it is'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });

  // EL-021
  testWidgets('Start on the Body feelings intro opens its picker', (
    tester,
  ) async {
    final app = await openIntro(tester, exercise: bodyFeelingsExercise);

    await tester.tap(find.text('Start'));
    await app.settle();

    expect(location(app), bodyFeelingsExercise.pickRoute);
  });

  // EL-025
  testWidgets('the Brace yourself intro names its four parts and shows '
      'Start', (tester) async {
    await openIntro(tester, exercise: braceYourselfExercise);

    expect(find.text(braceYourselfExercise.about), findsOneWidget);
    expect(find.text('1. What you will do'), findsOneWidget);
    expect(find.text('2. The worst that could happen'), findsOneWidget);
    expect(find.text('3. The best that could happen'), findsOneWidget);
    expect(find.text('4. What is most likely'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });

  // ED-005
  for (final exercise in exerciseCatalog) {
    testWidgets('the ${exercise.name} intro lists exactly its part labels', (
      tester,
    ) async {
      await openIntro(tester, exercise: exercise);

      final labels = exercise.parts.labels;
      for (var i = 0; i < labels.length; i++) {
        expect(find.text('${i + 1}. ${labels[i]}'), findsOneWidget);
      }
      expect(find.textContaining('${labels.length + 1}. '), findsNothing);
    });
  }

  // EL-026
  testWidgets('Start on the Brace yourself intro opens its picker', (
    tester,
  ) async {
    final app = await openIntro(tester, exercise: braceYourselfExercise);

    await tester.tap(find.text('Start'));
    await app.settle();

    expect(location(app), braceYourselfExercise.pickRoute);
  });
}
