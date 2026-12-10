import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/diary/screens/diary_screen.dart';
import 'package:lumi_cbt/features/diary/widgets/day_cell.dart';
import 'package:lumi_cbt/features/exercises/widgets/thought_exercises/thought_exercises_section.dart';
import 'package:lumi_cbt/features/exposures/widgets/exposures_card.dart';
import 'package:lumi_cbt/features/diary/logic/diary_day.dart';
import 'package:lumi_cbt/features/exposures/widgets/thought_exposures_section.dart';
import 'package:lumi_cbt/features/exposures/widgets/windowed_dots.dart';
import 'package:lumi_cbt/features/thoughts/widgets/belief_rating_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

const _noteDec8 = 'Stood by the door';

const _longNote =
    'I went with Sam. The first twenty minutes were awful and my hands were '
    'shaking, but then someone asked me a question about my course and I '
    'forgot to be scared. I stayed until the end and walked home feeling '
    'lighter.';

class _Ids {
  const _Ids(
    this.a,
    this.b,
    this.none,
    this.many8,
    this.many12,
    this.one,
    this.tall,
  );
  final int a;
  final int b;
  final int none;
  final int many8;
  final int many12;
  final int one;
  final int tall;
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
      final tall = await thought('One long note', 7000);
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
      final tallDays = _weekly(4);
      for (var i = 0; i < tallDays.length; i++) {
        await dao.saveExposure(
          thoughtId: tall,
          day: tallDays[i],
          score: 3,
          // The oldest has the long note.
          note: i == tallDays.length - 1 ? _longNote : 'Short $i',
        );
      }
      ids = _Ids(a, b, none, many8, many12, one, tall);
    },
  );
  // Tall enough that the whole thought detail is built.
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
  final pagerKey = find.byKey(const ValueKey('exposure-pager'));

  String longDate(String key) => formatDayLong(parseDayKey(key)!);

  /// Whether the card with this date is the one showing in the pager.
  bool shown(WidgetTester tester, String date) {
    final f = _inSection(find.text(date));
    if (f.evaluate().isEmpty) return false;
    final pager = tester.getRect(pagerKey);
    final c = tester.getCenter(f.first);
    return c.dx > pager.left && c.dx < pager.right;
  }

  Future<void> swipeRight(DiaryTestApp app, WidgetTester tester) async {
    await tester.drag(pagerKey, const Offset(250, 0));
    await app.settle();
  }

  Future<void> swipeLeft(DiaryTestApp app, WidgetTester tester) async {
    await tester.drag(pagerKey, const Offset(-250, 0));
    await app.settle();
  }

  Finder dotSlots() => find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('exposure-dot-'),
  );

  Finder dot(int i) => find.byKey(ValueKey('exposure-dot-$i'));

  /// The dot indexes showing, from the oldest.
  List<int> dotIndexes(WidgetTester tester) => [
    for (final e in dotSlots().evaluate())
      int.parse((e.widget.key! as ValueKey<String>).value.split('-').last),
  ];

  /// The dot drawn as the current one (10 across).
  int currentDot(WidgetTester tester) {
    for (final i in dotIndexes(tester)) {
      final size = tester.getSize(
        find.descendant(of: dot(i), matching: find.byType(Container)),
      );
      if (size.width == 10) return i;
    }
    return -1;
  }

  // EH-001, EH-002, EH-003, EH-004, EH-005, EH-007
  testWidgets('the section shows this thought\'s exposures, oldest left', (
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

    // It opens on the newest, with its date, score and note.
    for (final text in ['Tuesday 8 December 2026', '6/10', _noteDec8]) {
      expect(_inSection(find.text(text)), findsOneWidget);
    }
    expect(shown(tester, 'Tuesday 8 December 2026'), isTrue);
    expect(shown(tester, 'Tuesday 1 December 2026'), isFalse);

    // Oldest at the left, newest at the right.
    double left(String d) => tester.getTopLeft(_inSection(find.text(d))).dx;
    expect(
      left('Tuesday 24 November 2026'),
      lessThan(left('Tuesday 1 December 2026')),
    );
    expect(
      left('Tuesday 1 December 2026'),
      lessThan(left('Tuesday 8 December 2026')),
    );

    // Swiping right shows 1 December, then 24 November, which has no note.
    await swipeRight(app, tester);
    expect(shown(tester, 'Tuesday 1 December 2026'), isTrue);
    expect(_inSection(find.text('Left early')), findsOneWidget);
    await swipeRight(app, tester);
    expect(shown(tester, 'Tuesday 24 November 2026'), isTrue);
    expect(_inSection(find.text('3/10')), findsOneWidget);

    // Another thought's exposure is not shown.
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
    expect(pagerKey, findsNothing);
    expect(dotSlots(), findsNothing);
  });

  // EH-008
  testWidgets('an exposure added meanwhile is shown', (tester) async {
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

  // EH-015, EH-016, EH-023
  testWidgets('each card is one button, at least 48 high, read in full', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final (app, ids) = await _openApp(tester);
    await _openThought(app, ids.a);

    final label =
        'Exposure 3 of 3, Tuesday 8 December 2026, 6 out of 10, $_noteDec8, '
        'opens in Diary';
    final card = find.bySemanticsLabel(label);
    expect(card, findsOneWidget);
    expect(tester.getSemantics(card).flagsCollection.isButton, isTrue);
    final inkWell = find.ancestor(
      of: _inSection(find.text('Tuesday 8 December 2026')),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(inkWell.first).height, greaterThanOrEqualTo(48));
    // Only the three cards are read; the dots are not.
    expect(
      find.bySemanticsLabel(RegExp(r'^Exposure \d+ of 3')),
      findsNWidgets(3),
    );
    expect(
      find.descendant(
        of: find.byType(WindowedDots),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    handle.dispose();
  });

  // EH-009, EH-010, EH-012
  testWidgets('a card opens the Diary on that day with the exposure shown', (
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
  testWidgets('an older card opens that month with its day selected', (
    tester,
  ) async {
    final (app, ids) = await _openApp(tester);
    await _openThought(app, ids.a);
    await swipeRight(app, tester);
    await swipeRight(app, tester);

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

  group('the pager', () {
    // EH-019
    testWidgets('swiping right shows older ones, swiping left newer', (
      tester,
    ) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.many8);
      final days = _weekly(8);

      expect(shown(tester, longDate(days[0])), isTrue);
      await swipeRight(app, tester);
      expect(shown(tester, longDate(days[1])), isTrue);
      await swipeRight(app, tester);
      expect(shown(tester, longDate(days[2])), isTrue);
      await swipeLeft(app, tester);
      expect(shown(tester, longDate(days[1])), isTrue);
    });

    // EH-020
    testWidgets('it does not go past the oldest or the newest', (tester) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.a);

      await swipeLeft(app, tester);
      expect(shown(tester, 'Tuesday 8 December 2026'), isTrue);

      await swipeRight(app, tester);
      await swipeRight(app, tester);
      await swipeRight(app, tester);
      expect(shown(tester, 'Tuesday 24 November 2026'), isTrue);
    });

    // EH-017
    testWidgets('every page is as tall as the tallest, so nothing moves', (
      tester,
    ) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.tall);

      final heights = <double>[tester.getSize(pagerKey).height];
      final exercisesTops = [
        _top(tester, find.byType(ThoughtExercisesSection)),
      ];
      for (var i = 0; i < 3; i++) {
        await swipeRight(app, tester);
        heights.add(tester.getSize(pagerKey).height);
        exercisesTops.add(_top(tester, find.byType(ThoughtExercisesSection)));
      }
      for (final h in heights) {
        expect(h, closeTo(heights.first, 0.5));
      }
      for (final t in exercisesTops) {
        expect(t, closeTo(exercisesTops.first, 0.5));
      }
      // The long note, on the last page, sets that height.
      expect(shown(tester, longDate(_weekly(4)[3])), isTrue);
      final note = tester.getSize(_inSection(find.text(_longNote))).height;
      expect(heights.first, greaterThan(note));
    });

    // EH-018, EH-030
    testWidgets('one exposure is only as tall as its card, with no dots', (
      tester,
    ) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.one);

      final card = find.ancestor(
        of: _inSection(find.text('Tuesday 8 December 2026')),
        matching: find.byType(InkWell),
      );
      expect(
        tester.getSize(pagerKey).height,
        closeTo(tester.getSize(card.first).height, 1),
      );
      expect(dotSlots(), findsNothing);
      expect(_inSection(find.text('1')), findsOneWidget);
    });

    // EH-021
    testWidgets('a long note is shown in full', (tester) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.tall);
      for (var i = 0; i < 3; i++) {
        await swipeRight(app, tester);
      }

      final note = _inSection(find.text(_longNote));
      expect(note, findsOneWidget);
      expect(tester.getSize(note).height, greaterThan(24 * 3));
      expect(tester.widget<Text>(note).maxLines, isNull);
    });

    // EH-022
    testWidgets('a vertical drag scrolls the page, not the card', (
      tester,
    ) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.a);
      tester.view.physicalSize = const Size(360 * 3, 700 * 3);
      await tester.pump();
      final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
      final before = page.position.pixels;

      await tester.drag(pagerKey, const Offset(0, -150));
      await app.settle();

      expect(page.position.pixels, greaterThan(before));
      expect(shown(tester, 'Tuesday 8 December 2026'), isTrue);
    });
  });

  group('the dots', () {
    // EH-024, EH-026
    testWidgets('they open on the newest and follow a swipe', (tester) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.many12);

      expect(currentDot(tester), 11);
      expect(dotIndexes(tester), [5, 6, 7, 8, 9, 10, 11]);

      await swipeRight(app, tester);
      expect(currentDot(tester), 10);
    });

    // EH-029
    testWidgets('the window moves by one when the current moves by one', (
      tester,
    ) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.many12);
      for (var i = 0; i < 6; i++) {
        await swipeRight(app, tester);
      }
      expect(currentDot(tester), 5);
      expect(dotIndexes(tester), [2, 3, 4, 5, 6, 7, 8]);

      await swipeRight(app, tester);

      expect(currentDot(tester), 4);
      expect(dotIndexes(tester), [1, 2, 3, 4, 5, 6, 7]);
    });

    // EH-031
    testWidgets('tapping a dot shows that exposure', (tester) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.many12);

      await tester.tap(dot(8));
      await app.settle();

      // Dot 8 from the oldest is the fourth from the newest.
      expect(shown(tester, longDate(_weekly(12)[3])), isTrue);
      expect(currentDot(tester), 8);
    });

    // EH-032
    testWidgets('tapping a small dot shows it and slides the window', (
      tester,
    ) async {
      final (app, ids) = await _openApp(tester);
      await _openThought(app, ids.many12);

      await tester.tap(dot(5));
      await app.settle();

      expect(shown(tester, longDate(_weekly(12)[6])), isTrue);
      expect(currentDot(tester), 5);
      expect(dotIndexes(tester), [2, 3, 4, 5, 6, 7, 8]);
    });
  });
}
