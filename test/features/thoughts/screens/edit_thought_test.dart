import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/screens/edit_thought_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:lumi_cbt/features/thoughts/widgets/happened_at_field.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:lumi_cbt/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

import '../../../helpers/priority_helpers.dart';

Finder _field(String label) => find.widgetWithText(TextField, label);

int _march(int day, int hour, int minute) =>
    DateTime(2025, 3, day, hour, minute).millisecondsSinceEpoch;

Future<(ThoughtsTestApp, int)> _openEdit(
  WidgetTester tester, {
  int? happenedAt,
  ThoughtPriority? priority = ThoughtPriority.medium,
}) async {
  late int id;
  final app = await ThoughtsTestApp.pump(
    tester,
    seed: (dao) async {
      id = await dao.createThought(
        priority: priority ?? ThoughtPriority.medium,
        situation: 'Old situation',
        anxiousThought: 'Old thought',
        rating: 6,
        happenedAt: happenedAt,
        now: 1000,
      );
      if (priority == null) {
        await dao.attachedDatabase.customStatement(
          'UPDATE thoughts SET priority = NULL',
        );
      }
    },
  );
  app.router.push('/thoughts/$id/edit');
  await app.settle();
  expect(find.byType(EditThoughtScreen), findsOneWidget);
  return (app, id);
}

Future<void> _save(ThoughtsTestApp app) async {
  await app.tester.ensureVisible(find.text('Save'));
  await app.tester.tap(find.text('Save'));
  await app.settle();
}

void main() {
  // TC-010
  testWidgets('shows the saved text and no rating slider', (tester) async {
    await _openEdit(tester);

    expect(find.text('Old situation'), findsOneWidget);
    expect(find.text('Old thought'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
  });

  // TC-008, TC-018
  testWidgets('saving shows the list with the new text and the same rating', (
    tester,
  ) async {
    final (app, _) = await _openEdit(tester);

    await tester.enterText(_field('Anxious thought'), 'New thought');
    await _save(app);

    final saved = (await app.thoughts()).single;
    expect(saved.anxiousThought, 'New thought');
    expect(saved.situation, 'Old situation');
    expect(saved.currentRating, 6);
    expect(await app.ratingCount(), 1);
    expect(find.byType(EditThoughtScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect(find.text('New thought'), findsOneWidget);
    expect(find.text('Belief rating: 6'), findsOneWidget);
  });

  // TC-028
  testWidgets('shows the date and time the thought has', (tester) async {
    await _openEdit(tester, happenedAt: _march(4, 9, 15));

    expect(find.text('When it happened'), findsOneWidget);
    expect(find.text('04/03/2025 09:15'), findsOneWidget);
  });

  // TC-029, TC-030
  testWidgets('changing it updates the list and leaves the rest alone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (app, _) = await _openEdit(tester, happenedAt: _march(4, 9, 15));

    await tester.ensureVisible(find.byType(HappenedAtField));
    await tester.tap(find.byType(HappenedAtField));
    await tester.pumpAndSettle();
    // The picker opens on March 2025, where the thought's date is.
    await tester.tap(find.text('2'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _save(app);

    final saved = (await app.thoughts()).single;
    expect(saved.happenedAt, _march(2, 9, 15));
    expect(saved.situation, 'Old situation');
    expect(saved.anxiousThought, 'Old thought');
    expect(saved.currentRating, 6);
    // The save time and the rating history did not move.
    expect(saved.createdAt, 1000);
    final ratings = await tester.runAsync(
      () => app.db.select(app.db.beliefRatings).get(),
    );
    expect(ratings!.single.createdAt, 1000);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect(find.text('02/03/2025 09:15'), findsOneWidget);
  });

  // TC-019
  testWidgets('Save spans the full width of the content', (tester) async {
    await _openEdit(tester);

    final save = tester.getSize(find.widgetWithText(FilledButton, 'Save'));
    final content = tester.getSize(find.byType(SingleChildScrollView));
    expect(save.width, content.width - 2 * Spacing.lg);
  });

  // TC-009
  testWidgets('clearing a field shows an error and keeps the old text', (
    tester,
  ) async {
    final (app, _) = await _openEdit(tester);

    await tester.enterText(_field('Situation'), '   ');
    await _save(app);

    expect(find.text('Describe the situation'), findsOneWidget);
    expect(find.byType(EditThoughtScreen), findsOneWidget);
    expect((await app.thoughts()).single.situation, 'Old situation');
  });

  // TC-011
  testWidgets('leaving with the back arrow keeps the old text', (tester) async {
    final (app, _) = await _openEdit(tester);

    await tester.enterText(_field('Situation'), 'Changed my mind');
    await tester.tap(find.byType(BackButton));
    await app.settle();

    expect(find.byType(EditThoughtScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect((await app.thoughts()).single.situation, 'Old situation');
  });

  // TC-020
  testWidgets('the trash icon is at the top right of the app bar', (
    tester,
  ) async {
    await _openEdit(tester);

    final icon = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(deleteIcon),
    );
    expect(icon, findsOneWidget);
    final bar = tester.getRect(find.byType(AppBar));
    expect(tester.getCenter(icon).dx, greaterThan(bar.center.dx));
  });

  // TC-021
  testWidgets('confirming the trash icon deletes the thought and shows the '
      'list without it', (tester) async {
    final (app, _) = await _openEdit(tester);

    await tester.tap(find.byIcon(deleteIcon));
    await app.settle();
    expect(find.text('Delete this thought?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(await app.thoughts(), isEmpty);
    expect(await app.ratingCount(), 0);
    expect(find.byType(EditThoughtScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect(find.text('Old thought'), findsNothing);
  });

  // TC-022
  testWidgets('cancelling the trash icon keeps the thought and the typing', (
    tester,
  ) async {
    final (app, _) = await _openEdit(tester);
    await tester.enterText(_field('Situation'), 'Still typing this');

    await tester.tap(find.byIcon(deleteIcon));
    await app.settle();
    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.text('Delete this thought?'), findsNothing);
    expect(find.byType(EditThoughtScreen), findsOneWidget);
    expect(find.text('Still typing this'), findsOneWidget);
    expect((await app.thoughts()).single.situation, 'Old situation');
  });

  testWidgets('an unknown thought closes the screen', (tester) async {
    final app = await ThoughtsTestApp.pump(tester);

    app.router.push('/thoughts/999/edit');
    await app.settle();

    expect(find.byType(EditThoughtScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
  });

  // TC-041
  testWidgets('shows the saved priority as chosen', (tester) async {
    await _openEdit(tester, priority: ThoughtPriority.low);

    final primary = Theme.of(tester.element(find.text('Low')))
        .colorScheme
        .primary;
    expect(tester.widget<Text>(find.text('Low')).style!.color, primary);
    expect(tester.widget<Text>(find.text('High')).style!.color, isNot(primary));
  });

  // TC-042, TC-045
  testWidgets('changing the priority saves it and keeps text and rating', (
    tester,
  ) async {
    final (app, _) = await _openEdit(tester, priority: ThoughtPriority.low);

    await choosePriority(tester, 'High');
    await _save(app);

    final saved = (await app.thoughts()).single;
    expect(saved.priority, ThoughtPriority.high);
    expect(saved.situation, 'Old situation');
    expect(saved.anxiousThought, 'Old thought');
    expect(saved.currentRating, 6);
    expect(await app.ratingCount(), 1);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
  });

  // TC-043
  testWidgets('an older thought starts with none chosen and needs a choice', (
    tester,
  ) async {
    final (app, _) = await _openEdit(tester, priority: null);
    final primary = Theme.of(tester.element(find.text('Low')))
        .colorScheme
        .primary;
    for (final label in ['Low', 'Medium', 'High']) {
      expect(
        tester.widget<Text>(find.text(label)).style!.color,
        isNot(primary),
      );
    }

    await tester.enterText(_field('Anxious thought'), 'Changed');
    await _save(app);

    expect(find.text('Choose a priority'), findsOneWidget);
    expect(find.byType(EditThoughtScreen), findsOneWidget);
    final unchanged = (await app.thoughts()).single;
    expect(unchanged.anxiousThought, 'Old thought');
    expect(unchanged.priority, isNull);

    await choosePriority(tester, 'Medium');
    await _save(app);

    final saved = (await app.thoughts()).single;
    expect(saved.anxiousThought, 'Changed');
    expect(saved.priority, ThoughtPriority.medium);
  });
}
