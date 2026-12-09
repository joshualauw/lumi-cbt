import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/screens/new_thought_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';
import '../../../helpers/priority_helpers.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

Finder _field(String label) => find.widgetWithText(TextField, label);

Future<ThoughtsTestApp> _openCapture(WidgetTester tester) async {
  // Tall enough for the whole form above the bottom bar.
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = await ThoughtsTestApp.pump(tester);
  app.router.push('/thoughts/new');
  await app.settle();
  expect(find.byType(NewThoughtScreen), findsOneWidget);
  return app;
}

Future<void> _fill(WidgetTester tester) async {
  await tester.enterText(_field('Situation'), 'Before the exam');
  await tester.enterText(_field('Anxious thought'), 'I will fail');
  await choosePriority(tester);
}

/// Chooses a rating by dragging the slider to its right end (10).
Future<void> _chooseRating(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(Slider));
  await tester.drag(find.byType(Slider), const Offset(1000, 0));
  await tester.pump();
}

Future<void> _save(ThoughtsTestApp app) async {
  await app.tester.ensureVisible(find.text('Save'));
  await app.tester.tap(find.text('Save'));
  await app.settle();
}

void main() {
  // TC-001, TC-006
  testWidgets('saving stores the thought with the chosen rating', (
    tester,
  ) async {
    final app = await _openCapture(tester);
    await _fill(tester);
    await _chooseRating(tester);

    await _save(app);

    final saved = await app.thoughts();
    expect(saved, hasLength(1));
    expect(saved.single.situation, 'Before the exam');
    expect(saved.single.anxiousThought, 'I will fail');
    expect(saved.single.currentRating, 10);
    expect(await app.ratingCount(), 1);
    expect(find.byType(NewThoughtScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
  });

  // TC-046, TC-047
  testWidgets('there is no date field and the date is when it was saved', (
    tester,
  ) async {
    final app = await _openCapture(tester);

    expect(find.text('When it happened'), findsNothing);
    expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);

    await _fill(tester);
    await _chooseRating(tester);
    final before = DateTime.now().millisecondsSinceEpoch;
    await _save(app);

    // The first rating and the thought share the moment it was saved.
    final saved = (await app.thoughts()).single;
    expect(saved.createdAt, greaterThanOrEqualTo(before - 60000));
    final ratings = await tester.runAsync(
      () => app.db.select(app.db.beliefRatings).get(),
    );
    expect(ratings!.single.createdAt, saved.createdAt);
  });

  // TC-017
  testWidgets('the form opens with no rating chosen', (tester) async {
    await _openCapture(tester);

    expect(find.text('Move the slider to choose a rating'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).label, isNull);
    expect(find.text('Choose a rating'), findsNothing);
  });

  // TC-016
  testWidgets('saving without a rating shows an error and stores nothing', (
    tester,
  ) async {
    final app = await _openCapture(tester);
    await _fill(tester);

    await _save(app);

    expect(find.text('Choose a rating'), findsOneWidget);
    expect(find.byType(NewThoughtScreen), findsOneWidget);
    expect(await app.thoughts(), isEmpty);
    expect(await app.ratingCount(), 0);
  });

  // TC-002, TC-003
  testWidgets('a missing field shows its error and saves nothing', (
    tester,
  ) async {
    final app = await _openCapture(tester);
    await tester.enterText(_field('Situation'), 'Before the exam');
    await _chooseRating(tester);

    await _save(app);

    expect(find.text('Write the thought'), findsOneWidget);
    expect(find.byType(NewThoughtScreen), findsOneWidget);
    expect(await app.thoughts(), isEmpty);
  });

  // TC-007
  testWidgets('leaving without saving stores nothing', (tester) async {
    final app = await _openCapture(tester);
    await _fill(tester);

    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.byType(NewThoughtScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect(await app.thoughts(), isEmpty);

    app.router.push('/thoughts/new');
    await app.settle();
    await _fill(tester);
    await tester.binding.handlePopRoute();
    await app.settle();

    expect(find.byType(NewThoughtScreen), findsNothing);
    expect(await app.thoughts(), isEmpty);
  });

  // TC-034
  testWidgets('asks how much attention the thought deserves', (tester) async {
    await _openCapture(tester);

    expect(
      find.text('How much attention does this thought deserve?'),
      findsOneWidget,
    );
    expect(find.text('Low'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
  });

  // TC-038
  testWidgets('saving without a priority shows an error and stores nothing', (
    tester,
  ) async {
    final app = await _openCapture(tester);
    await tester.enterText(_field('Situation'), 'Before the exam');
    await tester.enterText(_field('Anxious thought'), 'I will fail');
    await _chooseRating(tester);

    await _save(app);

    expect(find.text('Choose a priority'), findsOneWidget);
    expect(find.byType(NewThoughtScreen), findsOneWidget);
    expect(await app.thoughts(), isEmpty);
  });

  // TC-039
  testWidgets('saving stores the chosen priority', (tester) async {
    final app = await _openCapture(tester);
    await _fill(tester);
    await choosePriority(tester, 'High');
    await _chooseRating(tester);

    await _save(app);

    expect((await app.thoughts()).single.priority, ThoughtPriority.high);
  });
}
