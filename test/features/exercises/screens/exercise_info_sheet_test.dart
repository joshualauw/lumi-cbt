import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:lumi_cbt/features/supplements/widgets/supplement_catalog.dart';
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

  // IS-001
  for (final exercise in exerciseCatalog) {
    testWidgets('the ${exercise.name} picker has the info icon', (
      tester,
    ) async {
      await open(tester, route: exercise.pickRoute);

      expect(info(exercise.name), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.info_outline),
        ),
        findsOneWidget,
      );
    });
  }

  // IS-006
  testWidgets('the picker keeps the icon in new thought mode', (tester) async {
    final app = await open(tester, route: detectiveExercise.pickRoute);

    await tester.tap(find.text('Create new thought'));
    await app.settle();

    expect(info('Detective'), findsOneWidget);
  });

  // IS-006
  testWidgets('the picker keeps the icon with no saved thoughts', (
    tester,
  ) async {
    await open(
      tester,
      route: controlCheckExercise.pickRoute,
      withThought: false,
    );

    expect(info('Control check'), findsOneWidget);
  });

  // IS-002
  for (final exercise in exerciseCatalog) {
    testWidgets('the ${exercise.name} form has the info icon and no Delete '
        'without a record', (tester) async {
      await open(tester, route: '${exercise.basePath}/thought/1');

      expect(info(exercise.name), findsOneWidget);
      expect(find.byTooltip('Delete ${exercise.name}'), findsNothing);
    });
  }

  // IS-003
  for (final exercise in exerciseCatalog) {
    testWidgets('the ${exercise.name} info icon is left of Delete', (
      tester,
    ) async {
      await open(
        tester,
        route: '${exercise.basePath}/thought/1',
        saved: exercise,
      );

      final delete = find.byTooltip('Delete ${exercise.name}');
      expect(delete, findsOneWidget);
      expect(
        tester.getCenter(info(exercise.name)).dx,
        lessThan(tester.getCenter(delete).dx),
      );
    });
  }

  // IS-013, IS-014, IS-015, ED-005
  for (final exercise in exerciseCatalog) {
    testWidgets('the ${exercise.name} sheet lists exactly its parts, '
        'numbered', (tester) async {
      await open(tester, route: exercise.pickRoute);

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

  // IS-014
  testWidgets('the Brace yourself sheet ends with What is most likely', (
    tester,
  ) async {
    await open(tester, route: braceYourselfExercise.pickRoute);

    await tester.tap(info('Brace yourself'));
    await tester.pumpAndSettle();

    expect(find.text('4. What is most likely'), findsOneWidget);
  });

  // IS-012
  testWidgets('each screen opens the sheet of its own exercise', (
    tester,
  ) async {
    await open(tester, route: braceYourselfExercise.formRoute(1));
    await tester.tap(info('Brace yourself'));
    await tester.pumpAndSettle();
    expect(find.text(braceYourselfExercise.about), findsOneWidget);
    expect(find.text(detectiveExercise.about), findsNothing);
  });

  // IS-023
  testWidgets('closing the sheet opens no form and chooses no thought', (
    tester,
  ) async {
    final app = await open(tester, route: detectiveExercise.pickRoute);
    await tester.tap(info('Detective'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(location(app), detectiveExercise.pickRoute);
    expect(find.text('Choose a thought'), findsOneWidget);
  });

  // IS-011
  testWidgets('text typed in a form is kept when the sheet closes', (
    tester,
  ) async {
    await open(tester, route: braceYourselfExercise.formRoute(1));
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

  // IS-007
  testWidgets('the Exercises and Supplements lists have no info icon', (
    tester,
  ) async {
    final app = await open(tester, route: '/exercises');
    expect(find.byIcon(Icons.info_outline), findsNothing);

    app.router.go('/supplements');
    await app.settle();
    expect(find.byIcon(Icons.info_outline), findsNothing);
    expect(find.text(copingKitSupplement.name), findsOneWidget);
  });
}
