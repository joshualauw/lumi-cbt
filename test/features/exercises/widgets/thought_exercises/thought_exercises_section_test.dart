import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/body_feelings_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/logic/brace_yourself_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_outcome_answers.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:lumi_cbt/features/exercises/widgets/thought_exercises/not_yet_attempted_row.dart';
import 'package:lumi_cbt/features/exercises/widgets/thought_exercises/not_yet_attempted_section.dart';
import 'package:lumi_cbt/features/exercises/widgets/thought_exercises/thought_exercise_card.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/thoughts_test_app.dart';

void main() {
  late int id;

  Future<ThoughtsTestApp> openDetail(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        id = await dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 'At the party',
          anxiousThought: 'Nobody likes me',
          rating: 7,
          now: 1000,
        );
      },
    );
    app.router.push('/thoughts/$id');
    await app.settle();
    return app;
  }

  Future<void> save(
    ThoughtsTestApp app,
    String exercise,
    String answers,
  ) async {
    await app.tester.runAsync(
      () => app.db.exerciseRecordsDao.saveRecord(
        thoughtId: id,
        exercise: exercise,
        answers: answers,
      ),
    );
    await app.settle();
  }

  const partlyDetective = DetectiveAnswers(
    disproveClues: ['Sam texted me'],
    statement: 'Some people like me',
  );

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  Finder notYetHeader(int n) => find.text('Not yet attempted ($n)');
  final total = exerciseCatalog.length;

  // TD-043, TD-069
  testWidgets('a thought with no record has no Exercises title, only the '
      'collapsed section', (tester) async {
    await openDetail(tester);

    expect(find.text('Exercises'), findsNothing);
    expect(find.byType(ThoughtExerciseCard), findsNothing);
    expect(notYetHeader(total), findsOneWidget);
    expect(find.byType(NotYetAttemptedRow), findsNothing);
  });

  // TD-040, TD-041, TD-044, TD-068
  testWidgets('the section lists only the exercises with a record', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());

    expect(find.text('Exercises'), findsOneWidget);
    expect(find.text('Exercises History'), findsNothing);
    expect(find.byType(ThoughtExerciseCard), findsOneWidget);
    expect(find.text('Detective'), findsOneWidget);
    expect(find.text('Control check'), findsNothing);
    expect(find.text('Body feelings'), findsNothing);
    expect(notYetHeader(total - 1), findsOneWidget);
    expect(top(tester, 'Exercises'), lessThan(top(tester, 'Detective')));
    expect(
      top(tester, 'Detective'),
      lessThan(top(tester, 'Not yet attempted (${total - 1})')),
    );
  });

  // TD-070
  testWidgets('with every exercise saved there is no Not yet attempted', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());
    await save(
      app,
      ExerciseKeys.controlCheck,
      const ControlCheckAnswers(control: ControlLevel.partly).toJson(),
    );
    await save(
      app,
      ExerciseKeys.bodyFeelings,
      BodyFeelingsAnswers.empty.toJson(),
    );
    await save(
      app,
      ExerciseKeys.predictOutcome,
      const PredictOutcomeAnswers().toJson(),
    );
    await save(
      app,
      ExerciseKeys.braceYourself,
      const BraceYourselfAnswers().toJson(),
    );

    expect(find.byType(ThoughtExerciseCard), findsNWidgets(total));
    expect(find.byType(NotYetAttemptedSection), findsNothing);
  });

  // TD-071, TD-072, TD-074, TD-075
  testWidgets('the header opens and closes lean rows with a muted icon', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());
    final n = total - 1;

    await tester.tap(notYetHeader(n));
    await app.settle();

    final rows = find.byType(NotYetAttemptedRow);
    expect(rows, findsNWidgets(n));
    expect(
      [
        for (final row in tester.widgetList<NotYetAttemptedRow>(rows))
          row.exercise.name,
      ],
      [
        for (final e in exerciseCatalog)
          if (e.key != ExerciseKeys.detective) e.name,
      ],
    );
    final row = rows.first;
    expect(
      find.descendant(of: row, matching: find.byType(Text)),
      findsOneWidget,
    );
    Color? avatar(Finder f) => tester
        .widget<CircleAvatar>(
          find.descendant(of: f, matching: find.byType(CircleAvatar)),
        )
        .backgroundColor;
    expect(avatar(row), isNot(avatar(find.byType(ThoughtExerciseCard))));

    await tester.tap(notYetHeader(n));
    await app.settle();
    expect(rows, findsNothing);
  });

  // TD-073
  testWidgets('the section starts collapsed when the thought is reopened', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await tester.tap(notYetHeader(total));
    await app.settle();
    expect(find.byType(NotYetAttemptedRow), findsWidgets);

    await tester.binding.handlePopRoute();
    await app.settle();
    app.router.push('/thoughts/$id');
    await app.settle();

    expect(find.byType(NotYetAttemptedRow), findsNothing);
  });

  // TD-076, TD-077, TD-078, TD-079
  testWidgets('the header and rows are announced and are buttons', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await openDetail(tester);
    final header = find.bySemanticsLabel(
      'Not yet attempted, $total exercises, collapsed',
    );
    expect(header, findsOneWidget);
    expect(tester.getSemantics(header).flagsCollection.isButton, isTrue);
    expect(tester.getSize(header).height, greaterThanOrEqualTo(48));

    await tester.tap(header);
    await app.settle();

    expect(
      find.bySemanticsLabel('Not yet attempted, $total exercises, expanded'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Detective, not yet attempted'),
      findsOneWidget,
    );
    for (final row in tester.widgetList(find.byType(NotYetAttemptedRow))) {
      final finder = find.byWidget(row);
      expect(tester.getSemantics(finder).flagsCollection.isButton, isTrue);
      expect(tester.getSize(finder).height, greaterThanOrEqualTo(48));
    }
    handle.dispose();
  });

  // TD-042, TD-082, TD-083
  testWidgets('cards come in canonical order with each exercise icon', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(
      app,
      ExerciseKeys.braceYourself,
      const BraceYourselfAnswers().toJson(),
    );
    await save(
      app,
      ExerciseKeys.predictOutcome,
      const PredictOutcomeAnswers().toJson(),
    );
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());
    await save(
      app,
      ExerciseKeys.bodyFeelings,
      BodyFeelingsAnswers.empty.toJson(),
    );
    await save(
      app,
      ExerciseKeys.controlCheck,
      const ControlCheckAnswers(control: ControlLevel.partly).toJson(),
    );

    final cards = tester
        .widgetList<ThoughtExerciseCard>(find.byType(ThoughtExerciseCard))
        .toList();
    expect(cards.map((c) => c.exercise.name).toList(), [
      'Control check',
      'Body feelings',
      'Detective',
      'Predict the outcome',
      'Brace yourself',
    ]);
    expect(cards.map((c) => c.exercise.icon).toList(), [
      Icons.tune,
      Icons.accessibility_new,
      Icons.search,
      Icons.visibility_outlined,
      Icons.shield_outlined,
    ]);
    final tops = [
      top(tester, 'Control check'),
      top(tester, 'Body feelings'),
      top(tester, 'Detective'),
      top(tester, 'Predict the outcome'),
      top(tester, 'Brace yourself'),
    ];
    expect(tops, [...tops]..sort());
  });

  // TD-045, TD-046
  testWidgets('the header shows the icon, the name and the doneness', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());

    final card = find.byType(ThoughtExerciseCard);
    expect(
      find.descendant(of: card, matching: find.byIcon(Icons.search)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Detective')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('2/3 done')),
      findsOneWidget,
    );
  });

  // TD-048, TD-052
  testWidgets('a Control check in my control is 2/2 and hides let-go', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(
      app,
      ExerciseKeys.controlCheck,
      const ControlCheckAnswers(
        control: ControlLevel.inControl,
        reason: 'I can decide',
      ).toJson(),
    );

    expect(find.text('2/2 done'), findsOneWidget);
    expect(find.text('Whether it is in your control'), findsOneWidget);
    expect(find.text('Why you think so'), findsOneWidget);
    expect(
      find.text('What could help you let go of the part you cannot control'),
      findsNothing,
    );
  });

  // TD-049
  testWidgets('every applicable part is listed in order', (tester) async {
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());

    final lines = [
      top(tester, 'Clues that make it feel true'),
      top(tester, 'Clues that disprove it'),
      top(tester, 'A realistic thought'),
    ];
    expect(lines, [...lines]..sort());
  });

  // TD-050, TD-051, TD-053
  testWidgets('filled and missing parts differ in icon shape and colour', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());

    final primary = buildAppTheme().colorScheme.primary;
    final filled = tester
        .widgetList<Icon>(find.byIcon(Icons.check_circle))
        .toList();
    final missing = tester
        .widgetList<Icon>(find.byIcon(Icons.check_circle_outline))
        .toList();
    expect(filled, hasLength(2));
    expect(missing, hasLength(1));
    expect(filled.every((i) => i.color == primary), isTrue);
    expect(missing.single.color, isNot(primary));
    expect(missing.single.color, isNotNull);
  });

  // TD-054, TD-055, TD-056
  testWidgets('cards and part lines are announced, and a card is a button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());

    expect(find.bySemanticsLabel('Detective, 2 of 3 done'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Clues that make it feel true, missing'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Clues that disprove it, filled'),
      findsOneWidget,
    );
    for (final card in tester.widgetList(find.byType(ThoughtExerciseCard))) {
      final finder = find.byWidget(card);
      expect(tester.getSemantics(finder).flagsCollection.isButton, isTrue);
      expect(tester.getSize(finder).height, greaterThanOrEqualTo(48));
    }
    handle.dispose();
  });

  // TD-047
  testWidgets('a record saved with nothing filled reads 0/3 done', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, const DetectiveAnswers().toJson());

    expect(find.text('0/3 done'), findsOneWidget);
    expect(find.text('Clues that make it feel true'), findsOneWidget);
    expect(notYetHeader(total - 1), findsOneWidget);
  });

  // TD-060, TD-061
  testWidgets('a save moves an exercise up and keeps the section open', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await tester.tap(notYetHeader(total));
    await app.settle();
    expect(find.text('Detective'), findsOneWidget);
    expect(find.byType(ThoughtExerciseCard), findsNothing);

    await save(app, ExerciseKeys.detective, partlyDetective.toJson());
    expect(find.text('2/3 done'), findsOneWidget);
    expect(find.byType(NotYetAttemptedRow), findsNWidgets(total - 1));
    expect(notYetHeader(total - 1), findsOneWidget);

    await save(
      app,
      ExerciseKeys.detective,
      const DetectiveAnswers(
        trueClues: ['a'],
        disproveClues: ['b'],
        statement: 'c',
      ).toJson(),
    );
    expect(find.text('3/3 done'), findsOneWidget);
    expect(find.text('2/3 done'), findsNothing);
  });

  // TD-057, TD-058, TD-059
  testWidgets('tapping a card opens View, Back and Delete return to detail', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());

    await tester.tap(find.byType(ThoughtExerciseCard));
    await app.settle();
    expect(find.text('Sam texted me'), findsOneWidget);
    expect(find.text('Some people like me'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    app.router.pop();
    await app.settle();
    expect(find.byType(ThoughtExerciseCard), findsOneWidget);

    await tester.tap(find.byType(ThoughtExerciseCard));
    await app.settle();
    await tester.tap(find.byTooltip('Delete Detective'));
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(find.byType(ThoughtExerciseCard), findsNothing);
    expect(notYetHeader(total), findsOneWidget);
  });
}
