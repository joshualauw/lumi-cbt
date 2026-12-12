import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> open(
    WidgetTester tester, {
    required String route,
    bool withThought = true,
    ExerciseInfo? saved,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: withThought
          ? (dao) async {
              thoughtId = await dao.createThought(
                priority: ThoughtPriority.medium,
                situation: 'Before the exam',
                anxiousThought: 'I will fail',
                rating: 7,
                now: 1000,
              );
            }
          : null,
    );
    if (saved != null) {
      await tester.runAsync(
        () => app.db.exerciseRecordsDao.saveRecord(
          thoughtId: thoughtId,
          exercise: saved.key,
          answers: '{}',
          now: 2000,
        ),
      );
    }
    app.router.go(route);
    await app.settle();
    return app;
  }

  Finder info(String name) => find.byTooltip('About $name');

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  // IS-002
  for (final exercise in exerciseCatalog) {
    testWidgets('the ${exercise.name} edit screen has the info icon and no '
        'Delete', (tester) async {
      await open(tester, route: exercise.editRoute(1));

      expect(info(exercise.name), findsOneWidget);
      expect(find.byTooltip('Delete ${exercise.name}'), findsNothing);
    });
  }

  // IS-003, IS-031
  for (final exercise in exerciseCatalog) {
    testWidgets(
      'the ${exercise.name} view screen has the info icon left of Edit and '
      'Delete',
      (tester) async {
        await open(tester, route: exercise.viewRoute(1), saved: exercise);

        final edit = find.byTooltip('Edit ${exercise.name}');
        final delete = find.byTooltip('Delete ${exercise.name}');
        expect(info(exercise.name), findsOneWidget);
        expect(edit, findsOneWidget);
        expect(delete, findsOneWidget);
        expect(
          tester.getCenter(info(exercise.name)).dx,
          lessThan(tester.getCenter(edit).dx),
        );
        expect(
          tester.getCenter(edit).dx,
          lessThan(tester.getCenter(delete).dx),
        );
      },
    );
  }

  // IS-013, IS-014, IS-015, ED-005
  for (final exercise in exerciseCatalog) {
    testWidgets('the ${exercise.name} sheet lists exactly its parts, '
        'numbered', (tester) async {
      await open(tester, route: exercise.editRoute(1));

      await tester.tap(info(exercise.name));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text(exercise.about), findsOneWidget);
      expect(find.text('You will write down'), findsOneWidget);
      final labels = exercise.parts.labels;
      for (var i = 0; i < labels.length; i++) {
        expect(find.text('${i + 1}. ${labels[i]}'), findsOneWidget);
      }
      expect(find.textContaining('${labels.length + 1}. '), findsNothing);
      expect(find.text('I understand'), findsOneWidget);
    });
  }

  // IS-038
  testWidgets(
    'the Predict the outcome sheet ends with What is most likely',
    (tester) async {
      await open(tester, route: predictOutcomeExercise.editRoute(1));

      await tester.tap(info('Predict the outcome'));
      await tester.pumpAndSettle();

      expect(find.text('3. What is most likely'), findsOneWidget);
    },
  );

  // IS-014
  testWidgets('the Brace yourself sheet ends with Possible solutions', (
    tester,
  ) async {
    await open(tester, route: braceYourselfExercise.editRoute(1));

    await tester.tap(info('Brace yourself'));
    await tester.pumpAndSettle();

    expect(find.text('2. Possible solutions'), findsOneWidget);
  });

  // IS-012
  testWidgets('each screen opens the sheet of its own exercise', (
    tester,
  ) async {
    await open(tester, route: braceYourselfExercise.editRoute(1));
    await tester.tap(info('Brace yourself'));
    await tester.pumpAndSettle();
    expect(find.text(braceYourselfExercise.about), findsOneWidget);
    expect(find.text(detectiveExercise.about), findsNothing);
  });

  // IS-027, IS-019
  testWidgets('tapping info opens a sheet over the form and closing stays on '
      'the form', (tester) async {
    final app = await open(tester, route: detectiveExercise.editRoute(1));
    await tester.tap(info('Detective'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(location(app), detectiveExercise.editRoute(1));

    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(location(app), detectiveExercise.editRoute(1));
  });

  // IS-011
  testWidgets('text typed in a form is kept when the sheet closes', (
    tester,
  ) async {
    await open(tester, route: braceYourselfExercise.editRoute(1));
    await tester.enterText(
      find.widgetWithText(TextField, 'Action'),
      'Breathe and stay',
    );
    await tester.tap(info('Brace yourself'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();

    expect(find.text('Breathe and stay'), findsOneWidget);
  });
}
