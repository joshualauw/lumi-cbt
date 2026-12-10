import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/diary/screens/diary_screen.dart';
import 'package:lumi_cbt/features/diary/widgets/day_cell.dart';
import 'package:lumi_cbt/features/exercises/widgets/thought_exercises/thought_exercises_section.dart';
import 'package:lumi_cbt/features/exposures/widgets/exposures_card.dart';
import 'package:lumi_cbt/features/exposures/widgets/thought_exposures_section.dart';
import 'package:lumi_cbt/features/thoughts/widgets/belief_rating_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

// Short on purpose: the test font is wide, and a long note would push the
// third row past the 300 cap, out of the built part of the list.
const _noteDec8 = 'Stood by the door';

class _Ids {
  const _Ids(this.a, this.b, this.none, this.many8, this.many12, this.one);
  final int a;
  final int b;
  final int none;
  final int many8;
  final int many12;
  final int one;
}

/// Weekly days going back from 8 December 2026, as day keys.
List<String> _weekly(int count) {
  var d = DateTime(2026, 12, 8);
  final days = <String>[];
  for (var i = 0; i < count; i++) {
    days.add(
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}',
    );
    d = DateTime(d.year, d.month, d.day - 7);
  }
  return days;
}

Future<(DiaryTestApp, _Ids)> _openApp(WidgetTester tester) async {
  late _Ids ids;
  final app = await DiaryTestApp.pump(
    tester,
    seedDb: (db) async {
      Future<int> thought(String t, int now) => db.thoughtsDao.createThought(
        priority: ThoughtPriority.medium,
        situation: 'Situation of $t',
        anxiousThought: t,
        rating: 8,
        now: now,
      );
      final a = await thought('I might look out of place', 1000);
      final b = await thought('I will blank out', 2000);
      final none = await thought('They will think I am annoying', 3000);
      final many8 = await thought('Eight times', 4000);
      final many12 = await thought('Twelve times', 5000);
      final one = await thought('Once only', 6000);
      final dao = db.exposuresDao;
      await dao.saveExposure(
        thoughtId: a,
        day: '2026-12-08',
        score: 6,
        note: _noteDec8,
      );
      await dao.saveExposure(
        thoughtId: a,
        day: '2026-12-01',
        score: 4,
        note: 'Left early',
      );
      await dao.saveExposure(thoughtId: a, day: '2026-11-24', score: 3);
      await dao.saveExposure(thoughtId: b, day: '2026-12-09', score: 8);
      for (final d in _weekly(8)) {
        await dao.saveExposure(thoughtId: many8, day: d, score: 2);
      }
      for (final d in _weekly(12)) {
        await dao.saveExposure(thoughtId: many12, day: d, score: 2);
      }
      await dao.saveExposure(
        thoughtId: one,
        day: '2026-12-08',
        score: 5,
        note: 'Fine',
      );
      ids = _Ids(a, b, none, many8, many12, one);
    },
  );
  // Tall enough that the whole thought detail is built, even with the list at
  // its cap.
  tester.view.physicalSize = const Size(360 * 3, 1400 * 3);
  return (app, ids);
}

Future<void> _openThought(DiaryTestApp app, int id) async {
  app.router.go('/thoughts/$id');
  await app.settle();
}

Finder get _section => find.byType(ThoughtExposuresSection);

Finder _inSection(Finder matching) =>
    find.descendant(of: _section, matching: matching);

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

void main() {
  // EH-001, EH-002, EH-003, EH-004, EH-005, EH-007
  testWidgets('the section lists this thought\'s exposures, newest first', (
    tester,
  ) async {
    final (app, ids) = await _openApp(tester);
    await _openThought(app, ids.a);

    // Between the belief rating card and the exercises.
    expect(
      _top(tester, find.byType(BeliefRatingCard)),
      lessThan(_top(tester, _section)),
    );
    expect(
      _top(tester, _section),
      lessThan(_top(tester, find.byType(ThoughtExercisesSection))),
    );
    expect(_inSection(find.text('Exposures')), findsOneWidget);
    expect(_inSection(find.text('3')), findsOneWidget);

    for (final text in ['Tuesday 8 December 2026', '6/10', _noteDec8]) {
      expect(_inSection(find.text(text)), findsOneWidget);
    }
    final tops = [
      for (final d in [
        'Tuesday 8 December 2026',
        'Tuesday 1 December 2026',
        'Tuesday 24 November 2026',
      ])
        _top(tester, _inSection(find.text(d))),
    ];
    expect(tops, [...tops]..sort());
    // The 24 November row has no note, only its date and score.
    expect(_inSection(find.text('3/10')), findsOneWidget);
    // Another thought's exposure is not listed.
    expect(_inSection(find.text('8/10')), findsNothing);
  });

  // EH-006
  testWidgets('a thought not faced yet says where to add one', (tester) async {
    final (app, ids) = await _openApp(tester);
    await _openThought(app, ids.none);

    expect(
      _inSection(
        find.text(
          'You have not faced this thought yet. Add an exposure from the Diary.',
        ),
      ),
      findsOneWidget,
    );
  });

  // EH-008
  testWidgets('an exposure added meanwhile is listed', (tester) async {
    final (app, ids) = await _openApp(tester);
    await _openThought(app, ids.none);

    await app.write(
      (_) => app.db.exposuresDao.saveExposure(
        thoughtId: ids.none,
        day: '2026-12-05',
        score: 7,
        note: 'Added in the Diary',
      ),
    );

    expect(_inSection(find.text('Added in the Diary')), findsOneWidget);
    expect(_inSection(find.text('7/10')), findsOneWidget);
  });

  // EH-009, EH-010, EH-012
  testWidgets('a row opens the Diary on that day with the exposure shown', (
    tester,
  ) async {
    final (app, ids) = await _openApp(tester);
    await _openThought(app, ids.a);

    await tester.ensureVisible(
      _inSection(find.text('Tuesday 8 December 2026')),
    );
    await tester.pump();
    await tester.tap(_inSection(find.text('Tuesday 8 December 2026')));
    await app.settle();

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(tester.widget<DayCell>(app.cell(8)).isSelected, isTrue);
    expect(find.text('Tuesday 8 December 2026'), findsWidgets);
    await tester.ensureVisible(find.byType(ExposuresCard));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(ExposuresCard),
        matching: find.text('I might look out of place'),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
  });

  // EH-011
  testWidgets('an older row opens that month with its day selected', (
    tester,
  ) async {
    final (app, ids) = await _openApp(tester);
    await _openThought(app, ids.a);

    await tester.ensureVisible(
      _inSection(find.text('Tuesday 24 November 2026')),
    );
    await tester.pump();
    await tester.tap(_inSection(find.text('Tuesday 24 November 2026')));
    await app.settle();

    expect(find.text('November 2026'), findsOneWidget);
    expect(tester.widget<DayCell>(app.cell(24, month: 11)).isSelected, isTrue);
  });

  // EH-013, EH-014
  testWidgets('the section only shows: no actions, no belief rating', (
    tester,
  ) async {
    final (app, ids) = await _openApp(tester);
    await _openThought(app, ids.a);

    expect(_inSection(find.byIcon(Icons.more_vert)), findsNothing);
    expect(_inSection(find.byIcon(Icons.delete_outline)), findsNothing);
    expect(_inSection(find.byIcon(Icons.edit_outlined)), findsNothing);
    expect(_inSection(find.textContaining('Belief')), findsNothing);
    expect(
      find.descendant(
        of: find.byType(BeliefRatingCard),
        matching: find.textContaining('/10'),
      ),
      findsNothing,
    );
  });

  // EH-015, EH-016
  testWidgets('each row is one button, at least 48 high, read in full', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final (app, ids) = await _openApp(tester);
    await _openThought(app, ids.a);

    final label =
        'Tuesday 8 December 2026, 6 out of 10, $_noteDec8, opens in Diary';
    final row = find.bySemanticsLabel(label);
    expect(row, findsOneWidget);
    expect(tester.getSemantics(row).flagsCollection.isButton, isTrue);
    final inkWell = find.ancestor(
      of: _inSection(find.text('Tuesday 8 December 2026')),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(inkWell.first).height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  group('the capped list', () {
    Finder list() =>
        find.descendant(of: _section, matching: find.byType(ListView));

    // EH-017
    testWidgets('stops growing at 300, so the exercises keep their place', (
      tester,
    ) async {
      final (app, ids) = await _openApp(tester);

      final gaps = <double>[];
      for (final id in [ids.many8, ids.many12]) {
        await _openThought(app, id);
        expect(tester.getSize(list()).height, lessThanOrEqualTo(300));
        gaps.add(
          _top(tester, find.byType(ThoughtExercisesSection)) -
              _top(tester, _section),
        );
      }
      expect(gaps[0], closeTo(gaps[1], 0.5));
    });

    // EH-018
    testWidgets('a short list is only as tall as its row', (tester) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.one);

      final row = find.ancestor(
        of: _inSection(find.text('Tuesday 8 December 2026')),
        matching: find.byType(InkWell),
      );
      expect(
        tester.getSize(list()).height,
        closeTo(tester.getSize(row.first).height, 1),
      );
      expect(tester.getSize(list()).height, lessThan(300));
    });

    // EH-019
    testWidgets('dragging the list scrolls it, not the page, and rows open', (
      tester,
    ) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.many8);
      final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
      final before = page.position.pixels;
      final oldest = _inSection(find.text('Tuesday 20 October 2026'));
      expect(oldest, findsNothing);

      await tester.drag(list(), const Offset(0, -400));
      await app.settle();

      expect(oldest, findsOneWidget);
      expect(page.position.pixels, before);
      await tester.tap(oldest);
      await app.settle();
      expect(find.text('October 2026'), findsOneWidget);
      expect(
        tester.widget<DayCell>(app.cell(20, month: 10)).isSelected,
        isTrue,
      );
    });

    // EH-020
    testWidgets('a scrollbar shows and the next row is cut off', (
      tester,
    ) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.many8);

      final bar = tester.widget<Scrollbar>(
        find.descendant(of: _section, matching: find.byType(Scrollbar)),
      );
      expect(bar.thumbVisibility, isTrue);
      final listRect = tester.getRect(list());
      var cutOff = false;
      for (final element
          in find
              .descendant(of: _section, matching: find.byType(InkWell))
              .evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        if (rect.top < listRect.bottom && rect.bottom > listRect.bottom) {
          cutOff = true;
        }
      }
      expect(cutOff, isTrue);
    });
  });
}
