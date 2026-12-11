import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _letGoTitle = "What could help me let go of the part I can't control?";

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openView(
    WidgetTester tester, {
    ControlCheckAnswers? saved,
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
          exercise: ExerciseKeys.controlCheck,
          answers: saved.toJson(),
          now: 2000,
        ),
      );
    }
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    app.router.push('/exercises/control-check/thought/$thoughtId');
    await app.settle();
    return app;
  }

  // CC-028
  testWidgets('app bar shows title, Info, Edit, Delete in order', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const ControlCheckAnswers(control: ControlLevel.partly),
    );

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Control check'),
      ),
      findsOneWidget,
    );
    final info = find.byTooltip('About Control check');
    final edit = find.byTooltip('Edit Control check');
    final delete = find.byTooltip('Delete Control check');
    expect(info, findsOneWidget);
    expect(edit, findsOneWidget);
    expect(delete, findsOneWidget);
    expect(tester.getTopLeft(info).dx, lessThan(tester.getTopLeft(edit).dx));
    expect(tester.getTopLeft(edit).dx, lessThan(tester.getTopLeft(delete).dx));
  });

  // CC-029
  testWidgets('shows thought, Outside my control, Why, and let-go read-only', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const ControlCheckAnswers(
        control: ControlLevel.outside,
        reason: 'I cannot control the marker',
        letGo: 'Focus on what I prepared',
      ),
    );

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text('Outside my control'), findsOneWidget);
    expect(find.text('I cannot control the marker'), findsOneWidget);
    expect(find.text(_letGoTitle), findsOneWidget);
    expect(find.text('Focus on what I prepared'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  // CC-030
  testWidgets('hides let-go section when In my control is chosen', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const ControlCheckAnswers(
        control: ControlLevel.inControl,
        reason: 'I can study',
      ),
    );

    expect(find.text('In my control'), findsOneWidget);
    expect(find.text('I can study'), findsOneWidget);
    expect(find.text(_letGoTitle), findsNothing);
  });

  // CC-031
  testWidgets('keeps empty Why and let-go visible with muted copy for Partly', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const ControlCheckAnswers(control: ControlLevel.partly),
    );

    expect(find.text('Partly'), findsOneWidget);
    expect(find.text('Why?'), findsOneWidget);
    expect(find.text(_letGoTitle), findsOneWidget);
    expect(find.text('Not written yet'), findsNWidgets(2));
  });

  // CC-032
  testWidgets('shows muted placeholders for an empty saved record', (
    tester,
  ) async {
    await openView(tester, saved: ControlCheckAnswers.empty);

    expect(find.text('Is this in your control?'), findsOneWidget);
    expect(find.text('Not chosen yet'), findsOneWidget);
    expect(find.text('Why?'), findsOneWidget);
    expect(find.text('Not written yet'), findsOneWidget);
    expect(find.text(_letGoTitle), findsNothing);
  });

  // CC-033
  testWidgets('tapping Edit opens prefilled form', (tester) async {
    final app = await openView(
      tester,
      saved: const ControlCheckAnswers(
        control: ControlLevel.partly,
        reason: 'Some of it',
        letGo: 'Take a walk',
      ),
    );

    await tester.tap(find.byTooltip('Edit Control check'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/control-check/thought/$thoughtId/edit',
    );
    expect(find.text('Some of it'), findsOneWidget);
    expect(find.text('Take a walk'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  // CC-034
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
