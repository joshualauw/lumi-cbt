import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/screens/exercise_pick_screen.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

const _thoughts = [
  ('Before the exam', 'I will fail'),
  ('At the party', 'Nobody likes me'),
  ('At work', 'I will be fired'),
];

void main() {
  late List<int> ids;

  Future<void> saveExercise(ThoughtsTestApp app, int thoughtId) async {
    await app.tester.runAsync(
      () => app.db.exerciseRecordsDao.saveRecord(
        thoughtId: thoughtId,
        exercise: detectiveExercise.key,
        answers: const DetectiveAnswers(statement: 'x').toJson(),
      ),
    );
  }

  Future<ThoughtsTestApp> pumpPicker(
    WidgetTester tester, {
    int count = 2,
    Set<int> doneIndexes = const {},
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    ids = [];
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        for (var i = 0; i < count; i++) {
          ids.add(
            await dao.createThought(
              priority: ThoughtPriority.medium,
              situation: _thoughts[i].$1,
              anxiousThought: _thoughts[i].$2,
              rating: 5,
              now: 1000 * (i + 1),
            ),
          );
        }
      },
    );
    for (final i in doneIndexes) {
      await saveExercise(app, ids[i]);
    }
    app.router.go(detectiveExercise.pickRoute);
    await app.settle();
    return app;
  }

  Future<void> openDropdown(ThoughtsTestApp app) async {
    await app.tester.tap(find.byType(DropdownMenu<int>));
    await app.settle();
  }

  /// Top edge of an option, to compare their order on screen.
  double top(WidgetTester tester, String thought) =>
      tester.getTopLeft(find.text(thought)).dy;

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  testWidgets('the title is the exercise name', (tester) async {
    await pumpPicker(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(detectiveExercise.name),
      ),
      findsOneWidget,
    );
    expect(find.text('Which thought do you want to work on?'), findsOneWidget);
  });

  // ET-001
  testWidgets('each option shows the situation and the anxious thought', (
    tester,
  ) async {
    final app = await pumpPicker(tester);

    await openDropdown(app);

    for (final (situation, thought) in _thoughts.take(2)) {
      expect(find.text(situation), findsOneWidget);
      expect(find.text(thought), findsOneWidget);
    }
  });

  // ET-001
  testWidgets('a long thought is shortened in its option', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final long = List.filled(60, 'worry').join(' ');
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        await dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 'situation',
          anxiousThought: long,
          rating: 5,
        );
      },
    );
    app.router.go(detectiveExercise.pickRoute);
    await app.settle();

    await openDropdown(app);

    final text = tester.widget<Text>(find.text(long));
    expect(text.maxLines, 2);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  // ET-002
  testWidgets('a done thought shows the word Done and not the exercise name', (
    tester,
  ) async {
    final app = await pumpPicker(tester, doneIndexes: {0});

    await openDropdown(app);

    expect(find.text(doneMark), findsOneWidget);
    expect(find.text('Detective done'), findsNothing);
    expect(find.textContaining('Detective done'), findsNothing);
  });

  // ET-004
  testWidgets('thoughts not done are listed newest first', (tester) async {
    final app = await pumpPicker(tester);

    await openDropdown(app);

    expect(
      top(tester, 'Nobody likes me'),
      lessThan(top(tester, 'I will fail')),
    );
  });

  // ET-005
  testWidgets('a newer done thought is listed below an older one not done', (
    tester,
  ) async {
    // The newer thought (index 1) is done; the older one is not.
    final app = await pumpPicker(tester, doneIndexes: {1});

    await openDropdown(app);

    expect(
      top(tester, 'I will fail'),
      lessThan(top(tester, 'Nobody likes me')),
    );
  });

  // ET-006
  testWidgets('done thoughts are newest first, below every thought not done', (
    tester,
  ) async {
    // Oldest not done; the two newer ones done.
    final app = await pumpPicker(tester, count: 3, doneIndexes: {1, 2});

    await openDropdown(app);

    final notDone = top(tester, 'I will fail');
    final doneOlder = top(tester, 'Nobody likes me');
    final doneNewer = top(tester, 'I will be fired');
    expect(notDone, lessThan(doneNewer));
    expect(doneNewer, lessThan(doneOlder));
  });

  // ET-004, ET-006, ET-016
  testWidgets('the order follows when the thoughts happened, in each group', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late List<int> saved;
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        saved = [];
        // Each pair: the thought saved FIRST happened LATER.
        for (final (label, happenedAt, now) in [
          ('Not done, happened late', 4000, 1000),
          ('Not done, happened early', 2000, 2000),
          ('Done, happened late', 3000, 3000),
          ('Done, happened early', 1000, 4000),
        ]) {
          saved.add(
            await dao.createThought(
              priority: ThoughtPriority.medium,
              situation: 's',
              anxiousThought: label,
              rating: 5,
              happenedAt: happenedAt,
              now: now,
            ),
          );
        }
      },
    );
    await saveExercise(app, saved[2]);
    await saveExercise(app, saved[3]);
    app.router.go(detectiveExercise.pickRoute);
    await app.settle();

    await openDropdown(app);

    final order = [
      top(tester, 'Not done, happened late'),
      top(tester, 'Not done, happened early'),
      top(tester, 'Done, happened late'),
      top(tester, 'Done, happened early'),
    ];
    expect(order, [...order]..sort());
  });

  // ET-007
  testWidgets('a thought moves down once its exercise is saved', (
    tester,
  ) async {
    final app = await pumpPicker(tester);
    await openDropdown(app);
    expect(
      top(tester, 'Nobody likes me'),
      lessThan(top(tester, 'I will fail')),
    );
    // Close the menu again by choosing nothing: tap outside it.
    await tester.tapAt(const Offset(5, 5));
    await app.settle();

    await saveExercise(app, ids[1]);
    await app.settle();
    await openDropdown(app);

    expect(
      top(tester, 'I will fail'),
      lessThan(top(tester, 'Nobody likes me')),
    );
  });

  // ET-003
  testWidgets('choosing a thought opens the exercise form, again and again', (
    tester,
  ) async {
    final app = await pumpPicker(tester);

    for (var round = 0; round < 2; round++) {
      await openDropdown(app);
      await tester.tap(find.text('I will fail'));
      await app.settle();
      expect(location(app), detectiveExercise.formRoute(ids[0]));

      await tester.binding.handlePopRoute();
      await app.settle();
      expect(location(app), detectiveExercise.pickRoute);
    }
  });
}
