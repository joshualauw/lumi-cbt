import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  /// Pumps the list with one thought rated [values] in that order.
  Future<ThoughtsTestApp> pumpRated(
    WidgetTester tester,
    List<int> values,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    return ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        final id = await dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 'Before the exam',
          anxiousThought: 'I will fail',
          rating: values.first,
          now: 1000,
        );
        for (final (i, value) in values.skip(1).indexed) {
          await dao.addRating(thoughtId: id, value: value, now: 2000 + i);
        }
      },
    );
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  final expand = find.widgetWithText(FilledButton, 'Expand');
  final collapse = find.widgetWithText(FilledButton, 'Collapse');

  // TL-027
  testWidgets('one rating shows alone, with no arrow and no button', (
    tester,
  ) async {
    await pumpRated(tester, [8]);

    expect(find.text('Belief rating: 8'), findsOneWidget);
    expect(find.textContaining('→'), findsNothing);
    expect(expand, findsNothing);
  });

  // TL-029
  testWidgets('two ratings show first and latest, with no button', (
    tester,
  ) async {
    await pumpRated(tester, [8, 4]);

    expect(find.text('Belief rating: 8 → 4'), findsOneWidget);
    expect(expand, findsNothing);
  });

  // TL-028
  testWidgets('four ratings show first and latest, with Expand', (
    tester,
  ) async {
    await pumpRated(tester, [8, 6, 10, 4]);

    expect(find.text('Belief rating: 8 → 4'), findsOneWidget);
    expect(expand, findsOneWidget);
  });

  // TL-030, TL-031, TL-032
  testWidgets('Expand shows every rating and Collapse returns, on the list', (
    tester,
  ) async {
    final app = await pumpRated(tester, [8, 6, 10, 4]);

    await tester.tap(expand);
    await app.settle();

    expect(find.text('Belief rating: 8 → 6 → 10 → 4'), findsOneWidget);
    expect(collapse, findsOneWidget);
    expect(find.byType(ThoughtDetailScreen), findsNothing);
    expect(location(app), '/thoughts');

    await tester.tap(collapse);
    await app.settle();

    expect(find.text('Belief rating: 8 → 4'), findsOneWidget);
    expect(expand, findsOneWidget);
    expect(find.byType(ThoughtDetailScreen), findsNothing);
    expect(location(app), '/thoughts');
  });

  // TL-021 rule for the toggle's touch target.
  testWidgets('the Expand button is at least 48dp tall and wide', (
    tester,
  ) async {
    await pumpRated(tester, [8, 6, 10, 4]);

    final size = tester.getSize(expand);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  // TL-033
  testWidgets('cards are collapsed after leaving and returning', (
    tester,
  ) async {
    final app = await pumpRated(tester, [8, 6, 10, 4]);
    await tester.tap(expand);
    await app.settle();

    app.router.go('/exercises');
    await app.settle();
    app.router.go('/thoughts');
    await app.settle();

    expect(find.text('Belief rating: 8 → 4'), findsOneWidget);
    expect(expand, findsOneWidget);
  });

  // TL-034
  testWidgets('a long chain wraps instead of being cut off', (tester) async {
    final app = await pumpRated(tester, [for (var i = 0; i < 30; i++) i % 11]);
    tester.view.physicalSize = const Size(360, 2400);
    await app.settle();

    await tester.tap(expand);
    await app.settle();

    final chain = find.textContaining('Belief rating: 0 → 1 → 2');
    expect(chain, findsOneWidget);
    final text = tester.widget<Text>(chain);
    expect(text.maxLines, isNull);
    expect(text.overflow, isNot(TextOverflow.ellipsis));
    final line = tester.getSize(find.text('I will fail')).height;
    expect(tester.getSize(chain).height, greaterThan(line * 1.5));
  });

  testWidgets('the card reads how the rating went', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpRated(tester, [8, 6, 10, 4]);

    expect(
      find.bySemanticsLabel(RegExp('Belief rating went from 8 to 4')),
      findsOneWidget,
    );
    handle.dispose();
  });
}
