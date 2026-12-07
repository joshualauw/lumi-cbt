import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:lumi_cbt/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

Future<ThoughtsTestApp> _pumpWithOneThought(WidgetTester tester) {
  return ThoughtsTestApp.pump(
    tester,
    seed: (dao) async {
      await dao.createThought(
        situation: 'Before the exam',
        anxiousThought: 'I will fail',
        rating: 7,
        now: DateTime(2026, 12, 6, 12).millisecondsSinceEpoch,
      );
    },
  );
}

Future<void> _openDetail(ThoughtsTestApp app) async {
  await app.tester.tap(find.text('I will fail'));
  await app.settle();
}

Finder _inDialog(String text) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

void main() {
  // TL-009
  testWidgets('tapping a row opens the detail with all four fields', (
    tester,
  ) async {
    final app = await _pumpWithOneThought(tester);

    await _openDetail(app);

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(find.text('Situation'), findsOneWidget);
    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('Anxious thought'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text('Belief rating'), findsOneWidget);
    expect(find.text('7 / 10'), findsOneWidget);
    expect(find.text('Captured'), findsOneWidget);
    expect(find.text('06/12/2026 12:00'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  // TL-009
  testWidgets('Edit is above Delete, small and centered, with room around', (
    tester,
  ) async {
    final app = await _pumpWithOneThought(tester);
    await _openDetail(app);

    final edit = tester.getRect(find.widgetWithText(FilledButton, 'Edit'));
    final delete = tester.getRect(
      find.widgetWithText(OutlinedButton, 'Delete'),
    );

    // Stacked: Edit on top, Delete below, same width.
    expect(edit.bottom, lessThan(delete.top));
    expect(edit.width, delete.width);

    // Not full width: narrower than the detail's content area, and centered
    // in it.
    final scroll = tester.getRect(find.byType(SingleChildScrollView));
    final contentWidth = scroll.width - 2 * Spacing.lg;
    expect(edit.width, lessThan(contentWidth));
    expect(edit.width, greaterThanOrEqualTo(contentWidth * 0.75 - 0.5));
    expect(edit.center.dx, closeTo(scroll.center.dx, 0.5));
    expect(delete.center.dx, closeTo(scroll.center.dx, 0.5));

    // Small: 48 high, the smallest that meets the touch target.
    expect(edit.height, closeTo(48, 0.5));
    expect(delete.height, closeTo(48, 0.5));

    // Gap between the buttons, and a bigger gap between the details and Edit
    // than between two details.
    final betweenButtons = delete.top - edit.bottom;
    expect(betweenButtons, greaterThan(0));

    final situationValue = tester.getRect(find.text('Before the exam'));
    final thoughtLabel = tester.getRect(find.text('Anxious thought'));
    final betweenDetails = thoughtLabel.top - situationValue.bottom;
    final lastValue = tester.getRect(find.text('06/12/2026 12:00'));
    final aboveEdit = edit.top - lastValue.bottom;
    expect(aboveEdit, greaterThan(betweenDetails));
    expect(aboveEdit, greaterThan(betweenButtons));
  });

  // TL-009
  testWidgets('detail text and button labels use the normal sizes', (
    tester,
  ) async {
    final app = await _pumpWithOneThought(tester);
    await _openDetail(app);

    final theme = Theme.of(tester.element(find.byType(ThoughtDetailScreen)));
    final value = tester.widget<Text>(find.text('I will fail'));
    expect(value.style!.fontSize, theme.textTheme.bodyLarge!.fontSize);
    final label = tester.widget<Text>(find.text('Situation'));
    expect(label.style!.fontSize, theme.textTheme.labelMedium!.fontSize);

    double labelSize(String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style.fontSize!;
    final defaultButtonSize = theme.textTheme.labelLarge!.fontSize!;
    expect(labelSize('Edit'), defaultButtonSize);
    expect(labelSize('Delete'), defaultButtonSize);
  });

  // TL-010
  testWidgets('leaving the detail shows the list again', (tester) async {
    final app = await _pumpWithOneThought(tester);
    await _openDetail(app);

    await tester.pageBack();
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
  });

  // TC-012
  testWidgets('a confirmed delete removes the thought from the list', (
    tester,
  ) async {
    final app = await _pumpWithOneThought(tester);
    await _openDetail(app);

    await tester.tap(find.text('Delete'));
    await app.settle();
    expect(find.text('Delete this thought?'), findsOneWidget);
    await tester.tap(_inDialog('Delete'));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect(find.text('I will fail'), findsNothing);
    expect(await app.thoughts(), isEmpty);
    expect(await app.ratingCount(), 0);
  });

  // TC-013
  testWidgets('a cancelled delete keeps the thought', (tester) async {
    final app = await _pumpWithOneThought(tester);
    await _openDetail(app);

    await tester.tap(find.text('Delete'));
    await app.settle();
    await tester.tap(_inDialog('Cancel'));
    await app.settle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(await app.thoughts(), hasLength(1));

    await tester.pageBack();
    await app.settle();
    expect(find.text('I will fail'), findsOneWidget);
  });

  testWidgets('an unknown thought closes the detail', (tester) async {
    final app = await ThoughtsTestApp.pump(tester);

    app.router.push('/thoughts/999');
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
  });
}
