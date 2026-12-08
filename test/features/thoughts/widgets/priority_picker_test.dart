import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/thoughts/widgets/priority_picker.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester, {
  ThoughtPriority? value,
  ValueChanged<ThoughtPriority>? onChanged,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: PriorityPicker(value: value, onChanged: onChanged ?? (_) {}),
      ),
    ),
  );
}

Border _border(WidgetTester tester, String label) {
  final box = find.ancestor(
    of: find.text(label),
    matching: find.byType(Container),
  );
  final decoration = tester.widget<Container>(box.first).decoration!;
  return (decoration as BoxDecoration).border! as Border;
}

void main() {
  // TC-033
  testWidgets('shows Low, Medium and High side by side, at least 48dp tall', (
    tester,
  ) async {
    await _pump(tester);

    final low = tester.getRect(find.text('Low'));
    final medium = tester.getRect(find.text('Medium'));
    final high = tester.getRect(find.text('High'));
    expect(low.right, lessThan(medium.left));
    expect(medium.right, lessThan(high.left));
    expect(low.center.dy, medium.center.dy);
    expect(medium.center.dy, high.center.dy);
    for (final label in ['Low', 'Medium', 'High']) {
      final box = find.ancestor(
        of: find.text(label),
        matching: find.byType(Container),
      );
      expect(tester.getSize(box.first).height, greaterThanOrEqualTo(48));
    }
  });

  // TC-035
  testWidgets('with no value, no box is chosen', (tester) async {
    await _pump(tester);

    final primary = buildAppTheme().colorScheme.primary;
    for (final label in ['Low', 'Medium', 'High']) {
      expect(_border(tester, label).top.color, isNot(primary));
    }
  });

  // TC-036
  testWidgets('the chosen box has a green border and highlighted text', (
    tester,
  ) async {
    await _pump(tester, value: ThoughtPriority.medium);

    final primary = buildAppTheme().colorScheme.primary;
    expect(_border(tester, 'Medium').top.color, primary);
    expect(tester.widget<Text>(find.text('Medium')).style!.color, primary);
    expect(_border(tester, 'Low').top.color, isNot(primary));
    expect(_border(tester, 'High').top.color, isNot(primary));
  });

  // TC-036
  testWidgets('the chosen box says it is selected to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, value: ThoughtPriority.high);

    expect(
      tester.getSemantics(find.bySemanticsLabel('High')),
      matchesSemantics(
        label: 'High',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  // TC-037
  testWidgets('tapping a box reports it, and another tap changes the choice', (
    tester,
  ) async {
    ThoughtPriority? value;
    late StateSetter set;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return PriorityPicker(
                value: value,
                onChanged: (next) => set(() => value = next),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Medium'));
    await tester.pump();
    expect(value, ThoughtPriority.medium);

    await tester.tap(find.text('High'));
    await tester.pump();
    expect(value, ThoughtPriority.high);
    final primary = buildAppTheme().colorScheme.primary;
    expect(_border(tester, 'High').top.color, primary);
    expect(_border(tester, 'Medium').top.color, isNot(primary));
  });
}
