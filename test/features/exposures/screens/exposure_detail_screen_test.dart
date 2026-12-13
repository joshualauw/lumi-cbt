import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/diary/screens/diary_screen.dart';
import 'package:lumi_cbt/features/exposures/screens/exposure_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

void main() {
  // EX-039, EX-040, EX-059, EX-061, EX-062
  testWidgets('Exposure detail shows content, edits, and deletes with confirmation', (
    tester,
  ) async {
    late Exposure seeded;
    final app = await DiaryTestApp.pump(
      tester,
      seedDb: (db) async {
        final t = await db.thoughtsDao.createThought(
          priority: ThoughtPriority.high,
          situation: 'Stand-up',
          anxiousThought: 'I will freeze',
          rating: 8,
          now: DateTime(2026, 12, 5, 9, 30).millisecondsSinceEpoch,
        );
        await db.exposuresDao.saveExposure(
          thoughtId: t,
          day: '2026-12-08',
          score: 8,
          note: 'Went well',
          now: 2000,
        );
        seeded = (await db.exposuresDao.findForDay(t, '2026-12-08'))!;
      },
    );

    app.router.push('/exposures/${seeded.id}');
    await app.settle();

    expect(find.text('Exposure'), findsOneWidget);
    expect(find.text('Tuesday 8 December 2026'), findsOneWidget);
    expect(find.text('8/10'), findsOneWidget);
    expect(find.text('Stand-up'), findsOneWidget);
    expect(find.text('I will freeze'), findsOneWidget);
    expect(find.text('Went well'), findsOneWidget);
    expect(find.text('Unapproachable'), findsNothing);

    // Edit from detail.
    await tester.tap(find.byTooltip('Edit exposure'));
    await app.settle();
    expect(find.text('Edit exposure'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Even better');
    await tester.tap(find.text('Save'));
    await app.settle();

    expect(find.byType(ExposureDetailScreen), findsOneWidget);
    expect(find.text('Even better'), findsOneWidget);

    // Delete from detail.
    await tester.tap(find.byTooltip('Delete exposure'));
    await app.settle();
    expect(find.text('Delete this exposure?'), findsOneWidget);
    expect(
      find.text(
        'The exposure for 8 December 2026 will be deleted. This cannot be undone.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(
      await tester.runAsync(() => app.db.exposuresDao.watchById(seeded.id).first),
      isNull,
    );
  });

  // EX-060, EX-063
  testWidgets('Exposure detail omits empty note and closes cleanly when missing', (
    tester,
  ) async {
    late Exposure seeded;
    final app = await DiaryTestApp.pump(
      tester,
      seedDb: (db) async {
        final t = await db.thoughtsDao.createThought(
          priority: ThoughtPriority.low,
          situation: 'Bus ride',
          anxiousThought: 'I will miss my stop',
          rating: 5,
          now: 1000,
        );
        await db.exposuresDao.saveExposure(
          thoughtId: t,
          day: '2026-12-08',
          score: 9,
          now: 2000,
        );
        seeded = (await db.exposuresDao.findForDay(t, '2026-12-08'))!;
      },
    );

    app.router.push('/exposures/${seeded.id}');
    await app.settle();

    expect(find.text('Note'), findsNothing);
    expect(find.text('9/10'), findsOneWidget);

    // Missing exposure closes cleanly.
    await app.write((_) => app.db.exposuresDao.deleteExposure(seeded.id));
    expect(find.byType(ExposureDetailScreen), findsNothing);
  });
}
