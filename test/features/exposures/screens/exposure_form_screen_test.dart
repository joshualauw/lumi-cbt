import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/diary/screens/diary_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

Future<void> _chooseScore(WidgetTester tester, int n) async {
  final rect = tester.getRect(find.byType(Slider));
  await tester.tapAt(
    Offset(rect.left + 20 + (rect.width - 40) * n / 10, rect.center.dy),
  );
  await tester.pump();
}

void main() {
  // EX-051
  testWidgets('Add exposure shows empty message when no thoughts exist', (
    tester,
  ) async {
    final app = await DiaryTestApp.pump(tester);
    app.router.push('/diary/2026-12-08/exposures/new');
    await app.settle();

    expect(find.text('Add exposure'), findsOneWidget);
    expect(
      find.text('You have no thoughts yet. Capture one in Thoughts first.'),
      findsOneWidget,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  // EX-039, EX-041, EX-043, EX-048, EX-049, EX-052, EX-054
  testWidgets('Add exposure dropdown, zero score, whitespace note, accessibility', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await DiaryTestApp.pump(
      tester,
      seedDb: (db) async {
        await db.thoughtsDao.createThought(
          priority: ThoughtPriority.low,
          situation: 'Older situation',
          anxiousThought: 'Older thought',
          rating: 8,
          now: 1000,
        );
        await db.thoughtsDao.createThought(
          priority: ThoughtPriority.high,
          situation: 'Newer situation',
          anxiousThought: 'Newer thought',
          rating: 9,
          now: 2000,
        );
      },
    );

    app.router.push('/diary/2026-12-08/exposures/new');
    await app.settle();

    // No belief rating shown.
    expect(find.text('Unapproachable'), findsNothing);
    expect(find.text('Move the slider to choose a score'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    // Touch targets >= 48 high.
    final dropdown = find.byKey(const ValueKey('exposure-thought-dropdown'));
    expect(tester.getSize(dropdown).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(48),
    );
    expect(find.bySemanticsLabel(RegExp('Score')), findsOneWidget);

    // Open dropdown: newest first.
    await tester.tap(dropdown);
    await app.settle();
    expect(
      tester.getTopLeft(find.text('Newer thought').last).dy,
      lessThan(tester.getTopLeft(find.text('Older thought').last).dy),
    );

    // Pick newest, choose 0 score, whitespace-only note, save -> returns to Diary.
    await tester.tap(find.text('Newer thought').last);
    await app.settle();
    await _chooseScore(tester, 0);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await app.settle();

    expect(find.byType(DiaryScreen), findsOneWidget);
    final saved = await tester.runAsync(
      () => app.db.select(app.db.exposures).get(),
    );
    expect(saved, hasLength(1));
    expect(saved!.single.score, 0);
    expect(saved.single.note, '');
    handle.dispose();
  });

  // EX-056, EX-057, EX-058
  testWidgets('Edit exposure locks thought, updates in place keeping createdAt, and back discards', (
    tester,
  ) async {
    late Exposure seeded;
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
          score: 7,
          note: 'Handled it',
          now: 5000,
        );
        seeded = (await db.exposuresDao.findForDay(t, '2026-12-08'))!;
      },
    );

    // Open Edit and discard via Back.
    app.router.push('/exposures/${seeded.id}/edit');
    await app.settle();

    expect(find.text('Edit exposure'), findsOneWidget);
    expect(find.byKey(const ValueKey('exposure-thought-dropdown')), findsNothing);
    expect(find.text('Stand-up'), findsOneWidget);
    expect(find.text('I will freeze'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 7);
    expect(find.text('Handled it'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Discarded text');
    await tester.tap(find.byType(BackButton));
    await app.settle();

    final afterDiscard = await tester.runAsync(
      () => app.db.exposuresDao.watchById(seeded.id).first,
    );
    expect(afterDiscard?.note, 'Handled it');

    // Open Edit and save.
    app.router.push('/exposures/${seeded.id}/edit');
    await app.settle();
    await _chooseScore(tester, 9);
    await tester.enterText(find.byType(TextField), 'Better than expected');
    await tester.tap(find.text('Save'));
    await app.settle();

    final updated = await tester.runAsync(
      () => app.db.exposuresDao.watchById(seeded.id).first,
    );
    expect(updated?.id, seeded.id);
    expect(updated?.score, 9);
    expect(updated?.note, 'Better than expected');
    expect(updated?.createdAt, 5000);
  });
}
