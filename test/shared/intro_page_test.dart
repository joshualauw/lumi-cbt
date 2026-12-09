import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/shared/intro_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    bool numbered = false,
    VoidCallback? onAction,
  }) => tester.pumpWidget(
    MaterialApp(
      home: IntroPage(
        title: 'Coping kit',
        icon: Icons.spa,
        about: 'A personal list of things that help.',
        sectionTitle: 'You will keep',
        lines: const ['First line', 'Second line'],
        numbered: numbered,
        actionLabel: 'Open',
        onAction: onAction ?? () {},
      ),
    ),
  );

  // SL-012
  testWidgets('shows the icon, the about text, a section and a full-width '
      'button', (tester) async {
    await pump(tester);

    expect(find.text('Coping kit'), findsOneWidget);
    expect(find.byIcon(Icons.spa), findsOneWidget);
    expect(find.text('A personal list of things that help.'), findsOneWidget);
    expect(find.text('You will keep'), findsOneWidget);
    expect(find.text('First line'), findsOneWidget);
    final button = tester.getSize(find.byType(FilledButton));
    final page = tester.getSize(find.byType(SingleChildScrollView));
    expect(button.width, page.width - 32);
    expect(button.height, greaterThanOrEqualTo(48));
  });

  testWidgets('numbered lines get their numbers, plain ones do not', (
    tester,
  ) async {
    await pump(tester, numbered: true);
    expect(find.text('1. First line'), findsOneWidget);
    expect(find.text('2. Second line'), findsOneWidget);

    await pump(tester);
    expect(find.text('First line'), findsOneWidget);
    expect(find.text('1. First line'), findsNothing);
  });

  testWidgets('the button calls back', (tester) async {
    var taps = 0;
    await pump(tester, onAction: () => taps++);

    await tester.tap(find.text('Open'));

    expect(taps, 1);
  });
}
