import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _saved = DetectiveAnswers(
  disproveClues: ['I passed the last one'],
  statement: 'It could go fine',
);

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openForm(
    WidgetTester tester, {
    required bool withSaved,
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
    if (withSaved) {
      await tester.runAsync(
        () => app.db.exerciseRecordsDao.saveRecord(
          thoughtId: thoughtId,
          exercise: ExerciseKeys.detective,
          answers: _saved.toJson(),
          now: 2000,
        ),
      );
    }
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    if (!withSaved) {
      await tester.tap(find.textContaining('Not yet attempted'));
      await app.settle();
    }
    await tester.tap(find.text('Detective'));
    await app.settle();
    return app;
  }

  Future<String?> storedAnswers(ThoughtsTestApp app) async {
    return app.tester.runAsync<String?>(
      () => app.db.exerciseRecordsDao
          .watchRecord(thoughtId, ExerciseKeys.detective)
          .first,
    );
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  final deleteAction = find.byTooltip('Delete Detective');

  // DE-021
  testWidgets('Delete is shown for a thought that has a Detective', (
    tester,
  ) async {
    await openForm(tester, withSaved: true);

    expect(deleteAction, findsOneWidget);
  });

  // DE-022
  testWidgets('Delete is not shown on the edit screen', (tester) async {
    await openForm(tester, withSaved: false);

    expect(find.text('Realistic thought'), findsWidgets);
    expect(deleteAction, findsNothing);
  });

  // DE-022
  testWidgets(
    'Delete is not shown on the edit screen even with a saved record',
    (tester) async {
      final app = await openForm(tester, withSaved: true);
      await tester.tap(find.byTooltip('Edit Detective'));
      await app.settle();

      expect(deleteAction, findsNothing);
      expect(find.byIcon(deleteIcon), findsNothing);
    },
  );

  // DA-001
  testWidgets('the trash icon is the shared one, at the top right', (
    tester,
  ) async {
    await openForm(tester, withSaved: true);

    final icon = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(deleteIcon),
    );
    expect(icon, findsOneWidget);
    final bar = tester.getRect(find.byType(AppBar));
    final spot = tester.getCenter(icon);
    expect(bar.contains(spot), isTrue);
    expect(spot.dx, greaterThan(bar.center.dx));
  });

  // DA-003
  testWidgets('no trash icon for a thought with no Detective', (tester) async {
    await openForm(tester, withSaved: false);

    expect(find.byIcon(deleteIcon), findsNothing);
  });

  // DE-023
  testWidgets('tapping Delete asks first and deletes nothing yet', (
    tester,
  ) async {
    final app = await openForm(tester, withSaved: true);

    await tester.tap(deleteAction);
    await app.settle();

    expect(find.text('Delete this Detective?'), findsOneWidget);
    expect(await storedAnswers(app), isNotNull);
  });

  // DE-024, DE-026
  testWidgets('confirming deletes the Detective and closes the form', (
    tester,
  ) async {
    final app = await openForm(tester, withSaved: true);

    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(await storedAnswers(app), isNull);
    expect(location(app), '/thoughts/$thoughtId');
    expect(find.text('Delete this Detective?'), findsNothing);
    expect((await app.thoughts()).single.currentRating, 7);
    expect(await app.ratingCount(), 1);
  });

  // DE-025
  testWidgets('cancelling keeps the Detective and stays on view', (
    tester,
  ) async {
    final app = await openForm(tester, withSaved: true);

    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.text('Delete this Detective?'), findsNothing);
    expect(location(app), '/exercises/detective/thought/$thoughtId');
    expect(find.text('It could go fine'), findsOneWidget);
    expect(
      DetectiveAnswers.fromJson(await storedAnswers(app)).statement,
      'It could go fine',
    );
  });

  // DE-028
  testWidgets('reopening after delete shows an empty form', (tester) async {
    final app = await openForm(tester, withSaved: true);
    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    await tester.tap(find.textContaining('Not yet attempted'));
    await app.settle();
    await tester.tap(find.text('Detective'));
    await app.settle();
    final statement = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Realistic thought'),
    );
    expect(statement.controller!.text, isEmpty);
    expect(find.text('I passed the last one'), findsNothing);
    expect(deleteAction, findsNothing);
  });
}
