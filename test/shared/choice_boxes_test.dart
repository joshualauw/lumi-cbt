import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/shared/choice_boxes.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

const _options = [
  ChoiceOption('a', 'In my control'),
  ChoiceOption('b', 'Partly'),
  ChoiceOption('c', 'Outside my control'),
];

Widget _app(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: child),
);

Border _border(WidgetTester tester, String label) {
  final box = find.ancestor(
    of: find.text(label),
    matching: find.byType(Container),
  );
  final decoration = tester.widget<Container>(box.first).decoration!;
  return (decoration as BoxDecoration).border! as Border;
}

void main() {
  final primary = buildAppTheme().colorScheme.primary;

  // TC-033
  testWidgets('shows one box per option, side by side, at least 48dp tall', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ChoiceBoxes<String>(options: _options, value: null, onChanged: (_) {}),
      ),
    );

    final rects = [
      for (final o in _options) tester.getRect(find.text(o.label)),
    ];
    expect(rects[0].right, lessThan(rects[1].left));
    expect(rects[1].right, lessThan(rects[2].left));
    for (final o in _options) {
      final box = find.ancestor(
        of: find.text(o.label),
        matching: find.byType(Container),
      );
      expect(tester.getSize(box.first).height, greaterThanOrEqualTo(48));
    }
  });

  // TC-035
  testWidgets('with no value none is chosen', (tester) async {
    await tester.pumpWidget(
      _app(
        ChoiceBoxes<String>(options: _options, value: null, onChanged: (_) {}),
      ),
    );

    for (final o in _options) {
      expect(_border(tester, o.label).top.color, isNot(primary));
    }
  });

  // TC-036, TC-037
  testWidgets('one box is chosen at a time, in the primary color', (
    tester,
  ) async {
    String? value;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => ChoiceBoxes<String>(
            options: _options,
            value: value,
            onChanged: (next) => setState(() => value = next),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Partly'));
    await tester.pump();
    expect(value, 'b');
    expect(_border(tester, 'Partly').top.color, primary);
    expect(tester.widget<Text>(find.text('Partly')).style!.color, primary);
    expect(_border(tester, 'In my control').top.color, isNot(primary));

    await tester.tap(find.text('Outside my control'));
    await tester.pump();
    expect(value, 'c');
    expect(_border(tester, 'Outside my control').top.color, primary);
    expect(_border(tester, 'Partly').top.color, isNot(primary));
  });

  // TC-036
  testWidgets('a chosen box reads as selected to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        ChoiceBoxes<String>(options: _options, value: 'b', onChanged: (_) {}),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Partly')),
      matchesSemantics(
        label: 'Partly',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a long label wraps inside its box instead of overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        ChoiceBoxes<String>(options: _options, value: null, onChanged: (_) {}),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Outside my control'), findsOneWidget);
  });
}
