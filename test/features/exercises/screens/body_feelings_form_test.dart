import 'package:flutter_test/flutter_test.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/body_feelings_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/shared/choice_boxes.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _formPath = '/exercises/body-feelings/thought';
const _allPlaces = [
  'Head',
  'Throat',
  'Chest',
  'Stomach',
  'Hands',
  'Legs',
  'All over',
];

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openForm(
    WidgetTester tester, {
    BodyFeelingsAnswers? saved,
  }) async {
    tester.view.physicalSize = const Size(400, 2400);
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
    app.router.go('$_formPath/$thoughtId/edit');
    await app.settle();
    return app;
  }

  Future<BodyFeelingsAnswers?> stored(ThoughtsTestApp app) async {
    final json = await app.tester.runAsync(
      () => app.db.exerciseRecordsDao
          .watchRecord(thoughtId, ExerciseKeys.bodyFeelings)
          .first,
    );
    return json == null ? null : BodyFeelingsAnswers.fromJson(json);
  }

  Future<int> recordCount(ThoughtsTestApp app) async {
    final rows = await app.tester.runAsync(
      () => app.db.select(app.db.exerciseRecords).get(),
    );
    return rows!.length;
  }

  Finder placePill(String label) => find.widgetWithText(FilterChip, label);

  Finder textField(String lead) => find.widgetWithText(TextField, lead);

  bool isSelected(WidgetTester tester, String label) =>
      tester.widget<FilterChip>(placePill(label)).selected;

  Future<void> tapPlace(WidgetTester tester, String label) async {
    await tester.ensureVisible(placePill(label));
    await tester.tap(placePill(label));
    await tester.pump();
  }

  Future<void> typeIn(WidgetTester tester, String lead, String text) async {
    await tester.ensureVisible(textField(lead));
    await tester.enterText(textField(lead), text);
    await tester.pump();
  }

  Future<void> tapSave(ThoughtsTestApp app) async {
    await app.tester.ensureVisible(find.text('Save'));
    await app.tester.tap(find.text('Save'));
    await app.settle();
  }

  // BF-001
  testWidgets('the form shows the thought, the places and the strength', (
    tester,
  ) async {
    await openForm(tester);

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text('Where do you feel it?'), findsOneWidget);
    for (final label in _allPlaces) {
      expect(placePill(label), findsOneWidget);
      expect(isSelected(tester, label), isFalse);
    }
    expect(find.text('How strong is it?'), findsOneWidget);
    for (final strength in BodyStrength.values) {
      expect(find.text(strength.label), findsOneWidget);
    }
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Nothing I can notice'), findsNothing);
    expect(find.text('Anything else?'), findsNothing);
  });

  // BF-002
  testWidgets('the thought text is not in an editable field', (tester) async {
    await openForm(tester);
    await tapPlace(tester, 'Head');

    for (final text in ['Before the exam', 'I will fail']) {
      expect(
        find.descendant(of: find.byType(TextField), matching: find.text(text)),
        findsNothing,
      );
    }
  });

  // BF-003, BF-004
  testWidgets('several places can be chosen and unchosen', (tester) async {
    await openForm(tester);

    await tapPlace(tester, 'Head');
    await tapPlace(tester, 'Chest');
    expect(isSelected(tester, 'Head'), isTrue);
    expect(isSelected(tester, 'Chest'), isTrue);
    expect(isSelected(tester, 'Legs'), isFalse);

    await tapPlace(tester, 'Head');
    expect(isSelected(tester, 'Head'), isFalse);
    expect(isSelected(tester, 'Chest'), isTrue);
  });

  // BF-007, BF-012
  testWidgets('a chosen place gets a text field, which goes when unchosen', (
    tester,
  ) async {
    await openForm(tester);

    await tapPlace(tester, 'Chest');
    expect(textField('Chest feels'), findsOneWidget);

    await tapPlace(tester, 'Chest');
    expect(textField('Chest feels'), findsNothing);
  });

  testWidgets('fields follow the places row order, not the tap order', (
    tester,
  ) async {
    await openForm(tester);

    await tapPlace(tester, 'Legs');
    await tapPlace(tester, 'Head');

    expect(
      tester.getTopLeft(textField('Head feels')).dy,
      lessThan(tester.getTopLeft(textField('Legs feel')).dy),
    );
  });

  // BF-010
  testWidgets('plural places and All over read correctly', (tester) async {
    await openForm(tester);

    await tapPlace(tester, 'Hands');
    await tapPlace(tester, 'All over');

    expect(textField('Hands feel'), findsOneWidget);
    expect(textField('All over, it feels'), findsOneWidget);
  });

  // BF-013
  testWidgets('a place with no text can be saved', (tester) async {
    final app = await openForm(tester);
    await tapPlace(tester, 'Throat');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.places.single.place, BodyPlace.throat);
    expect(saved.places.single.text, isEmpty);
  });

  // BF-036
  testWidgets('typed text is saved with its place, trimmed', (tester) async {
    final app = await openForm(tester);
    await tapPlace(tester, 'Head');
    await typeIn(tester, 'Head feels', '  Tight and a bit numb ');

    await tapSave(app);

    expect((await stored(app))!.places.single.text, 'Tight and a bit numb');
  });

  // BF-037
  testWidgets('each place keeps its own text', (tester) async {
    final app = await openForm(tester);
    await tapPlace(tester, 'Head');
    await tapPlace(tester, 'Chest');
    await typeIn(tester, 'Head feels', 'shaky');
    await typeIn(tester, 'Chest feels', 'numb');

    expect(find.text('shaky'), findsOneWidget);
    expect(find.text('numb'), findsOneWidget);
    await tapSave(app);

    final saved = (await stored(app))!;
    expect(saved.places.map((p) => p.place), [BodyPlace.head, BodyPlace.chest]);
    expect(saved.places.map((p) => p.text), ['shaky', 'numb']);
  });

  // BF-038
  testWidgets('a text of only spaces is saved as empty', (tester) async {
    final app = await openForm(tester);
    await tapPlace(tester, 'Head');
    await typeIn(tester, 'Head feels', '    ');

    await tapSave(app);

    expect((await stored(app))!.places.single.text, isEmpty);
  });

  // BF-014
  testWidgets('text of an unchosen place is not saved, but comes back when it '
      'is chosen again', (tester) async {
    final app = await openForm(tester);
    await tapPlace(tester, 'Head');
    await tapPlace(tester, 'Chest');
    await typeIn(tester, 'Head feels', 'numb');
    await typeIn(tester, 'Chest feels', 'tight');

    await tapPlace(tester, 'Head');
    expect(textField('Head feels'), findsNothing);
    await tapPlace(tester, 'Head');
    expect(find.text('numb'), findsOneWidget);

    await tapPlace(tester, 'Head');
    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.places.map((p) => p.place), [BodyPlace.chest]);
    expect(saved.places.single.text, 'tight');
  });

  // BF-039
  testWidgets('a place field is read by its label', (tester) async {
    final handle = tester.ensureSemantics();
    await openForm(tester);
    await tapPlace(tester, 'Hands');

    expect(find.bySemanticsLabel('Hands feel'), findsOneWidget);
    handle.dispose();
  });

  // BF-016, BF-017
  testWidgets('strength starts unset and is optional', (tester) async {
    final app = await openForm(tester);
    await tapPlace(tester, 'Head');

    final primary = buildAppTheme().colorScheme.primary;
    for (final strength in BodyStrength.values) {
      expect(
        tester.widget<Text>(find.text(strength.label)).style!.color,
        isNot(primary),
      );
    }
    expect(find.byType(ChoiceBoxes<BodyStrength>), findsOneWidget);

    await tapSave(app);

    expect((await stored(app))!.strength, isNull);
  });

  testWidgets('a chosen strength is saved', (tester) async {
    final app = await openForm(tester);
    await tapPlace(tester, 'Head');
    await tester.ensureVisible(find.text('Strong'));
    await tester.tap(find.text('Strong'));
    await tester.pump();

    await tapSave(app);

    expect((await stored(app))!.strength, BodyStrength.strong);
  });

  // BF-040
  testWidgets('saving an empty form creates a Body feelings with no places', (
    tester,
  ) async {
    final app = await openForm(tester);

    await tapSave(app);

    final saved = await stored(app);
    expect(saved, isNotNull);
    expect(saved!.places, isEmpty);
    expect(saved.strength, isNull);
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '$_formPath/$thoughtId',
    );
    expect(find.text('None chosen yet'), findsOneWidget);
    expect(find.text('Not chosen yet'), findsOneWidget);
  });

  // BF-041
  testWidgets('a strength without a place is saved', (tester) async {
    final app = await openForm(tester);
    await tester.ensureVisible(find.text('Strong'));
    await tester.tap(find.text('Strong'));
    await tester.pump();

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.places, isEmpty);
    expect(saved.strength, BodyStrength.strong);
  });

  // BF-021
  testWidgets('a place alone is enough to save', (tester) async {
    final app = await openForm(tester);
    await tapPlace(tester, 'Stomach');

    await tapSave(app);

    expect((await stored(app))!.places.single.place, BodyPlace.stomach);
  });

  // BF-023
  testWidgets('the first save gives the thought a Body feelings', (
    tester,
  ) async {
    final app = await openForm(tester);
    expect(await stored(app), isNull);
    await tapPlace(tester, 'Head');

    await tapSave(app);

    expect(await stored(app), isNotNull);
    expect(await recordCount(app), 1);
  });

  // BF-024
  testWidgets('reopening shows places, the text of each and the strength', (
    tester,
  ) async {
    await openForm(
      tester,
      saved: const BodyFeelingsAnswers(
        places: [
          PlaceText(BodyPlace.head, 'Tight and numb'),
          PlaceText(BodyPlace.hands, 'Shaky'),
        ],
        strength: BodyStrength.medium,
      ),
    );

    expect(isSelected(tester, 'Head'), isTrue);
    expect(isSelected(tester, 'Hands'), isTrue);
    expect(isSelected(tester, 'Chest'), isFalse);
    expect(find.text('Tight and numb'), findsOneWidget);
    expect(find.text('Shaky'), findsOneWidget);
    final primary = Theme.of(tester.element(find.text('Medium')))
        .colorScheme
        .primary;
    expect(tester.widget<Text>(find.text('Medium')).style!.color, primary);
  });

  // BF-025
  testWidgets('saving again changes the same record', (tester) async {
    final app = await openForm(
      tester,
      saved: const BodyFeelingsAnswers(
        places: [PlaceText(BodyPlace.head, 'before')],
      ),
    );
    await tapPlace(tester, 'Chest');
    await typeIn(tester, 'Chest feels', 'tight');
    await typeIn(tester, 'Head feels', 'after');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.places.map((p) => p.place), [
      BodyPlace.head,
      BodyPlace.chest,
    ]);
    expect(saved.places.map((p) => p.text), ['after', 'tight']);
    expect(await recordCount(app), 1);
  });

  // BF-026
  testWidgets('leaving after changes keeps the saved Body feelings', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const BodyFeelingsAnswers(
        places: [PlaceText(BodyPlace.head, 'numb')],
      ),
    );
    await tapPlace(tester, 'Legs');
    await typeIn(tester, 'Head feels', 'something else');

    app.router.go('/thoughts/$thoughtId');
    await app.settle();

    final saved = await stored(app);
    expect(saved!.places.single.place, BodyPlace.head);
    expect(saved.places.single.text, 'numb');
  });

  // BF-027
  testWidgets('deleting the thought deletes its Body feelings', (tester) async {
    final app = await openForm(
      tester,
      saved: const BodyFeelingsAnswers(places: [PlaceText(BodyPlace.head)]),
    );

    await tester.runAsync(() => app.db.thoughtsDao.deleteThought(thoughtId));

    expect(await recordCount(app), 0);
  });

  // BF-049
  testWidgets(
    'first save from Not yet attempted opens view and Back returns to detail',
    (tester) async {
      final app = await openForm(tester);
      app.router.go('/thoughts/$thoughtId');
      await app.settle();
      await tester.tap(find.textContaining('Not yet attempted'));
      await app.settle();
      await tester.tap(find.text('Body feelings'));
      await app.settle();

      await tapPlace(tester, 'Head');
      await typeIn(tester, 'Head feels', 'Tight');
      await tapSave(app);

      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '$_formPath/$thoughtId',
      );
      expect(find.text('Head'), findsOneWidget);
      expect(find.text('Tight'), findsOneWidget);
      expect(find.text('Save'), findsNothing);

      app.router.pop();
      await app.settle();
      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/thoughts/$thoughtId',
      );
    },
  );

  // BF-050
  testWidgets('saving an edit from view returns to view with updated answer', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const BodyFeelingsAnswers(
        places: [PlaceText(BodyPlace.head, 'Old feeling')],
      ),
    );
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    await tester.tap(find.text('Body feelings'));
    await app.settle();
    await tester.tap(find.byTooltip('Edit Body feelings'));
    await app.settle();

    await typeIn(tester, 'Head feels', 'Updated feeling');
    await tapSave(app);

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '$_formPath/$thoughtId',
    );
    expect(find.text('Updated feeling'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });
}
