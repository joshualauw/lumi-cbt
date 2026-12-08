import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/screens/edit_thought_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:lumi_cbt/features/thoughts/widgets/rating_history_card.dart';
import 'package:lumi_cbt/features/thoughts/widgets/thought_quote_card.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:lumi_cbt/shared/edit_action.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

int _ms(int day, int hour, int minute) =>
    DateTime(2026, 12, day, hour, minute).millisecondsSinceEpoch;

void main() {
  late int id;

  /// Opens a thought's detail on top of the list. The thought happened on
  /// 5 December, was rated 7 on the 6th and, with [rescored], 4 on the 8th.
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
          happenedAt: _ms(5, 21, 0),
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

  Finder inHistory(Finder matching) =>
      find.descendant(of: find.byType(RatingHistoryCard), matching: matching);

  // TD-001
  testWidgets('a grey card shows the situation, thought and when', (
    tester,
  ) async {
    await openDetail(tester);

    final card = find.byType(ThoughtQuoteCard);
    expect(card, findsOneWidget);
    for (final text in [
      'At the party',
      'Nobody likes me',
      '05/12/2026 21:00',
    ]) {
      expect(
        find.descendant(of: card, matching: find.text(text)),
        findsOneWidget,
      );
    }
  });

  // TD-002, TD-003
  testWidgets('ratings are listed newest first, each value and time', (
    tester,
  ) async {
    await openDetail(tester);

    expect(find.byType(RatingHistoryCard), findsNWidgets(2));
    final newest = tester.getTopLeft(inHistory(find.text('4'))).dy;
    final oldest = tester.getTopLeft(inHistory(find.text('7'))).dy;
    expect(newest, lessThan(oldest));
    expect(inHistory(find.text('08/12/2026 18:40')), findsOneWidget);
    expect(inHistory(find.text('06/12/2026 21:05')), findsOneWidget);
    expect(find.textContaining('/10'), findsNothing);
  });

  // TD-004
  testWidgets('a thought with only its capture rating lists that one', (
    tester,
  ) async {
    await openDetail(tester, rescored: false);

    expect(find.byType(RatingHistoryCard), findsOneWidget);
    expect(inHistory(find.text('7')), findsOneWidget);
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

  // TD-013
  testWidgets('Rescore sits on the Belief ratings row', (tester) async {
    await openDetail(tester);

    final title = tester.getCenter(find.text('Belief ratings'));
    final button = tester.getCenter(
      find.widgetWithText(FilledButton, 'Rescore'),
    );
    expect((title.dy - button.dy).abs(), lessThan(8));
    expect(button.dx, greaterThan(title.dx));
  });

  // TD-014
  testWidgets('a rescore saved here stays on the detail, newest first', (
    tester,
  ) async {
    final app = await openDetail(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Rescore'));
    await app.settle();
    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(find.byType(RatingHistoryCard), findsNWidgets(3));
    final newest = tester.getTopLeft(inHistory(find.text('0'))).dy;
    final previous = tester.getTopLeft(inHistory(find.text('4'))).dy;
    expect(newest, lessThan(previous));
  });
}
