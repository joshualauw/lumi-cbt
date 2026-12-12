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
  testWidgets('shows thought, action, and solution cards in order read-only', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BraceYourselfAnswers(
        action: 'Take a slow breath',
        solutions: [
          BraceSolution(
            solution: 'Dry run',
            pros: 'Feels calmer',
            cons: 'Takes 15 minutes',
          ),
          BraceSolution(
            solution: 'Bring bullet notes',
            pros: 'Easy fallback',
            cons: 'Need to prepare them',
          ),
        ],
      ),
    );

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    final ordered = [
      'Take a slow breath',
      'Dry run',
      'Feels calmer',
      'Takes 15 minutes',
      'Bring bullet notes',
      'Easy fallback',
      'Need to prepare them',
    ];
    var prev = 0.0;
    for (final text in ordered) {
      expect(find.text(text), findsOneWidget);
      final top = tester.getTopLeft(find.text(text)).dy;
      expect(top, greaterThan(prev));
      prev = top;
    }
    expect(find.byType(TextField), findsNothing);
  });

  // BY-024
  testWidgets('action only shows muted None written yet for solutions', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BraceYourselfAnswers(action: 'Take a breath'),
    );

    expect(find.text('Take a breath'), findsOneWidget);
    expect(find.text('None written yet'), findsOneWidget);
  });

  // BY-025
  testWidgets('shows muted placeholders on empty record', (tester) async {
    await openView(tester, saved: BraceYourselfAnswers.empty);

    expect(find.text('Not written yet'), findsOneWidget);
    expect(find.text('None written yet'), findsOneWidget);
  });

  // BY-033
  testWidgets('partial solution card shows muted Not written yet for empty field', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const BraceYourselfAnswers(
        action: 'Take a breath',
        solutions: [
          BraceSolution(solution: 'Keep notes', pros: 'Easy fallback', cons: ''),
        ],
      ),
    );

    expect(find.text('Keep notes'), findsOneWidget);
    expect(find.text('Easy fallback'), findsOneWidget);
    expect(find.text('Not written yet'), findsOneWidget);
  });

  // BY-026
  testWidgets('tapping Edit opens prefilled form', (tester) async {
    final app = await openView(
      tester,
      saved: const BraceYourselfAnswers(
        action: 'Take a breath',
        solutions: [BraceSolution(solution: 'Dry run', pros: 'Calmer')],
      ),
    );

    await tester.tap(find.byTooltip('Edit Brace yourself'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/brace-yourself/thought/$thoughtId/edit',
    );
    expect(find.text('Take a breath'), findsOneWidget);
    expect(find.text('Dry run'), findsOneWidget);
    expect(find.text('Calmer'), findsOneWidget);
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
