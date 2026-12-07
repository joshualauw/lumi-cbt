import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/screens/edit_thought_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

Finder _field(String label) => find.widgetWithText(TextField, label);

Future<(ThoughtsTestApp, int)> _openEdit(WidgetTester tester) async {
  late int id;
  final app = await ThoughtsTestApp.pump(
    tester,
    seed: (dao) async {
      id = await dao.createThought(
        situation: 'Old situation',
        anxiousThought: 'Old thought',
        rating: 6,
        now: 1000,
      );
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

  // TC-008
  testWidgets('saving new text keeps the same rating', (tester) async {
    final (app, _) = await _openEdit(tester);

    await tester.enterText(_field('Anxious thought'), 'New thought');
    await _save(app);

    final saved = (await app.thoughts()).single;
    expect(saved.anxiousThought, 'New thought');
    expect(saved.situation, 'Old situation');
    expect(saved.currentRating, 6);
    expect(await app.ratingCount(), 1);
    expect(find.byType(EditThoughtScreen), findsNothing);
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
  testWidgets('leaving without saving keeps the old text', (tester) async {
    final (app, _) = await _openEdit(tester);

    await tester.enterText(_field('Situation'), 'Changed my mind');
    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.byType(EditThoughtScreen), findsNothing);
    expect((await app.thoughts()).single.situation, 'Old situation');
  });

  testWidgets('an unknown thought closes the screen', (tester) async {
    final app = await ThoughtsTestApp.pump(tester);

    app.router.push('/thoughts/999/edit');
    await app.settle();

    expect(find.byType(EditThoughtScreen), findsNothing);
    expect(find.byType(ThoughtsScreen), findsOneWidget);
  });
}
