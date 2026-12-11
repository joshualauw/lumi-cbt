import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/body_feelings_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openView(
    WidgetTester tester, {
    BodyFeelingsAnswers? saved,
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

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
    if (saved != null) {
      await tester.runAsync(
        () => app.db.exerciseRecordsDao.saveRecord(
          thoughtId: thoughtId,
          exercise: ExerciseKeys.bodyFeelings,
          answers: saved.toJson(),
          now: 2000,
        ),
      );
    }
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    app.router.push('/exercises/body-feelings/thought/$thoughtId');
    await app.settle();
    return app;
  }

  // BF-042
  testWidgets('app bar shows title, Info, Edit, Delete in order', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BodyFeelingsAnswers(strength: BodyStrength.mild),
    );

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Body feelings'),
      ),
      findsOneWidget,
    );
    final info = find.byTooltip('About Body feelings');
    final edit = find.byTooltip('Edit Body feelings');
    final delete = find.byTooltip('Delete Body feelings');
    expect(info, findsOneWidget);
    expect(edit, findsOneWidget);
    expect(delete, findsOneWidget);
    expect(tester.getTopLeft(info).dx, lessThan(tester.getTopLeft(edit).dx));
    expect(tester.getTopLeft(edit).dx, lessThan(tester.getTopLeft(delete).dx));
  });

  // BF-043
  testWidgets('shows places in body-place order and strength pill read-only', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BodyFeelingsAnswers(
        places: [
          PlaceText(BodyPlace.head, 'Light pressure'),
          PlaceText(BodyPlace.chest),
        ],
        strength: BodyStrength.medium,
      ),
    );

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text('Head'), findsOneWidget);
    expect(find.text('Light pressure'), findsOneWidget);
    expect(find.text('Chest'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Head')).dy,
      lessThan(tester.getTopLeft(find.text('Chest')).dy),
    );
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Not written yet'), findsNothing);
  });

  // BF-044
  testWidgets('shows muted None chosen yet when places are empty', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BodyFeelingsAnswers(strength: BodyStrength.medium),
    );

    expect(find.text('Where do you feel it?'), findsOneWidget);
    expect(find.text('None chosen yet'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
  });

  // BF-045
  testWidgets('shows muted Not chosen yet when strength is empty', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BodyFeelingsAnswers(places: [PlaceText(BodyPlace.chest)]),
    );

    expect(find.text('Chest'), findsOneWidget);
    expect(find.text('How strong is it?'), findsOneWidget);
    expect(find.text('Not chosen yet'), findsOneWidget);
  });

  // BF-046
  testWidgets('shows muted placeholders for an empty saved record', (
    tester,
  ) async {
    await openView(tester, saved: BodyFeelingsAnswers.empty);

    expect(find.text('None chosen yet'), findsOneWidget);
    expect(find.text('Not chosen yet'), findsOneWidget);
  });

  // BF-047
  testWidgets('tapping Edit opens prefilled form', (tester) async {
    final app = await openView(
      tester,
      saved: const BodyFeelingsAnswers(
        places: [PlaceText(BodyPlace.head, 'Tight')],
        strength: BodyStrength.strong,
      ),
    );

    await tester.tap(find.byTooltip('Edit Body feelings'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/body-feelings/thought/$thoughtId/edit',
    );
    expect(find.text('Tight'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  // BF-048
  testWidgets('missing record closes view back to thought detail', (
    tester,
  ) async {
    final app = await openView(tester, saved: null);

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/thoughts/$thoughtId',
    );
  });
}
