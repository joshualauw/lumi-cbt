import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/screens/detective_form_screen.dart';
import 'package:lumi_cbt/features/exercises/screens/detective_screen.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:lumi_cbt/features/exercises/widgets/thought_exercises/not_yet_attempted_row.dart';
import 'package:lumi_cbt/features/exercises/widgets/thought_exercises/thought_exercise_card.dart';
import 'package:lumi_cbt/features/thoughts/screens/edit_thought_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:lumi_cbt/features/thoughts/widgets/belief_rating_card.dart';
import 'package:lumi_cbt/features/thoughts/widgets/rating_history_sheet.dart';
import 'package:lumi_cbt/features/thoughts/widgets/thought_quote_card.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:lumi_cbt/shared/edit_action.dart';
import 'package:lumi_cbt/features/thoughts/widgets/belief_gauge.dart';
import 'package:lumi_cbt/theme/belief_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

int _ms(int day, int hour, int minute) =>
    DateTime(2026, 12, day, hour, minute).millisecondsSinceEpoch;

void main() {
  late int id;

  /// Opens a thought's detail on top of the list. The thought was saved and
  /// rated 7 on 6 December and, with [rescored], rated 4 on the 8th.
  Future<ThoughtsTestApp> openDetail(
    WidgetTester tester, {
    bool rescored = true,
  }) async {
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
          now: _ms(6, 21, 5),
        );
        if (rescored) {
          await dao.addRating(thoughtId: id, value: 4, now: _ms(8, 18, 40));
        }
      },
    );
    app.router.push('/thoughts/$id');
    await app.settle();
    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    return app;
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  /// The arc color of the gauge on the card.
  Color arcColor(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(BeliefGauge),
        matching: find.byType(CustomPaint),
      ),
    );
    return (paint.painter! as BeliefGaugePainter).color;
  }

  // TD-001
  testWidgets(
    'a grey card shows the situation, thought and when it was saved',
    (tester) async {
      await openDetail(tester);

      final card = find.byType(ThoughtQuoteCard);
      expect(card, findsOneWidget);
      for (final text in [
        'At the party',
        'Nobody likes me',
        '06/12/2026 21:05',
      ]) {
        expect(
          find.descendant(of: card, matching: find.text(text)),
          findsOneWidget,
        );
      }
    },
  );

  // TD-017
  testWidgets('the ring on the card holds the latest rating', (tester) async {
    await openDetail(tester);

    final card = find.byType(BeliefRatingCard);
    expect(card, findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('4')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('7')), findsNothing);
    expect(find.textContaining('/10', findRichText: true), findsNothing);
  });

  // TD-019
  testWidgets('the page does not list every rating', (tester) async {
    await openDetail(tester);

    expect(find.text('Belief ratings'), findsNothing);
    expect(find.text('08/12/2026 18:40'), findsNothing);
    expect(find.text('7'), findsNothing);
  });

  // TD-019
  testWidgets('a thought with only its capture rating shows it on the card', (
    tester,
  ) async {
    await openDetail(tester, rescored: false);

    expect(
      find.descendant(
        of: find.byType(BeliefRatingCard),
        matching: find.text('7'),
      ),
      findsOneWidget,
    );
  });

  // TD-026
  testWidgets('View history opens the history sheet', (tester) async {
    final app = await openDetail(tester);

    await tester.tap(find.text('View history'));
    await app.settle();

    expect(find.byType(RatingHistorySheet), findsOneWidget);
    expect(find.text('Belief rating history'), findsOneWidget);
    expect(find.byType(ThoughtDetailScreen), findsOneWidget);

    await tester.tapAt(const Offset(500, 20));
    await app.settle();
    expect(find.byType(RatingHistorySheet), findsNothing);
    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
  });

  // TD-005
  testWidgets('Back shows the Thoughts list', (tester) async {
    final app = await openDetail(tester);

    await tester.binding.handlePopRoute();
    await app.settle();

    expect(location(app), '/thoughts');
    expect(find.byType(ThoughtsScreen), findsOneWidget);
  });

  // TD-006
  testWidgets('a missing thought closes the detail', (tester) async {
    final app = await ThoughtsTestApp.pump(tester);

    app.router.push('/thoughts/999');
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
  });

  // TD-007
  testWidgets('the pencil sits left of the trash at the top right', (
    tester,
  ) async {
    await openDetail(tester);

    Finder inBar(IconData icon) =>
        find.descendant(of: find.byType(AppBar), matching: find.byIcon(icon));
    expect(inBar(editIcon), findsOneWidget);
    expect(inBar(deleteIcon), findsOneWidget);
    final bar = tester.getRect(find.byType(AppBar));
    final pencil = tester.getCenter(inBar(editIcon)).dx;
    final trash = tester.getCenter(inBar(deleteIcon)).dx;
    expect(pencil, greaterThan(bar.center.dx));
    expect(pencil, lessThan(trash));
  });

  // TD-008, TD-009
  testWidgets('Edit opens the form and saving returns to the detail', (
    tester,
  ) async {
    final app = await openDetail(tester);

    await tester.tap(find.byIcon(editIcon));
    await app.settle();
    expect(find.byType(EditThoughtScreen), findsOneWidget);
    expect(find.text('Nobody likes me'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Anxious thought'),
      'They will leave',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ThoughtQuoteCard),
        matching: find.text('They will leave'),
      ),
      findsOneWidget,
    );
  });

  // TD-009
  testWidgets('leaving the edit form returns to the detail', (tester) async {
    final app = await openDetail(tester);
    await tester.tap(find.byIcon(editIcon));
    await app.settle();

    await tester.tap(find.byType(BackButton));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
  });

  // TD-010
  testWidgets('a confirmed delete shows the list without the thought', (
    tester,
  ) async {
    final app = await openDetail(tester);

    await tester.tap(find.byIcon(deleteIcon));
    await app.settle();
    expect(find.text('Delete this thought?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(await app.thoughts(), isEmpty);
    expect(location(app), '/thoughts');
    expect(find.text('Nobody likes me'), findsNothing);
  });

  // TD-011
  testWidgets('a cancelled delete keeps the detail', (tester) async {
    final app = await openDetail(tester);

    await tester.tap(find.byIcon(deleteIcon));
    await app.settle();
    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(await app.thoughts(), hasLength(1));
  });

  // TD-012
  testWidgets('deleting from an edit form opened here lands on the list', (
    tester,
  ) async {
    final app = await openDetail(tester);
    await tester.tap(find.byIcon(editIcon));
    await app.settle();

    await tester.tap(find.byIcon(deleteIcon));
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(await app.thoughts(), isEmpty);
    expect(find.byType(EditThoughtScreen), findsNothing);
    expect(find.byType(ThoughtDetailScreen), findsNothing);
    expect(location(app), '/thoughts');
  });

  // TD-034, TD-024
  testWidgets('a rescore saved here stays on the detail with the new rating', (
    tester,
  ) async {
    final app = await openDetail(tester, rescored: false);
    expect(arcColor(tester), beliefMediumRingColor);

    await tester.tap(find.widgetWithText(FilledButton, 'Rescore'));
    await app.settle();
    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BeliefRatingCard),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(arcColor(tester), beliefLowRingColor);
    expect(find.text('Comfortable'), findsOneWidget);

    await tester.tap(find.text('View history'));
    await app.settle();
    expect(
      tester
          .getTopLeft(
            find.descendant(
              of: find.byType(RatingHistorySheet),
              matching: find.text('1'),
            ),
          )
          .dy,
      lessThan(
        tester
            .getTopLeft(
              find.descendant(
                of: find.byType(RatingHistorySheet),
                matching: find.text('7'),
              ),
            )
            .dy,
      ),
    );
  });

  group('the Exercises section', () {
    Future<void> saveDetective(
      ThoughtsTestApp app,
      DetectiveAnswers answers,
    ) async {
      await app.tester.runAsync(
        () => app.db.exerciseRecordsDao.saveRecord(
          thoughtId: id,
          exercise: ExerciseKeys.detective,
          answers: answers.toJson(),
        ),
      );
      await app.settle();
    }

    const saved = DetectiveAnswers(
      trueClues: ['I blanked last time'],
      statement: 'Some people like me',
    );

    // TD-040
    testWidgets('it sits below the belief rating card', (tester) async {
      final app = await openDetail(tester);
      await saveDetective(app, saved);

      expect(
        tester.getTopLeft(find.text('Exercises')).dy,
        greaterThan(tester.getBottomLeft(find.byType(BeliefRatingCard)).dy),
      );
      expect(find.byType(ThoughtExerciseCard), findsOneWidget);
      expect(
        tester.getTopLeft(find.textContaining('Not yet attempted (')).dy,
        greaterThan(tester.getBottomLeft(find.byType(ThoughtExerciseCard)).dy),
      );
    });

    // TD-043, TD-069
    testWidgets('a thought with no record shows only the collapsed Not yet '
        'attempted section', (tester) async {
      await openDetail(tester);

      expect(find.text('Exercises'), findsNothing);
      expect(find.byType(ThoughtExerciseCard), findsNothing);
      expect(
        find.text('Not yet attempted (${exerciseCatalog.length})'),
        findsOneWidget,
      );
      expect(find.byType(NotYetAttemptedRow), findsNothing);
    });

    // TD-080, TD-081
    testWidgets('a row opens its form empty, and Back returns', (tester) async {
      final app = await openDetail(tester);
      await tester.tap(
        find.text('Not yet attempted (${exerciseCatalog.length})'),
      );
      await app.settle();

      await tester.tap(find.widgetWithText(NotYetAttemptedRow, 'Detective'));
      await app.settle();

      expect(find.byType(DetectiveFormScreen), findsOneWidget);
      expect(find.text('Some people like me'), findsNothing);

      await tester.binding.handlePopRoute();
      await app.settle();

      expect(find.byType(ThoughtDetailScreen), findsOneWidget);
      expect(location(app), '/thoughts/$id');
    });

    // TD-057, TD-058
    testWidgets('a card opens the exercise with the saved answers, and Back '
        'returns', (tester) async {
      final app = await openDetail(tester);
      await saveDetective(app, saved);

      await tester.tap(find.widgetWithText(ThoughtExerciseCard, 'Detective'));
      await app.settle();

      expect(find.byType(DetectiveScreen), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Some people like me'), findsOneWidget);
      expect(find.text('I blanked last time'), findsWidgets);

      await tester.binding.handlePopRoute();
      await app.settle();

      expect(find.byType(ThoughtDetailScreen), findsOneWidget);
      expect(location(app), '/thoughts/$id');
    });

    // TD-059
    testWidgets('deleting the record from the form returns to a not yet '
        'attempted row', (tester) async {
      final app = await openDetail(tester);
      await saveDetective(app, saved);
      await tester.tap(find.widgetWithText(ThoughtExerciseCard, 'Detective'));
      await app.settle();

      await tester.tap(find.byTooltip('Delete Detective'));
      await app.settle();
      await tester.tap(find.text('Delete'));
      await app.settle();

      expect(find.byType(ThoughtDetailScreen), findsOneWidget);
      expect(find.byType(ThoughtExerciseCard), findsNothing);
      expect(find.text('Exercises'), findsNothing);
      await tester.tap(
        find.text('Not yet attempted (${exerciseCatalog.length})'),
      );
      await app.settle();
      expect(
        find.widgetWithText(NotYetAttemptedRow, 'Detective'),
        findsOneWidget,
      );
    });
  });
}
