import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/doneness_finders.dart';

import 'package:lumi_cbt/features/exercises/screens/exercise_pick_screen.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:lumi_cbt/features/thoughts/logic/thought_date.dart';
import 'package:lumi_cbt/features/thoughts/logic/thought_input.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

import '../../../helpers/priority_helpers.dart';

Finder _field(String label) => find.widgetWithText(TextField, label);

const _newButton = 'Create new thought';

void main() {
  /// Opens the picker, with one saved thought or none.
  Future<ThoughtsTestApp> pumpPicker(
    WidgetTester tester, {
    bool withThought = true,
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = await ThoughtsTestApp.pump(
      tester,
      seed: withThought
          ? (dao) async {
              await dao.createThought(
                priority: ThoughtPriority.medium,
                situation: 'Before the exam',
                anxiousThought: 'I will fail',
                rating: 7,
                now: 1000,
              );
            }
          : null,
    );
    app.router.go(detectiveExercise.pickRoute);
    await app.settle();
    return app;
  }

  Future<void> openForm(ThoughtsTestApp app) async {
    await app.tester.tap(find.text(_newButton));
    await app.settle();
  }

  /// Types the texts, moves the rating to 10 (unless [rate] is false), saves.
  Future<void> fillAndSave(
    ThoughtsTestApp app, {
    String situation = 'At the party',
    String thought = 'Nobody likes me',
    bool rate = true,
  }) async {
    final tester = app.tester;
    await tester.enterText(_field('Situation'), situation);
    await tester.enterText(_field('Anxious thought'), thought);
    await choosePriority(tester);
    if (rate) {
      await tester.ensureVisible(find.byType(Slider));
      await tester.drag(find.byType(Slider), const Offset(1000, 0));
      await tester.pump();
    }
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await app.settle();
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  // ET-008
  testWidgets('a Create new thought button sits below the dropdown', (
    tester,
  ) async {
    await pumpPicker(tester);

    expect(find.text(_newButton), findsOneWidget);
    final dropdownBottom = tester
        .getBottomLeft(find.byType(DropdownMenu<int>))
        .dy;
    expect(
      tester.getTopLeft(find.text(_newButton)).dy,
      greaterThan(dropdownBottom - 1),
    );
    // The form is not there until the button is used.
    expect(_field('Situation'), findsNothing);
  });

  // ET-009
  testWidgets('the form opens in place, with the dropdown and a Cancel', (
    tester,
  ) async {
    final app = await pumpPicker(tester);

    await openForm(app);

    expect(_field('Situation'), findsOneWidget);
    expect(_field('Anxious thought'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.byType(DropdownMenu<int>), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text(_newButton), findsNothing);
    expect(find.byType(ExercisePickScreen), findsOneWidget);
  });

  // TC-031
  testWidgets('the form has the date and time field, starting now', (
    tester,
  ) async {
    final app = await pumpPicker(tester);

    await openForm(app);

    final today = formatThoughtDate(DateTime.now().millisecondsSinceEpoch)
        .substring(0, 10);
    expect(find.text('When it happened'), findsOneWidget);
    expect(find.textContaining(today), findsOneWidget);
  });

  // TC-023, TC-030
  testWidgets('a thought saved here keeps when it happened apart from when it '
      'was saved', (tester) async {
    final app = await pumpPicker(tester);
    await openForm(app);

    await fillAndSave(app);

    final created = (await app.thoughts()).first;
    expect((created.createdAt - created.happenedAt).abs(), lessThan(60000));
    final ratings = await tester.runAsync(
      () => app.db.select(app.db.beliefRatings).get(),
    );
    expect(ratings!.map((r) => r.createdAt), contains(created.createdAt));
  });

  // ET-010
  testWidgets('Cancel hides the form, saves nothing and drops the typing', (
    tester,
  ) async {
    final app = await pumpPicker(tester);
    await openForm(app);
    await tester.enterText(_field('Situation'), 'half written');

    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(_field('Situation'), findsNothing);
    expect(find.text(_newButton), findsOneWidget);
    expect(await app.thoughts(), hasLength(1));

    await openForm(app);
    expect(find.text('half written'), findsNothing);
  });

  // ET-011, TC-023
  testWidgets('saving creates the thought and opens the exercise form', (
    tester,
  ) async {
    final app = await pumpPicker(tester);
    await openForm(app);

    await fillAndSave(app);

    final thoughts = await app.thoughts();
    expect(thoughts, hasLength(2));
    final created = thoughts.first;
    expect(created.situation, 'At the party');
    expect(created.anxiousThought, 'Nobody likes me');
    expect(created.currentRating, 10);
    expect(await app.ratingCount(), 2);
    expect(location(app), detectiveExercise.formRoute(created.id));

    // It is in the Thoughts list too.
    app.router.go('/thoughts');
    await app.settle();
    expect(find.text('Nobody likes me'), findsOneWidget);
  });

  // ET-012, TC-024
  group('the capture rules apply', () {
    testWidgets('a missing situation shows its error and saves nothing', (
      tester,
    ) async {
      final app = await pumpPicker(tester);
      await openForm(app);

      await fillAndSave(app, situation: '   ');

      expect(find.text(situationRequiredMessage), findsOneWidget);
      expect(await app.thoughts(), hasLength(1));
      expect(location(app), detectiveExercise.pickRoute);
    });

    testWidgets('a missing anxious thought shows its error', (tester) async {
      final app = await pumpPicker(tester);
      await openForm(app);

      await fillAndSave(app, thought: '');

      expect(find.text(anxiousThoughtRequiredMessage), findsOneWidget);
      expect(await app.thoughts(), hasLength(1));
    });

    testWidgets('no rating chosen shows its error and saves nothing', (
      tester,
    ) async {
      final app = await pumpPicker(tester);
      await openForm(app);

      await fillAndSave(app, rate: false);

      expect(find.text(ratingRequiredMessage), findsOneWidget);
      expect(await app.thoughts(), hasLength(1));
      expect(location(app), detectiveExercise.pickRoute);
    });
  });

  // ET-013
  testWidgets('back from the form shows the picker with the new thought', (
    tester,
  ) async {
    final app = await pumpPicker(tester);
    await openForm(app);
    await fillAndSave(app);

    await tester.binding.handlePopRoute();
    await app.settle();

    expect(location(app), detectiveExercise.pickRoute);
    expect(_field('Situation'), findsNothing);
    expect(find.text(_newButton), findsOneWidget);
    await tester.tap(find.byType(DropdownMenu<int>));
    await app.settle();
    expect(find.text('Nobody likes me'), findsOneWidget);
    expect(anyDonenessLabel, findsNothing);
  });

  group('with no saved thoughts', () {
    // ET-014
    testWidgets('the form is open, with no dropdown and no Cancel', (
      tester,
    ) async {
      await pumpPicker(tester, withThought: false);

      expect(_field('Situation'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
      expect(find.byType(DropdownMenu<int>), findsNothing);
      expect(find.text('Cancel'), findsNothing);
      expect(find.text(_newButton), findsNothing);
    });

    // ET-015
    testWidgets('after the first thought the dropdown lists it', (
      tester,
    ) async {
      final app = await pumpPicker(tester, withThought: false);

      await fillAndSave(app);
      expect(location(app), startsWith('/exercises/detective/thought/'));
      await tester.binding.handlePopRoute();
      await app.settle();

      expect(find.byType(DropdownMenu<int>), findsOneWidget);
      expect(_field('Situation'), findsNothing);
      await tester.tap(find.byType(DropdownMenu<int>));
      await app.settle();
      expect(find.text('Nobody likes me'), findsOneWidget);
    });
  });

  // TC-040
  testWidgets('the new-thought form asks for a priority and requires it', (
    tester,
  ) async {
    final app = await pumpPicker(tester, withThought: false);

    expect(
      find.text('How much attention does this thought deserve?'),
      findsOneWidget,
    );

    await tester.enterText(_field('Situation'), 'At the party');
    await tester.enterText(_field('Anxious thought'), 'Nobody likes me');
    await tester.ensureVisible(find.byType(Slider));
    await tester.drag(find.byType(Slider), const Offset(1000, 0));
    await tester.pump();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await app.settle();

    expect(find.text('Choose a priority'), findsOneWidget);
    expect(await app.thoughts(), isEmpty);

    await choosePriority(tester, 'Low');
    await tester.tap(find.text('Save'));
    await app.settle();

    expect((await app.thoughts()).single.priority, ThoughtPriority.low);
  });
}
