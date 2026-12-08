import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/thoughts/widgets/priority_flag.dart';
import 'package:lumi_cbt/theme/priority_colors.dart';
import 'package:material_ui/material_ui.dart';

Icon _icon(WidgetTester tester) => tester.widget<Icon>(find.byType(Icon));

Future<void> _pump(WidgetTester tester, ThoughtPriority priority) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: PriorityFlag(priority: priority)),
    ),
  );
}

void main() {
  // TL-035, TL-036, TL-037
  testWidgets('is red for high, yellow for medium and blue for low', (
    tester,
  ) async {
    await _pump(tester, ThoughtPriority.high);
    expect(_icon(tester).color, priorityHighColor);

    await _pump(tester, ThoughtPriority.medium);
    expect(_icon(tester).color, priorityMediumColor);

    await _pump(tester, ThoughtPriority.low);
    expect(_icon(tester).color, priorityLowColor);
  });

  // TL-040
  testWidgets('uses the same flag shape and size for every level', (
    tester,
  ) async {
    final shapes = <(IconData?, double?)>{};
    for (final priority in ThoughtPriority.values) {
      await _pump(tester, priority);
      shapes.add((_icon(tester).icon, _icon(tester).size));
    }

    expect(shapes, hasLength(1));
  });

  testWidgets('is decorative: not tappable and hidden from screen readers', (
    tester,
  ) async {
    await _pump(tester, ThoughtPriority.high);

    expect(find.byType(InkWell), findsNothing);
    expect(find.byType(GestureDetector), findsNothing);
    expect(
      find.descendant(
        of: find.byType(PriorityFlag),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
  });
}
