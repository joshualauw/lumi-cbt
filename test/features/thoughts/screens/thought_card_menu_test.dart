import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/logic/thought_delete.dart';
import 'package:lumi_cbt/features/thoughts/screens/edit_thought_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/widgets/belief_gauge.dart';
import 'package:lumi_cbt/features/thoughts/widgets/thought_row.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:lumi_cbt/theme/belief_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

final _menuButton = find.byType(PopupMenuButton<ThoughtAction>);

Future<(ThoughtsTestApp, int)> _pumpWithOneThought(WidgetTester tester) async {
  late int id;
  final app = await ThoughtsTestApp.pump(
    tester,
    seed: (dao) async {
      id = await dao.createThought(
        priority: ThoughtPriority.medium,
        situation: 'Before the exam',
        anxiousThought: 'I will fail',
        rating: 7,
        now: 1000,
      );
    },
  );
  return (app, id);
}

Future<void> _openMenu(ThoughtsTestApp app) async {
  await app.tester.tap(_menuButton.first);
  await app.settle();
}

Future<void> _choose(ThoughtsTestApp app, String label) async {
  await _openMenu(app);
  await app.tester.tap(find.text(label));
  await app.settle();
}

String _location(ThoughtsTestApp app) =>
    app.router.routerDelegate.currentConfiguration.last.matchedLocation;

void main() {
  // TL-024
  testWidgets('tapping a card opens its detail', (tester) async {
    final (app, id) = await _pumpWithOneThought(tester);

    await tester.tap(find.text('I will fail'));
    await app.settle();

    expect(_location(app), '/thoughts/$id');
    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
  });

  // TL-026
  testWidgets('tapping the ellipsis opens the menu, not the detail', (
    tester,
  ) async {
    final (app, _) = await _pumpWithOneThought(tester);

    await _openMenu(app);

    expect(find.text('Edit'), findsOneWidget);
    expect(find.byType(ThoughtDetailScreen), findsNothing);
    expect(_location(app), '/thoughts');
  });

  // TL-016
  testWidgets('every card has an ellipsis button', (tester) async {
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        await dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 's1',
          anxiousThought: 'First',
          rating: 1,
          now: 1000,
        );
        await dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 's2',
          anxiousThought: 'Second',
          rating: 2,
          now: 2000,
        );
      },
    );

    expect(_menuButton, findsNWidgets(2));
    expect(find.byIcon(Icons.more_vert), findsNWidgets(2));
    expect(app.tester.widgetList(find.byType(ThoughtRow)), hasLength(2));
  });

  // TL-021
  testWidgets('the ellipsis button is at least 48dp wide and tall', (
    tester,
  ) async {
    await _pumpWithOneThought(tester);

    final size = tester.getSize(_menuButton);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  // TL-017, DA-002
  testWidgets('the menu lists Edit, Rescore and Delete with their icons', (
    tester,
  ) async {
    final (app, _) = await _pumpWithOneThought(tester);

    await _openMenu(app);

    final edit = tester.getTopLeft(find.text('Edit')).dy;
    final rescore = tester.getTopLeft(find.text('Rescore')).dy;
    final delete = tester.getTopLeft(find.text('Delete')).dy;
    expect(edit, lessThan(rescore));
    expect(rescore, lessThan(delete));
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.byIcon(deleteIcon), findsOneWidget);
    // The trash icon sits beside the Delete label.
    expect(
      (tester.getCenter(find.byIcon(deleteIcon)).dy -
              tester.getCenter(find.text('Delete')).dy)
          .abs(),
      lessThan(8),
    );
  });

  // TL-018
  testWidgets('Edit opens the edit form with that thought', (tester) async {
    final (app, id) = await _pumpWithOneThought(tester);

    await _choose(app, 'Edit');

    expect(_location(app), '/thoughts/$id/edit');
    expect(find.byType(EditThoughtScreen), findsOneWidget);
    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
  });

  // TL-025
  testWidgets('Rescore opens the dialog and saving stays on the list', (
    tester,
  ) async {
    final (app, _) = await _pumpWithOneThought(tester);

    await _choose(app, 'Rescore');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('How strongly do you believe it now?'), findsOneWidget);

    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await app.settle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(_location(app), '/thoughts');
    expect((await app.thoughts()).single.currentRating, 1);
    expect(await app.ratingCount(), 2);
    expect(
      find.descendant(of: find.byType(BeliefGauge), matching: find.text('1')),
      findsOneWidget,
    );
    final painter =
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(BeliefGauge),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as BeliefGaugePainter;
    expect(painter.color, beliefLowRingColor);
    expect(find.textContaining('→'), findsNothing);
  });

  // TL-058
  testWidgets('the card spoken label includes the belief rating and band', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpWithOneThought(tester);

    expect(
      find.bySemanticsLabel(
        RegExp(
          r'Belief rating 7 out of 10, Manageable\. '
          r'Before the exam\. I will fail\. ',
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  // TL-051
  testWidgets('a rescored thought shows its latest rating on the detail', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final (app, _) = await _pumpWithOneThought(tester);
    await _choose(app, 'Rescore');
    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await app.settle();

    await tester.tap(find.text('I will fail'));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(
      find.bySemanticsLabel('Belief rating 1 out of 10, Comfortable'),
      findsOneWidget,
    );
    handle.dispose();
  });

  // TL-020
  testWidgets('Delete asks first and the thought stays until confirmed', (
    tester,
  ) async {
    final (app, _) = await _pumpWithOneThought(tester);

    await _choose(app, 'Delete');

    expect(find.text(deleteThoughtTitle), findsOneWidget);
    expect(find.text(deleteThoughtMessage), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(await app.thoughts(), hasLength(1));
    expect(find.text('I will fail'), findsOneWidget);
  });

  // TC-012
  testWidgets('confirming Delete removes the thought and its ratings', (
    tester,
  ) async {
    final (app, _) = await _pumpWithOneThought(tester);

    await _choose(app, 'Delete');
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(find.text('I will fail'), findsNothing);
    expect(await app.thoughts(), isEmpty);
    expect(await app.ratingCount(), 0);
  });

  // TC-013
  testWidgets('cancelling Delete keeps the thought', (tester) async {
    final (app, _) = await _pumpWithOneThought(tester);

    await _choose(app, 'Delete');
    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.text(deleteThoughtTitle), findsNothing);
    expect(find.text('I will fail'), findsOneWidget);
    expect(await app.thoughts(), hasLength(1));
  });

  // DA-007
  testWidgets('the menu and the edit page show the same confirmation', (
    tester,
  ) async {
    final (app, id) = await _pumpWithOneThought(tester);

    await _choose(app, 'Delete');
    expect(find.text(deleteThoughtTitle), findsOneWidget);
    expect(find.text(deleteThoughtMessage), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await app.settle();

    app.router.push('/thoughts/$id/edit');
    await app.settle();
    await tester.tap(find.byIcon(deleteIcon));
    await app.settle();
    expect(find.text(deleteThoughtTitle), findsOneWidget);
    expect(find.text(deleteThoughtMessage), findsOneWidget);
  });

  // DA-003
  testWidgets('the capture form has nothing to delete, so no trash icon', (
    tester,
  ) async {
    final app = await ThoughtsTestApp.pump(tester);

    app.router.push('/thoughts/new');
    await app.settle();

    expect(find.byIcon(deleteIcon), findsNothing);
  });
}
