import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/widgets/priority_flag.dart';
import 'package:lumi_cbt/features/thoughts/widgets/thought_row.dart';
import 'package:lumi_cbt/theme/priority_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

Future<int> _seed(
  ThoughtsDao dao,
  ThoughtPriority? priority, {
  String thought = 'I will fail',
  int happenedAt = 1000,
}) async {
  final id = await dao.createThought(
    priority: priority ?? ThoughtPriority.medium,
    situation: 'Before the exam',
    anxiousThought: thought,
    rating: 7,
    happenedAt: happenedAt,
    now: 1000,
  );
  if (priority == null) {
    await dao.attachedDatabase.customStatement(
      'UPDATE thoughts SET priority = NULL WHERE id = $id',
    );
  }
  return id;
}

Future<ThoughtsTestApp> _pump(WidgetTester tester, ThoughtPriority? priority) {
  return ThoughtsTestApp.pump(tester, seed: (dao) => _seed(dao, priority));
}

Color _flagColor(WidgetTester tester) {
  final icon = find.descendant(
    of: find.byType(PriorityFlag),
    matching: find.byType(Icon),
  );
  return tester.widget<Icon>(icon).color!;
}

final _menuButton = find.byType(PopupMenuButton<ThoughtAction>);

void main() {
  // TL-035, TL-036, TL-037
  testWidgets('the card shows a flag colored by its priority', (tester) async {
    for (final (priority, color) in [
      (ThoughtPriority.high, priorityHighColor),
      (ThoughtPriority.medium, priorityMediumColor),
      (ThoughtPriority.low, priorityLowColor),
    ]) {
      await _pump(tester, priority);
      expect(find.byType(PriorityFlag), findsOneWidget);
      expect(_flagColor(tester), color);
      await tester.pumpWidget(const SizedBox());
    }
  });

  // TL-038
  testWidgets('a thought with no priority shows no flag', (tester) async {
    await _pump(tester, null);

    expect(find.text('I will fail'), findsOneWidget);
    expect(find.byType(PriorityFlag), findsNothing);
  });

  // TL-039
  testWidgets('the flag sits below the ellipsis button, which stays 48dp', (
    tester,
  ) async {
    await _pump(tester, ThoughtPriority.high);

    final button = tester.getRect(_menuButton);
    final flag = tester.getRect(find.byType(PriorityFlag));
    expect(flag.top, greaterThanOrEqualTo(button.bottom));
    expect((flag.center.dx - button.center.dx).abs(), lessThan(1));
    expect(button.width, greaterThanOrEqualTo(48));
    expect(button.height, greaterThanOrEqualTo(48));
  });

  // TL-041
  testWidgets('the card is read with its priority', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, ThoughtPriority.high);

    expect(
      find.bySemanticsLabel(RegExp(r'Belief rating 7\. Priority high\.')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the card has no priority words without a priority', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, null);

    expect(find.bySemanticsLabel(RegExp('Priority')), findsNothing);
    handle.dispose();
  });

  // TL-042
  testWidgets('tapping the flag opens the detail', (tester) async {
    final app = await _pump(tester, ThoughtPriority.low);

    await tester.tap(find.byType(PriorityFlag));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
  });

  // TL-043
  testWidgets('a later low thought is listed above an earlier high one', (
    tester,
  ) async {
    await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        await _seed(
          dao,
          ThoughtPriority.high,
          thought: 'Earlier',
          happenedAt: 1000,
        );
        await _seed(
          dao,
          ThoughtPriority.low,
          thought: 'Later',
          happenedAt: 2000,
        );
      },
    );

    expect(
      tester.getTopLeft(find.text('Later')).dy,
      lessThan(tester.getTopLeft(find.text('Earlier')).dy),
    );
  });

  // TL-044
  testWidgets('the list offers no sort or filter by priority', (tester) async {
    await _pump(tester, ThoughtPriority.high);

    expect(find.byIcon(Icons.sort), findsNothing);
    expect(find.byIcon(Icons.filter_list), findsNothing);
    expect(find.textContaining('Sort'), findsNothing);
    expect(find.textContaining('Filter'), findsNothing);
  });

  // TD-015
  testWidgets('the detail shows nothing about priority', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await _pump(tester, ThoughtPriority.high);

    await tester.tap(find.text('I will fail'));
    await app.settle();

    expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    expect(find.byType(PriorityFlag), findsNothing);
    expect(find.textContaining('riority'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('riority')), findsNothing);
    expect(find.byIcon(Icons.flag), findsNothing);
    handle.dispose();
  });
}
