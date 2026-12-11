import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/brace_yourself_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openView(
    WidgetTester tester, {
    BraceYourselfAnswers? saved,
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
          exercise: ExerciseKeys.braceYourself,
          answers: saved.toJson(),
          now: 2000,
        ),
      );
    }
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    app.router.push('/exercises/brace-yourself/thought/$thoughtId');
    await app.settle();
    return app;
  }

  // BY-022
  testWidgets('app bar shows title, Info, Edit, Delete in order', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BraceYourselfAnswers(action: 'Take a breath'),
    );

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Brace yourself'),
      ),
      findsOneWidget,
    );
    final info = find.byTooltip('About Brace yourself');
    final edit = find.byTooltip('Edit Brace yourself');
    final delete = find.byTooltip('Delete Brace yourself');
    expect(info, findsOneWidget);
    expect(edit, findsOneWidget);
    expect(delete, findsOneWidget);
    expect(tester.getTopLeft(info).dx, lessThan(tester.getTopLeft(edit).dx));
    expect(tester.getTopLeft(edit).dx, lessThan(tester.getTopLeft(delete).dx));
  });

  // BY-023
  testWidgets('shows thought and all four answers in order read-only', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BraceYourselfAnswers(
        action: 'Take a slow breath',
        worst: 'I freeze briefly',
        best: 'It feels easy',
        likely: 'A bit tense then fine',
      ),
    );

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    final answers = [
      'Take a slow breath',
      'I freeze briefly',
      'It feels easy',
      'A bit tense then fine',
    ];
    var prev = 0.0;
    for (final text in answers) {
      expect(find.text(text), findsOneWidget);
      final top = tester.getTopLeft(find.text(text)).dy;
      expect(top, greaterThan(prev));
      prev = top;
    }
    expect(find.byType(TextField), findsNothing);
  });

  // BY-024
  testWidgets('keeps unanswered questions visible with muted Not written yet', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BraceYourselfAnswers(worst: 'I freeze briefly'),
    );

    expect(find.text('I freeze briefly'), findsOneWidget);
    expect(find.text('Not written yet'), findsNWidgets(3));
  });

  // BY-025
  testWidgets('shows muted Not written yet for all four on empty record', (
    tester,
  ) async {
    await openView(tester, saved: BraceYourselfAnswers.empty);

    expect(find.text('Not written yet'), findsNWidgets(4));
  });

  // BY-026
  testWidgets('tapping Edit opens prefilled form', (tester) async {
    final app = await openView(
      tester,
      saved: const BraceYourselfAnswers(
        action: 'Take a breath',
        likely: 'It goes fine',
      ),
    );

    await tester.tap(find.byTooltip('Edit Brace yourself'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/brace-yourself/thought/$thoughtId/edit',
    );
    expect(find.text('Take a breath'), findsOneWidget);
    expect(find.text('It goes fine'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  // BY-027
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
