import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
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
    expect(find.text('6 December 2026'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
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
