import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/widgets/pill_chips.dart';
import 'package:lumi_cbt/shared/choice_boxes.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

const _words = [
  'Head',
  'Throat',
  'Chest',
  'Stomach',
  'Hands',
  'Legs',
  'All over',
];
final _options = [for (final w in _words) ChoiceOption(w, w)];

Future<void> _pump(
  WidgetTester tester, {
  List<String> selected = const [],
  ValueChanged<String>? onToggle,
  double width = 360,
}) {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: PillChips<String>(
            options: _options,
            selected: selected,
            onToggle: onToggle ?? (_) {},
          ),
        ),
      ),
    ),
  );
}

FilterChip _chip(WidgetTester tester, String label) =>
    tester.widget<FilterChip>(find.widgetWithText(FilterChip, label));

void main() {
  testWidgets('shows every option in the order given', (tester) async {
    await _pump(tester);

    final positions = <double>[];
    for (final word in _words) {
      expect(find.text(word), findsOneWidget);
      final rect = tester.getRect(find.widgetWithText(FilterChip, word));
      positions.add(rect.top * 10000 + rect.left);
    }
    final sorted = [...positions]..sort();
    expect(positions, sorted);
  });

  // BF-003, BF-004
  testWidgets('tapping a pill reports its value', (tester) async {
    final toggled = <String>[];
    await _pump(tester, onToggle: toggled.add);

    await tester.tap(find.text('Chest'));
    await tester.tap(find.text('Legs'));
    await tester.tap(find.text('Chest'));

    expect(toggled, ['Chest', 'Legs', 'Chest']);
  });

  // BF-003
  testWidgets('selected pills have a primary border and bold primary text', (
    tester,
  ) async {
    await _pump(tester, selected: ['Legs', 'Head']);

    final primary = buildAppTheme().colorScheme.primary;
    for (final word in ['Legs', 'Head']) {
      final side = (_chip(tester, word).shape! as StadiumBorder).side;
      expect(side.color, primary);
      expect(_chip(tester, word).labelStyle!.color, primary);
      expect(_chip(tester, word).labelStyle!.fontWeight, FontWeight.w700);
    }
    final other = (_chip(tester, 'Hands').shape! as StadiumBorder).side;
    expect(other.color, isNot(primary));
  });

  testWidgets('seven pills wrap onto two or three lines on a phone width', (
    tester,
  ) async {
    await _pump(tester);

    final tops = {
      for (final w in _words)
        tester.getTopLeft(find.widgetWithText(FilterChip, w)).dy.round(),
    };
    expect(tops.length, inInclusiveRange(2, 3));
    expect(find.byType(Wrap), findsOneWidget);
  });

  testWidgets('the tap area of a pill is at least 48dp tall', (tester) async {
    await _pump(tester);

    for (final word in _words) {
      expect(
        tester.getSize(find.widgetWithText(FilterChip, word)).height,
        greaterThanOrEqualTo(48),
      );
    }
  });

  testWidgets('a selected pill says it is selected to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, selected: ['Legs']);

    expect(
      tester.getSemantics(find.widgetWithText(FilterChip, 'Legs')),
      matchesSemantics(
        label: 'Legs',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
