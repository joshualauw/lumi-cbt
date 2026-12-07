import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/screens/detective_pick_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  late int firstId;
  late int secondId;

  Future<ThoughtsTestApp> openPicker(
    WidgetTester tester, {
    bool firstHasDetective = false,
  }) async {
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        firstId = await dao.createThought(
          situation: 'Before the exam',
          anxiousThought: 'I will fail',
          rating: 7,
          now: 1000,
        );
        secondId = await dao.createThought(
          situation: 'At the party',
          anxiousThought: 'Nobody likes me',
          rating: 6,
          now: 2000,
        );
      },
    );
    if (firstHasDetective) {
      await tester.runAsync(
        () => app.db.exerciseRecordsDao.saveRecord(
          thoughtId: firstId,
          exercise: ExerciseKeys.detective,
          answers: const DetectiveAnswers(statement: 'x').toJson(),
        ),
      );
    }
    app.router.go('/exercises/detective/pick');
    await app.settle();
    await tester.tap(find.byType(DropdownMenu<int>));
    await app.settle();
    return app;
  }

  // DE-001
  testWidgets('the later thought is listed above the earlier one', (
    tester,
  ) async {
    await openPicker(tester);

    final later = tester.getTopLeft(find.text('Nobody likes me').last);
    final earlier = tester.getTopLeft(find.text('I will fail').last);
    expect(later.dy, lessThan(earlier.dy));
  });

  // DE-002
  testWidgets('each option shows the situation and the anxious thought', (
    tester,
  ) async {
    await openPicker(tester);

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text('At the party'), findsOneWidget);
    expect(find.text('Nobody likes me'), findsOneWidget);
  });

  // DE-003
  testWidgets('a thought that has a Detective is marked, the other is not', (
    tester,
  ) async {
    await openPicker(tester, firstHasDetective: true);

    expect(find.text(detectiveDoneMark), findsOneWidget);
    final mark = tester.getTopLeft(find.text(detectiveDoneMark));
    final done = tester.getTopLeft(find.text('I will fail'));
    final other = tester.getTopLeft(find.text('Nobody likes me'));
    // The mark sits inside the first thought's option, below it.
    expect((mark.dy - done.dy).abs(), lessThan((mark.dy - other.dy).abs()));
  });

  // DE-004
  testWidgets("choosing a thought opens that thought's form", (tester) async {
    final app = await openPicker(tester);

    await tester.tap(find.text('I will fail'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/detective/thought/$firstId',
    );
    expect(secondId, isNot(firstId));
  });
}
