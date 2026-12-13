import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exposures/screens/exercise_comparison_screen.dart';
import 'package:lumi_cbt/features/exposures/screens/exposure_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

void main() {
  // EC-004
  testWidgets('Exposure detail shows empty message when no exercises attempted', (
    tester,
  ) async {
    late Exposure exposure;
    final app = await DiaryTestApp.pump(
      tester,
      seedDb: (db) async {
        final t = await db.thoughtsDao.createThought(
          priority: ThoughtPriority.medium,
          situation: 'Stand-up',
          anxiousThought: 'I will freeze',
          rating: 7,
          now: 1000,
        );
        await db.exposuresDao.saveExposure(
          thoughtId: t,
          day: '2026-12-08',
          score: 8,
          note: 'Went fine',
          now: 2000,
        );
        exposure = (await db.exposuresDao.findForDay(t, '2026-12-08'))!;
      },
    );

    app.router.push('/exposures/${exposure.id}');
    await app.settle();

    expect(find.text('Exercise comparisons'), findsOneWidget);
    expect(
      find.text('No exercises attempted on this thought yet.'),
      findsOneWidget,
    );
  });

  // EC-001, EC-002, EC-003, EC-005, EC-006, EC-007, EC-009, EC-010, EC-012,
  // EC-013, EC-014, EC-015, EC-016, EC-017, EC-024, EC-025, EC-026
  testWidgets('full comparison flow from Exposure detail to Comparison screen', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    late Exposure exposure;
    late int thoughtId;
    final app = await DiaryTestApp.pump(
      tester,
      seedDb: (db) async {
        thoughtId = await db.thoughtsDao.createThought(
          priority: ThoughtPriority.high,
          situation: 'Monday stand-up',
          anxiousThought: 'I will freeze up',
          rating: 8,
          now: 1000,
        );
        await db.exerciseRecordsDao.saveRecord(
          thoughtId: thoughtId,
          exercise: ExerciseKeys.controlCheck,
          answers: jsonEncode({
            'control': 'partly',
            'reason': 'Can prepare bullet points',
            'letGo': 'Others reactions',
          }),
          now: 1500,
        );
        await db.exerciseRecordsDao.saveRecord(
          thoughtId: thoughtId,
          exercise: ExerciseKeys.detective,
          answers: jsonEncode({
            'trueClues': ['Stumbled once'],
            'disproveClues': ['Prepared well'],
            'statement': 'Teammates only care about the update',
          }),
          now: 1600,
        );
        await db.exposuresDao.saveExposure(
          thoughtId: thoughtId,
          day: '2026-12-08',
          score: 8,
          note: 'Spoke cleanly',
          now: 2000,
        );
        exposure = (await db.exposuresDao.findForDay(thoughtId, '2026-12-08'))!;
      },
    );

    tester.view.physicalSize = const Size(427 * 2, 1400 * 2);
    tester.view.devicePixelRatio = 2.0;

    app.router.push('/exposures/${exposure.id}');
    await app.settle();

    // Only attempted exercises listed in catalog order.
    expect(find.text('Control check'), findsOneWidget);
    expect(find.text('Detective'), findsOneWidget);
    expect(find.text('Body feelings'), findsNothing);
    expect(find.text('Predict the outcome'), findsNothing);
    expect(find.text('Brace yourself'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Control check')).dy,
      lessThan(tester.getTopLeft(find.text('Detective')).dy),
    );
    expect(find.text('Not compared'), findsNWidgets(2));
    expect(
      find.bySemanticsLabel('Control check, Not compared'),
      findsOneWidget,
    );

    // Tap Detective -> opens Comparison screen.
    await tester.tap(find.text('Detective'));
    await app.settle();

    expect(find.byType(ExerciseComparisonScreen), findsOneWidget);
    // App bar has title 'Detective' and no info, edit, or delete icons.
    expect(find.text('Detective'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);

    // Parent thought card + Detective content + no belief rating.
    expect(find.text('Monday stand-up'), findsOneWidget);
    expect(find.text('I will freeze up'), findsOneWidget);
    expect(find.text('Teammates only care about the update'), findsOneWidget);
    expect(find.text('Unapproachable'), findsNothing);

    // Separate Comparison section below exercise content.
    expect(find.text('Comparison'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Comparison')).dy,
      greaterThan(
        tester.getBottomLeft(find.text('Teammates only care about the update')).dy,
      ),
    );
    expect(find.text('Tuesday 8 December 2026'), findsOneWidget);
    expect(find.text('8/10'), findsOneWidget);
    expect(find.text('Spoke cleanly'), findsOneWidget);
    expect(find.text('How it compared'), findsOneWidget);
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(48),
    );

    // Typing and pressing Back discards changes.
    await tester.enterText(find.byType(TextField), 'Unsaved draft');
    await tester.tap(find.byType(BackButton));
    await app.settle();
    expect(find.byType(ExposureDetailScreen), findsOneWidget);
    expect(find.text('Unsaved draft'), findsNothing);

    // Reopen, write comparison, and tap Save.
    await tester.tap(find.text('Detective'));
    await app.settle();
    await tester.enterText(
      find.byType(TextField),
      'It went better than predicted',
    );
    await tester.tap(find.text('Save'));
    await app.settle();

    expect(find.byType(ExposureDetailScreen), findsOneWidget);
    expect(find.text('Compared'), findsOneWidget);
    expect(find.text('It went better than predicted'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Detective, Compared, It went better than predicted',
      ),
      findsOneWidget,
    );

    // Reopen -> prefilled, clear to whitespace and Save -> returns to Not compared.
    await tester.tap(find.text('Detective'));
    await app.settle();
    expect(find.text('It went better than predicted'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await app.settle();

    expect(find.byType(ExposureDetailScreen), findsOneWidget);
    expect(find.text('Compared'), findsNothing);
    expect(find.text('Not compared'), findsNWidgets(2));
    handle.dispose();
  });

  // EC-011, EC-021, EC-022, EC-023
  testWidgets('Comparison screen handles empty exposure note, live exercise edit, and deletion close', (
    tester,
  ) async {
    late Exposure exposure;
    late int thoughtId;
    final app = await DiaryTestApp.pump(
      tester,
      seedDb: (db) async {
        thoughtId = await db.thoughtsDao.createThought(
          priority: ThoughtPriority.low,
          situation: 'Bus ride',
          anxiousThought: 'Miss stop',
          rating: 4,
          now: 1000,
        );
        await db.exerciseRecordsDao.saveRecord(
          thoughtId: thoughtId,
          exercise: ExerciseKeys.predictOutcome,
          answers: jsonEncode({
            'worst': 'Late',
            'best': 'Early',
            'likely': 'On time',
          }),
          now: 1500,
        );
        await db.exposuresDao.saveExposure(
          thoughtId: thoughtId,
          day: '2026-12-08',
          score: 9,
          note: '',
          now: 2000,
        );
        exposure = (await db.exposuresDao.findForDay(thoughtId, '2026-12-08'))!;
        await db.exposureComparisonsDao.saveComparison(
          exposureId: exposure.id,
          exercise: ExerciseKeys.predictOutcome,
          text: 'Right on time',
          now: 3000,
        );
      },
    );

    tester.view.physicalSize = const Size(427 * 2, 1400 * 2);
    tester.view.devicePixelRatio = 2.0;

    app.router.push('/exposures/${exposure.id}/compare/predict-the-outcome');
    await app.settle();

    expect(find.text('On time'), findsOneWidget);
    expect(find.text('9/10'), findsOneWidget);
    expect(find.text('Right on time'), findsOneWidget);

    // Live exercise edit reflects updated content while comparison stays.
    await app.write(
      (_) => app.db.exerciseRecordsDao.saveRecord(
        thoughtId: thoughtId,
        exercise: ExerciseKeys.predictOutcome,
        answers: jsonEncode({
          'worst': 'Late',
          'best': 'Early',
          'likely': 'Updated prediction',
        }),
        now: 4000,
      ),
    );
    expect(find.text('Updated prediction'), findsOneWidget);

    // Deleting the exercise closes Comparison screen cleanly and removes comparison.
    await app.write(
      (_) => app.db.exerciseRecordsDao.deleteRecord(
        thoughtId,
        ExerciseKeys.predictOutcome,
      ),
    );
    expect(find.byType(ExerciseComparisonScreen), findsNothing);
    expect(
      await tester.runAsync(
        () => app.db.exposureComparisonsDao
            .watchOne(exposure.id, ExerciseKeys.predictOutcome)
            .first,
      ),
      isNull,
    );
  });
}
