import 'package:flutter_test/flutter_test.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _letGoTitle = "What could help me let go of the part I can't control?";
const _formPath = '/exercises/control-check/thought';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openForm(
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
    app.router.go('$_formPath/$thoughtId/edit');
    await app.settle();
    return app;
  }

  Future<ControlCheckAnswers?> stored(ThoughtsTestApp app) async {
    final json = await app.tester.runAsync(
      () => app.db.exerciseRecordsDao
          .watchRecord(thoughtId, ExerciseKeys.controlCheck)
          .first,
    );
    return json == null ? null : ControlCheckAnswers.fromJson(json);
  }

  Future<int> recordCount(ThoughtsTestApp app) async {
    final rows = await app.tester.runAsync(
      () => app.db.select(app.db.exerciseRecords).get(),
    );
    return rows!.length;
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pump();
  }

  Future<void> tapSave(ThoughtsTestApp app) async {
    await app.tester.ensureVisible(find.text('Save'));
    await app.tester.tap(find.text('Save'));
    await app.settle();
  }

  Color borderOf(WidgetTester tester, String label) {
    final box = find.ancestor(
      of: find.text(label),
      matching: find.byType(Container),
    );
    final decoration = tester.widget<Container>(box.first).decoration!;
    return ((decoration as BoxDecoration).border! as Border).top.color;
  }

  final primary = buildAppTheme().colorScheme.primary;

  // CC-001
  testWidgets('the form shows the thought, the question, three boxes, Why', (
    tester,
  ) async {
    await openForm(tester);

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text('Is this in your control?'), findsOneWidget);
    for (final label in ['In my control', 'Partly', 'Outside my control']) {
      expect(find.text(label), findsOneWidget);
      expect(borderOf(tester, label), isNot(primary));
    }
    expect(find.text('Why?'), findsOneWidget);
    expect(field('Reason'), findsOneWidget);
  });

  // CC-002
  testWidgets('the thought text is not in an editable field', (tester) async {
    await openForm(tester);

    for (final text in ['Before the exam', 'I will fail']) {
      expect(
        find.descendant(of: find.byType(TextField), matching: find.text(text)),
        findsNothing,
      );
    }
  });

  // CC-003, CC-004
  testWidgets('one box is chosen at a time, in green', (tester) async {
    await openForm(tester);

    await choose(tester, 'Partly');
    expect(borderOf(tester, 'Partly'), primary);
    expect(tester.widget<Text>(find.text('Partly')).style!.color, primary);
    expect(borderOf(tester, 'In my control'), isNot(primary));

    await choose(tester, 'Outside my control');
    expect(borderOf(tester, 'Outside my control'), primary);
    expect(borderOf(tester, 'Partly'), isNot(primary));
  });

  // CC-026
  testWidgets('saving an empty form creates a Control check with no choice', (
    tester,
  ) async {
    final app = await openForm(tester);

    await tapSave(app);

    final saved = await stored(app);
    expect(saved, isNotNull);
    expect(saved!.control, isNull);
    expect(saved.reason, isEmpty);
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '$_formPath/$thoughtId',
    );
    expect(find.text('Not chosen yet'), findsOneWidget);
    expect(find.text('Not written yet'), findsOneWidget);
  });

  // CC-027
  testWidgets('a Why text without a choice is saved', (tester) async {
    final app = await openForm(tester);
    await tester.enterText(field('Reason'), 'It depends on the marker');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.control, isNull);
    expect(saved.reason, 'It depends on the marker');
  });

  // CC-006
  testWidgets('a choice alone is enough to save', (tester) async {
    final app = await openForm(tester);
    await choose(tester, 'In my control');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.control, ControlLevel.inControl);
    expect(saved.reason, isEmpty);
    expect(saved.letGo, isEmpty);
  });

  // CC-007
  testWidgets('spaces only in Why is saved as empty', (tester) async {
    final app = await openForm(tester);
    await choose(tester, 'Partly');
    await tester.enterText(field('Reason'), '    ');

    await tapSave(app);

    expect((await stored(app))!.reason, isEmpty);
  });

  // CC-008, CC-009, CC-010
  testWidgets('the let-go field shows only for Partly and Outside my control', (
    tester,
  ) async {
    await openForm(tester);
    expect(find.text(_letGoTitle), findsNothing);
    expect(field('Letting go'), findsNothing);

    await choose(tester, 'Partly');
    expect(find.text(_letGoTitle), findsOneWidget);
    expect(field('Letting go'), findsOneWidget);

    await choose(tester, 'In my control');
    expect(find.text(_letGoTitle), findsNothing);
    expect(field('Letting go'), findsNothing);

    await choose(tester, 'Outside my control');
    expect(find.text(_letGoTitle), findsOneWidget);
    expect(field('Letting go'), findsOneWidget);
  });

  // CC-011
  testWidgets('a let-go text is not saved when the choice is In my control', (
    tester,
  ) async {
    final app = await openForm(tester);
    await choose(tester, 'Partly');
    await tester.enterText(field('Letting go'), 'A long walk');
    await choose(tester, 'In my control');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.control, ControlLevel.inControl);
    expect(saved.letGo, isEmpty);
  });

  // CC-012
  testWidgets('a let-go text is saved for Outside my control', (tester) async {
    final app = await openForm(tester);
    await choose(tester, 'Outside my control');
    await tester.enterText(field('Reason'), 'The marking is not mine');
    await tester.enterText(field('Letting go'), '  A long walk ');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.control, ControlLevel.outside);
    expect(saved.reason, 'The marking is not mine');
    expect(saved.letGo, 'A long walk');
  });

  // CC-013
  testWidgets('the first save gives the thought a Control check', (
    tester,
  ) async {
    final app = await openForm(tester);
    expect(await stored(app), isNull);
    await choose(tester, 'Partly');

    await tapSave(app);

    expect(await stored(app), isNotNull);
    expect(await recordCount(app), 1);
  });

  // CC-014
  testWidgets('reopening shows the saved choice and texts', (tester) async {
    await openForm(
      tester,
      saved: const ControlCheckAnswers(
        control: ControlLevel.outside,
        reason: 'The marking is not mine',
        letGo: 'A long walk',
      ),
    );

    expect(borderOf(tester, 'Outside my control'), primary);
    expect(find.text('The marking is not mine'), findsOneWidget);
    expect(find.text('A long walk'), findsOneWidget);
    expect(field('Letting go'), findsOneWidget);
  });

  // CC-015
  testWidgets('saving again changes the same record', (tester) async {
    final app = await openForm(
      tester,
      saved: const ControlCheckAnswers(
        control: ControlLevel.partly,
        reason: 'Some of it',
        letGo: 'A walk',
      ),
    );
    await choose(tester, 'In my control');
    await tester.enterText(field('Reason'), 'I can study');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.control, ControlLevel.inControl);
    expect(saved.reason, 'I can study');
    expect(saved.letGo, isEmpty);
    expect(await recordCount(app), 1);
  });

  // CC-016
  testWidgets('leaving after changes keeps the saved Control check', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const ControlCheckAnswers(
        control: ControlLevel.partly,
        reason: 'Some of it',
      ),
    );
    await choose(tester, 'Outside my control');
    await tester.enterText(field('Reason'), 'Something else entirely');

    app.router.go('/thoughts/$thoughtId');
    await app.settle();

    final saved = await stored(app);
    expect(saved!.control, ControlLevel.partly);
    expect(saved.reason, 'Some of it');
  });

  // CC-017
  testWidgets('deleting the thought deletes its Control check', (tester) async {
    final app = await openForm(
      tester,
      saved: const ControlCheckAnswers(control: ControlLevel.partly),
    );

    await tester.runAsync(() => app.db.thoughtsDao.deleteThought(thoughtId));

    expect(await recordCount(app), 0);
  });

  // CC-035
  testWidgets(
    'first save from Not yet attempted opens view and Back returns to detail',
    (tester) async {
      final app = await openForm(tester);
      app.router.go('/thoughts/$thoughtId');
      await app.settle();
      await tester.tap(find.textContaining('Not yet attempted'));
      await app.settle();
      await tester.tap(find.text('Control check'));
      await app.settle();

      await choose(tester, 'Partly');
      await tester.enterText(field('Reason'), 'Some of it is mine');
      await tapSave(app);

      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '$_formPath/$thoughtId',
      );
      expect(find.text('Partly'), findsOneWidget);
      expect(find.text('Some of it is mine'), findsOneWidget);
      expect(find.text('Save'), findsNothing);

      app.router.pop();
      await app.settle();
      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/thoughts/$thoughtId',
      );
    },
  );

  // CC-036
  testWidgets('saving an edit from view returns to view with updated answer', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const ControlCheckAnswers(
        control: ControlLevel.partly,
        reason: 'Old reason',
      ),
    );
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    await tester.tap(find.text('Control check'));
    await app.settle();
    await tester.tap(find.byTooltip('Edit Control check'));
    await app.settle();

    await tester.enterText(field('Reason'), 'New reason');
    await tapSave(app);

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '$_formPath/$thoughtId',
    );
    expect(find.text('New reason'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });
}
