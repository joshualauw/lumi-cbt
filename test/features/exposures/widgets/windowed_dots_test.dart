import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exposures/widgets/windowed_dots.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<List<int>> _pump(
  WidgetTester tester, {
  required int total,
  required int current,
}) async {
  final taps = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: Center(
          child: WindowedDots(
            total: total,
            current: current,
            onSelected: taps.add,
          ),
        ),
      ),
    ),
  );
  return taps;
}

Finder _slot(int i) => find.byKey(ValueKey('exposure-dot-$i'));

double _size(WidgetTester tester, int i) => tester
    .getSize(find.descendant(of: _slot(i), matching: find.byType(Container)))
    .width;

Color _color(WidgetTester tester, int i) =>
    (tester
                .widget<Container>(
                  find.descendant(
                    of: _slot(i),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration)
        .color!;

void main() {
  final scheme = buildAppTheme().colorScheme;

  // EH-030
  testWidgets('no dots for one exposure or none', (tester) async {
    for (final total in [0, 1]) {
      await _pump(tester, total: total, current: 0);
      expect(find.byType(GestureDetector), findsNothing, reason: '$total');
    }
  });

  testWidgets('three exposures show three dots, the current at the far right', (
    tester,
  ) async {
    await _pump(tester, total: 3, current: 2);

    expect(find.byType(GestureDetector), findsNWidgets(3));
    expect(_size(tester, 2), 10);
    expect(_color(tester, 2), scheme.primary);
    for (final i in [0, 1]) {
      expect(_size(tester, i), 8);
      expect(_color(tester, i), scheme.outline);
    }
    expect(
      tester.getCenter(_slot(2)).dx,
      greaterThan(tester.getCenter(_slot(0)).dx),
    );
  });

  testWidgets('twelve exposures show seven dots, small at both ends', (
    tester,
  ) async {
    await _pump(tester, total: 12, current: 5);

    expect(find.byType(GestureDetector), findsNWidgets(7));
    expect(_slot(1), findsNothing);
    expect(_slot(9), findsNothing);
    expect(_size(tester, 2), 5);
    expect(_size(tester, 8), 5);
    expect(_size(tester, 5), 10);
    for (final i in [3, 4, 6, 7]) {
      expect(_size(tester, i), 8);
    }
  });

  // EH-031
  testWidgets('tapping a dot reports its index from the oldest', (
    tester,
  ) async {
    final taps = await _pump(tester, total: 12, current: 5);

    await tester.tap(_slot(3));
    await tester.tap(_slot(7));

    expect(taps, [3, 7]);
  });

  // EH-032
  testWidgets('a small dot can be tapped too', (tester) async {
    final taps = await _pump(tester, total: 12, current: 5);

    await tester.tap(_slot(2));
    await tester.tap(_slot(8));

    expect(taps, [2, 8]);
  });

  // EH-033
  testWidgets('each slot is at least 48 high and 40 wide', (tester) async {
    await _pump(tester, total: 12, current: 5);

    for (var i = 2; i <= 8; i++) {
      final size = tester.getSize(_slot(i));
      expect(size.height, greaterThanOrEqualTo(48), reason: 'dot $i');
      expect(size.width, greaterThanOrEqualTo(40), reason: 'dot $i');
    }
  });

  testWidgets('the seven slots fit a phone between its gutters', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(tester, total: 12, current: 5);

    final span =
        tester.getTopRight(_slot(8)).dx - tester.getTopLeft(_slot(2)).dx;
    expect(span, 7 * 40);
    expect(span, lessThanOrEqualTo(360 - 32));
    expect(tester.takeException(), isNull);
  });

  // EH-023
  testWidgets('the dots are not in the semantics tree', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, total: 5, current: 4);

    expect(
      tester.getSemantics(find.byType(WindowedDots)).getSemanticsData().label,
      isEmpty,
    );
    expect(
      find.descendant(
        of: find.byType(WindowedDots),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    handle.dispose();
  });
}
