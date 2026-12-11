import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/diary/screens/diary_screen.dart';
import 'package:lumi_cbt/features/diary/widgets/day_panel.dart';
import 'package:lumi_cbt/features/exposures/widgets/exposures_card.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

const _situationA = 'Going to events alone';
const _thoughtA = 'I might look out of place';
const _situationB = 'Job interview';
const _thoughtB = 'I will blank out and look stupid';

class _Seed {
  const _Seed(this.a, this.b);
  final int a;
  final int b;
}

/// Two thoughts, A saved before B. With [exposed], A and B are faced on
/// 8 December in that order.
Future<(DiaryTestApp, _Seed)> _open(
  WidgetTester tester, {
  bool exposed = false,
  String noteA = 'Stood by the door for a while.',
}) async {
  late _Seed seed;
  final app = await DiaryTestApp.pump(
    tester,
    seedDb: (db) async {
      final a = await db.thoughtsDao.createThought(
        priority: ThoughtPriority.medium,
        situation: _situationA,
        anxiousThought: _thoughtA,
        rating: 8,
        now: 1000,
      );
      final b = await db.thoughtsDao.createThought(
        priority: ThoughtPriority.high,
        situation: _situationB,
        anxiousThought: _thoughtB,
        rating: 7,
        now: 2000,
      );
      if (exposed) {
        await db.exposuresDao.saveExposure(
          thoughtId: a,
          day: '2026-12-08',
          score: 6,
          note: noteA,
          now: 1000,
        );
        await db.exposuresDao.saveExposure(
          thoughtId: b,
          day: '2026-12-08',
          score: 9,
          now: 2000,
        );
      }
      seed = _Seed(a, b);
    },
  );
  return (app, seed);
}

Future<void> _tap(DiaryTestApp app, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await app.tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await app.tester.ensureVisible(finder);
  await app.tester.pump();
  await app.tester.tap(finder);
  await app.settle();
}

/// Selects [day] of December 2026, scrolling the calendar into view first.
Future<void> _selectDay(DiaryTestApp app, int day) async {
  if (app.cell(day).evaluate().isEmpty) {
    await app.tester.scrollUntilVisible(
      app.cell(day),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await app.tester.ensureVisible(app.cell(day));
  await app.tester.pump();
  await app.tester.tap(app.cell(day));
  await app.settle();
}

Future<void> _showCard(DiaryTestApp app) async {
  if (find.byType(ExposuresCard).evaluate().isEmpty) {
    await app.tester.scrollUntilVisible(
      find.byType(ExposuresCard),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await app.tester.ensureVisible(find.byType(ExposuresCard));
  await app.tester.pump();
}

Future<void> _chooseScore(DiaryTestApp app, int n) async {
  final rect = app.tester.getRect(find.byType(Slider));
  await app.tester.tapAt(
    Offset(rect.left + 20 + (rect.width - 40) * n / 10, rect.center.dy),
  );
  await app.tester.pump();
}

Future<List<Exposure>> _rows(DiaryTestApp app) async {
  final rows = await app.tester.runAsync(
    () => app.db.select(app.db.exposures).get(),
  );
  return rows!;
}

Finder _inCard(Finder matching) =>
    find.descendant(of: find.byType(ExposuresCard), matching: matching);

void main() {
  // EX-001, EX-005
  testWidgets('the card sits under the day panel and offers Add exposure', (
    tester,
  ) async {
    final (app, _) = await _open(tester);
    await _showCard(app);

    expect(
      tester.getTopLeft(find.byType(ExposuresCard)).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(DayPanel)).dy),
    );
    expect(_inCard(find.text('Exposures')), findsOneWidget);
    expect(_inCard(find.text('No exposures this day.')), findsOneWidget);
    expect(_inCard(find.text('Add exposure')), findsOneWidget);
    expect(app.cell(9), findsOneWidget);
  });

  // EX-002, EX-003, EX-004, EX-006, EX-008
  testWidgets('a day lists its exposures in the order added', (tester) async {
    final (app, _) = await _open(tester, exposed: true);

    await _selectDay(app, 8);
    await tester.ensureVisible(find.byType(ExposuresCard));
    await tester.pump();

    for (final text in [
      _situationA,
      _thoughtA,
      'Stood by the door for a while.',
      '6/10',
      _situationB,
      _thoughtB,
      '9/10',
    ]) {
      expect(_inCard(find.text(text)), findsOneWidget);
    }
    expect(
      tester.getTopLeft(find.text(_thoughtA)).dy,
      lessThan(tester.getTopLeft(find.text(_thoughtB)).dy),
    );
    // The second row has no note: it holds only its two texts and the score.
    expect(_inCard(find.text('2')), findsOneWidget);
    // EX-006: no diary entry that day, and the panel still says so.
    await tester.scrollUntilVisible(
      find.byType(DayPanel),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(DayPanel),
        matching: find.text('Nothing written for this day.'),
      ),
      findsOneWidget,
    );

    // EX-008
    await _selectDay(app, 7);
    await _showCard(app);
    expect(_inCard(find.text('No exposures this day.')), findsOneWidget);
    expect(_inCard(find.text(_thoughtA)), findsNothing);
  });

  // EX-007
  testWidgets('a long note is shown in full', (tester) async {
    final long = [for (var i = 1; i <= 10; i++) 'Line $i of the note']
        .join('\n');
    final (app, _) = await _open(tester, exposed: true, noteA: long);

    await _selectDay(app, 8);
    await tester.ensureVisible(find.text(long));
    await tester.pump();

    expect(find.text(long), findsOneWidget);
    expect(tester.widget<Text>(find.text(long)).maxLines, isNull);
  });

  // EX-037
  testWidgets('editing a thought updates its rows', (tester) async {
    final (app, seed) = await _open(tester, exposed: true);
    await _selectDay(app, 8);

    await tester.runAsync(
      () => app.db.thoughtsDao.updateThoughtText(
        seed.a,
        situation: 'Events on my own',
        anxiousThought: 'People will stare',
        priority: ThoughtPriority.medium,
      ),
    );
    await app.settle();

    expect(find.text('People will stare'), findsOneWidget);
    expect(find.text('Events on my own'), findsOneWidget);
    expect(find.text(_thoughtA), findsNothing);
  });

  // EX-041, EX-042, EX-040
  testWidgets('targets are 48 by 48 and a row is read as one sentence', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final (app, _) = await _open(tester, exposed: true);
    await _selectDay(app, 8);
    await tester.ensureVisible(find.byType(ExposuresCard));
    await tester.pump();

    final add = tester.getSize(
      find.widgetWithText(FilledButton, 'Add exposure'),
    );
    expect(add.height, greaterThanOrEqualTo(48));
    for (final menu in find.byTooltip('Exposure actions').evaluate()) {
      final size = tester.getSize(find.byWidget(menu.widget));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    expect(
      find.bySemanticsLabel(
        '$_situationA. $_thoughtA. 6 out of 10. Stood by the door for a while.',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('$_situationB. $_thoughtB. 9 out of 10.'),
      findsOneWidget,
    );
    handle.dispose();
  });

  group('adding', () {
    // EX-019
    testWidgets('a thought, a score and a note save and show as a row', (
      tester,
    ) async {
      final (app, seed) = await _open(tester);

      await _tap(app, find.text('Add exposure'));
      await tester.tap(find.text(_thoughtB));
      await app.settle();
      await _chooseScore(app, 9);
      await tester.enterText(find.byType(TextField), 'I aced it');
      await tester.tap(find.text('Save'));
      await app.settle();

      await tester.ensureVisible(find.byType(ExposuresCard));
      expect(_inCard(find.text('9/10')), findsOneWidget);
      expect(_inCard(find.text('I aced it')), findsOneWidget);
      final row = (await _rows(app)).single;
      expect(row.thoughtId, seed.b);
      expect(row.day, '2026-12-09');
    });

    // EX-020
    testWidgets('a score alone saves with no note', (tester) async {
      final (app, _) = await _open(tester);

      await _tap(app, find.text('Add exposure'));
      await tester.tap(find.text(_thoughtA));
      await app.settle();
      await _chooseScore(app, 4);
      await tester.tap(find.text('Save'));
      await app.settle();

      expect((await _rows(app)).single.note, '');
      expect(_inCard(find.text('4/10')), findsOneWidget);
    });

    // EX-011, EX-024
    testWidgets('a thought already faced that day opens its exposure', (
      tester,
    ) async {
      final (app, _) = await _open(tester, exposed: true);
      await _selectDay(app, 8);

      await _tap(app, find.text('Add exposure'));
      expect(find.text('Logged 6/10'), findsOneWidget);
      await tester.tap(find.text('Logged 6/10'));
      await app.settle();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 6);
      await _chooseScore(app, 5);
      await tester.tap(find.text('Save'));
      await app.settle();

      final rows = await _rows(app);
      expect(rows, hasLength(2));
      expect(
        rows.firstWhere((r) => r.score == 5).note,
        'Stood by the door for a while.',
      );
      expect(rows.where((r) => r.score == 6), isEmpty);
    });

    // EX-025, EX-026
    testWidgets('two thoughts on a day and one thought on two days are kept', (
      tester,
    ) async {
      final (app, _) = await _open(tester);

      for (final t in [_thoughtA, _thoughtB]) {
        await _tap(app, find.text('Add exposure'));
        await tester.tap(find.text(t));
        await app.settle();
        await _chooseScore(app, 7);
        await tester.tap(find.text('Save'));
        await app.settle();
      }
      expect(_inCard(find.text('7/10')), findsNWidgets(2));

      await _selectDay(app, 5);
      await _tap(app, find.text('Add exposure'));
      await tester.tap(find.text(_thoughtA));
      await app.settle();
      await _chooseScore(app, 3);
      await tester.tap(find.text('Save'));
      await app.settle();

      final rows = await _rows(app);
      expect(rows, hasLength(3));
      expect(rows.map((r) => r.day).toSet(), {'2026-12-09', '2026-12-05'});
    });

    // EX-022
    testWidgets('cancelling the sheet or the dialog adds nothing', (
      tester,
    ) async {
      final (app, _) = await _open(tester);

      await _tap(app, find.text('Add exposure'));
      await tester.tapAt(const Offset(180, 20));
      await app.settle();
      expect(find.text('Which thought did you face?'), findsNothing);

      await _tap(app, find.text('Add exposure'));
      await tester.tap(find.text(_thoughtA));
      await app.settle();
      await _chooseScore(app, 8);
      await tester.tap(find.text('Cancel'));
      await app.settle();

      expect(await _rows(app), isEmpty);
    });
  });

  group('the row menu', () {
    Future<void> openMenu(DiaryTestApp app) async {
      await _selectDay(app, 8);
      await _showCard(app);
      await app.tester.tap(find.byTooltip('Exposure actions').first);
      await app.settle();
    }

    // EX-028
    testWidgets('it offers Edit and Delete', (tester) async {
      final (app, _) = await _open(tester, exposed: true);

      await openMenu(app);

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    // EX-029, EX-030
    testWidgets('Edit shows the saved values and saves a new note', (
      tester,
    ) async {
      final (app, _) = await _open(tester, exposed: true);
      await openMenu(app);

      await tester.tap(find.text('Edit'));
      await app.settle();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 6);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Stood by the door for a while.',
      );
      await tester.enterText(find.byType(TextField), 'Talked to two people');
      await tester.tap(find.text('Save'));
      await app.settle();

      expect(find.text('Talked to two people'), findsOneWidget);
      expect(_inCard(find.text('6/10')), findsOneWidget);
    });

    // EX-031, EX-032
    testWidgets('Delete asks first and names the day', (tester) async {
      final (app, _) = await _open(tester, exposed: true);
      await openMenu(app);

      await tester.tap(find.text('Delete'));
      await app.settle();

      expect(find.text('Delete this exposure?'), findsOneWidget);
      expect(
        find.text(
          'The exposure for 8 December 2026 will be deleted. This cannot be undone.',
        ),
        findsOneWidget,
      );
      expect(await _rows(app), hasLength(2));
    });

    // EX-033, EX-035
    testWidgets('a confirmed delete removes the row and leaves no trace', (
      tester,
    ) async {
      final (app, _) = await _open(tester, exposed: true);
      await openMenu(app);
      await tester.tap(find.text('Delete'));
      await app.settle();

      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await app.settle();

      expect(find.text(_thoughtA), findsNothing);
      expect(find.text(_thoughtB), findsOneWidget);
      final rows = await _rows(app);
      expect(
        rows.map((r) => r.note),
        isNot(contains('Stood by the door for a while.')),
      );

      await tester.tap(find.byTooltip('Exposure actions').first);
      await app.settle();
      await tester.tap(find.text('Delete'));
      await app.settle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await app.settle();
      expect(_inCard(find.text('No exposures this day.')), findsOneWidget);

      // The thought can be faced again that day.
      await _tap(app, find.text('Add exposure'));
      expect(find.textContaining('Logged'), findsNothing);
    });

    // EX-034
    testWidgets('Cancel, tapping outside and going back keep it', (
      tester,
    ) async {
      final (app, _) = await _open(tester, exposed: true);

      for (final dismiss in <Future<void> Function()>[
        () => tester.tap(find.text('Cancel')),
        () => tester.tapAt(const Offset(5, 5)),
        () => tester.binding.handlePopRoute(),
      ]) {
        await openMenu(app);
        await tester.tap(find.text('Delete'));
        await app.settle();
        await dismiss();
        await app.settle();
        expect(find.text('Delete this exposure?'), findsNothing);
        expect(await _rows(app), hasLength(2));
      }
    });

    // EX-045
    testWidgets('the menu is named Exposure actions', (tester) async {
      final handle = tester.ensureSemantics();
      final (app, _) = await _open(tester, exposed: true);
      await _selectDay(app, 8);
      await tester.ensureVisible(find.byType(ExposuresCard));
      await tester.pump();

      final data = tester
          .getSemantics(find.byTooltip('Exposure actions').first)
          .getSemanticsData();
      expect('${data.label} ${data.tooltip}', contains('Exposure actions'));
      handle.dispose();
    });
  });

  group('exposures follow their thought', () {
    // EX-036
    testWidgets('deleting a thought removes its exposures from every day', (
      tester,
    ) async {
      final (app, seed) = await _open(tester, exposed: true);
      await tester.runAsync(
        () => app.db.exposuresDao.saveExposure(
          thoughtId: seed.a,
          day: '2026-12-05',
          score: 3,
        ),
      );
      await app.settle();

      await tester.runAsync(() => app.db.thoughtsDao.deleteThought(seed.a));
      await app.settle();

      expect((await _rows(app)).map((r) => r.thoughtId).toSet(), {seed.b});
      await _selectDay(app, 8);
      expect(find.text(_thoughtA), findsNothing);
      await _selectDay(app, 5);
      expect(_inCard(find.text('No exposures this day.')), findsOneWidget);
    });

    // EX-038
    testWidgets('rescoring a thought leaves its exposures alone', (
      tester,
    ) async {
      final (app, seed) = await _open(tester, exposed: true);
      final before = await _rows(app);

      await tester.runAsync(
        () => app.db.thoughtsDao.addRating(thoughtId: seed.a, value: 2),
      );
      await app.settle();

      expect(await _rows(app), before);
    });
  });

  // EX-046, EX-047
  testWidgets(
    'exposure rows render as tappable tonal sub-tiles with top score badge',
    (tester) async {
      final (app, _) = await _open(tester, exposed: true);
      await _selectDay(app, 8);
      await tester.ensureVisible(find.byType(ExposuresCard));
      await tester.pump();

      final card = find.byType(ExposuresCard);
      expect(
        find.descendant(of: card, matching: find.byType(Divider)),
        findsNothing,
      );

      final rowMaterial = tester.widget<Material>(
        find
            .ancestor(of: find.text(_thoughtA), matching: find.byType(Material))
            .first,
      );
      expect(rowMaterial.color, isNotNull);
      expect(rowMaterial.borderRadius, BorderRadius.circular(12));

      expect(
        tester.getTopLeft(find.text('6/10')).dy,
        lessThan(tester.getTopLeft(find.text(_situationA)).dy),
      );

      await tester.tap(find.text(_thoughtA));
      await app.settle();
      expect(find.byType(ThoughtDetailScreen), findsOneWidget);
      expect(find.text(_thoughtA), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await app.settle();
      expect(find.byType(DiaryScreen), findsOneWidget);
    },
  );
}
