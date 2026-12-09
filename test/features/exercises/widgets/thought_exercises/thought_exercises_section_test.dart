import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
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

  // TD-043
  testWidgets('a thought with no exercise saved shows no section', (
    tester,
  ) async {
    await openDetail(tester);

    expect(find.text('Exercises'), findsNothing);
    expect(find.byType(ThoughtExerciseCard), findsNothing);
  });

  // TD-040, TD-041, TD-044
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
  });

  // TD-042
  testWidgets('cards come in the order the app lists exercises', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await save(app, ExerciseKeys.detective, partlyDetective.toJson());
    await save(
      app,
      ExerciseKeys.controlCheck,
      const ControlCheckAnswers(control: ControlLevel.partly).toJson(),
    );

    expect(top(tester, 'Control check'), lessThan(top(tester, 'Detective')));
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
    final card = find.byType(ThoughtExerciseCard);
    expect(tester.getSemantics(card).flagsCollection.isButton, isTrue);
    expect(tester.getSize(card).height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  // TD-060, TD-061
  testWidgets('the section follows saves made while the detail is open', (
    tester,
  ) async {
    final app = await openDetail(tester);
    expect(find.byType(ThoughtExerciseCard), findsNothing);

    await save(app, ExerciseKeys.detective, partlyDetective.toJson());
    expect(find.text('2/3 done'), findsOneWidget);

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
}
