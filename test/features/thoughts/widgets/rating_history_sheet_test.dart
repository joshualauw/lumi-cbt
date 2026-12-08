import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/thoughts/logic/thought_date.dart';
import 'package:lumi_cbt/features/thoughts/widgets/rating_history_sheet.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  late int thoughtId;

  /// Opens the sheet over the app for a thought rated with [values], one
  /// minute apart, oldest first.
  Future<ThoughtsTestApp> openSheet(
    WidgetTester tester,
    List<int> values,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        thoughtId = await dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 'Before the exam',
          anxiousThought: 'I will fail',
          rating: values.first,
          now: _at(0),
        );
        for (var i = 1; i < values.length; i++) {
          await dao.addRating(
            thoughtId: thoughtId,
            value: values[i],
            now: _at(i),
          );
        }
      },
    );
    final context = app.router.routerDelegate.navigatorKey.currentContext!;
    showRatingHistorySheet(context, thoughtId: thoughtId);
    await app.settle();
    return app;
  }

  Finder circleWith(int value) => find.ancestor(
    of: find.descendant(
      of: find.byType(RatingHistorySheet),
      matching: find.text('$value'),
    ),
    matching: find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).shape == BoxShape.circle,
    ),
  );

  // TD-026
  testWidgets('opens a sheet titled Belief rating history', (tester) async {
    await openSheet(tester, [7, 4]);

    expect(find.byType(RatingHistorySheet), findsOneWidget);
    expect(find.text('Belief rating history'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  // TD-027
  testWidgets('the latest rating is on top', (tester) async {
    await openSheet(tester, [7, 4]);

    expect(
      tester.getTopLeft(circleWith(4).first).dy,
      lessThan(tester.getTopLeft(circleWith(7).first).dy),
    );
  });

  // TD-028
  testWidgets('a row shows a circle with the rating and its date and time', (
    tester,
  ) async {
    await openSheet(tester, [8, 4, 2]);

    Finder dateText(int i) => find.descendant(
      of: find.byType(RatingHistorySheet),
      matching: find.text(formatThoughtDate(_at(i))),
    );
    for (var i = 0; i < 3; i++) {
      expect(dateText(i), findsOneWidget);
    }
    final circle = tester.getCenter(circleWith(4).first);
    final date = tester.getCenter(dateText(1));
    expect(date.dx, greaterThan(circle.dx));
    expect((date.dy - circle.dy).abs(), lessThan(2));
  });

  // TD-039
  testWidgets('the circles are plain: the same look for a low and a high '
      'rating', (tester) async {
    await openSheet(tester, [9, 2]);

    final theme = buildAppTheme().colorScheme;
    for (final value in [9, 2]) {
      final look =
          tester.widget<Container>(circleWith(value).first).decoration!
              as BoxDecoration;
      expect(look.color, theme.surface, reason: '$value');
      expect((look.border! as Border).top.color, theme.outline);
    }
  });

  testWidgets('each row is read as its value and date', (tester) async {
    final handle = tester.ensureSemantics();
    await openSheet(tester, [7, 4]);

    expect(
      find.bySemanticsLabel('Belief rating 4, ${formatThoughtDate(_at(1))}'),
      findsOneWidget,
    );
    handle.dispose();
  });

  // TD-029
  testWidgets('an upward arrow joins each pair of circles', (tester) async {
    await openSheet(tester, [8, 6, 3]);

    expect(find.byIcon(Icons.arrow_upward), findsNWidgets(2));
    // Each arrow sits between two circles, under the same column.
    final newest = tester.getRect(circleWith(3).first);
    final middle = tester.getRect(circleWith(6).first);
    final arrow = tester.getCenter(find.byIcon(Icons.arrow_upward).first);
    expect(arrow.dy, greaterThan(newest.bottom));
    expect(arrow.dy, lessThan(middle.top));
    expect(arrow.dx, closeTo(newest.center.dx, 1));
  });

  // TD-030
  testWidgets('one rating shows one circle and no arrow', (tester) async {
    await openSheet(tester, [8]);

    expect(circleWith(8), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward), findsNothing);
  });

  // TD-031
  group('closes', () {
    testWidgets('by tapping outside it', (tester) async {
      final app = await openSheet(tester, [7, 4]);

      await tester.tapAt(const Offset(400, 20));
      await app.settle();

      expect(find.byType(RatingHistorySheet), findsNothing);
    });

    testWidgets('by swiping it down', (tester) async {
      final app = await openSheet(tester, [7, 4]);

      await tester.fling(
        find.text('Belief rating history'),
        const Offset(0, 900),
        2000,
      );
      await app.settle();

      expect(find.byType(RatingHistorySheet), findsNothing);
    });

    testWidgets('by going back', (tester) async {
      final app = await openSheet(tester, [7, 4]);

      await tester.binding.handlePopRoute();
      await app.settle();

      expect(find.byType(RatingHistorySheet), findsNothing);
    });
  });

  // TD-032
  testWidgets('a rating added while it is open appears on top', (tester) async {
    final app = await openSheet(tester, [7, 4]);

    await tester.runAsync(
      () => app.dao.addRating(thoughtId: thoughtId, value: 1, now: _at(5)),
    );
    await app.settle();

    expect(
      tester.getTopLeft(circleWith(1).first).dy,
      lessThan(tester.getTopLeft(circleWith(4).first).dy),
    );
    expect(find.byIcon(Icons.arrow_upward), findsNWidgets(2));
  });

  testWidgets('a long history scrolls', (tester) async {
    tester.view.physicalSize = const Size(800, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        thoughtId = await dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 's',
          anxiousThought: 't',
          rating: 9,
          now: _at(0),
        );
        for (var i = 1; i < 12; i++) {
          await dao.addRating(thoughtId: thoughtId, value: i % 10, now: _at(i));
        }
      },
    );
    showRatingHistorySheet(
      app.router.routerDelegate.navigatorKey.currentContext!,
      thoughtId: thoughtId,
    );
    await app.settle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsWidgets);
  });
}

/// The moment of the [i]th rating: a fixed time, one minute apart.
int _at(int i) => DateTime(2026, 12, 8, 18, 40 + i).millisecondsSinceEpoch;
