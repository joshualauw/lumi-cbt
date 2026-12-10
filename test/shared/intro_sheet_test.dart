import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/shared/info_action.dart';
import 'package:lumi_cbt/shared/intro_sheet.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

const _name = 'Detective';
const _about = 'Pretend to be a detective and look for clues.';

/// A page with the info icon and a typed field, like a form with an intro.
class _Page extends StatelessWidget {
  const _Page({this.numbered = true, this.lines = const ['One', 'Two']});

  final bool numbered;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('A form'),
        actions: [
          InfoIconButton(
            tooltip: 'About $_name',
            onPressed: () => showIntroSheet(
              context,
              icon: Icons.search,
              name: _name,
              about: _about,
              sectionTitle: 'You will write down',
              lines: lines,
              numbered: numbered,
            ),
          ),
        ],
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: TextField(decoration: InputDecoration(labelText: 'Clue')),
      ),
    );
  }
}

Future<void> _pump(WidgetTester tester, {Widget page = const _Page()}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: const Scaffold(body: SizedBox()),
    ),
  );
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.push(MaterialPageRoute<void>(builder: (_) => page));
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byTooltip('About $_name'));
  await tester.pumpAndSettle();
}

void main() {
  // IS-009
  testWidgets('the info button has its tooltip and is at least 48 high', (
    tester,
  ) async {
    await _pump(tester);

    final button = find.byTooltip('About $_name');
    expect(button, findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
  });

  // IS-010, IS-013
  testWidgets('it opens a sheet over the same page with the numbered parts', (
    tester,
  ) async {
    await _pump(tester);

    await _open(tester);

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('A form'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.text(_name), findsOneWidget);
    expect(find.text(_about), findsOneWidget);
    expect(find.text('You will write down'), findsOneWidget);
    expect(find.text('1. One'), findsOneWidget);
    expect(find.text('2. Two'), findsOneWidget);
    expect(find.text('I understand'), findsOneWidget);
  });

  // IS-016
  testWidgets('plain lines are not numbered', (tester) async {
    await _pump(tester, page: const _Page(numbered: false));

    await _open(tester);

    expect(find.text('One'), findsOneWidget);
    expect(find.text('Two'), findsOneWidget);
    expect(find.text('1. One'), findsNothing);
  });

  // IS-018
  testWidgets('numbered and plain sheets share one layout', (tester) async {
    // A phone width: a wider sheet is capped, which would hide the check.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<List<double>> layout(bool numbered) async {
      await _pump(tester, page: _Page(numbered: numbered));
      await _open(tester);
      final tops = [
        for (final text in [
          _name,
          _about,
          'You will write down',
          'I understand',
        ])
          tester.getTopLeft(find.text(text)).dy,
      ];
      final sheet = tester.getRect(find.byType(BottomSheet));
      final button = tester.getRect(find.byType(FilledButton));
      expect(button.left, greaterThan(sheet.left));
      // The button runs the sheet's width, less its 16 side padding.
      expect(button.width, closeTo(sheet.width - 32, 1));
      await tester.tap(find.text('I understand'));
      await tester.pumpAndSettle();
      return tops;
    }

    final numbered = await layout(true);
    final plain = await layout(false);

    expect(numbered, orderedEquals([...numbered]..sort()));
    expect(plain, orderedEquals([...plain]..sort()));
    expect(numbered.first, closeTo(plain.first, 0.5));
  });

  // IS-019
  testWidgets('I understand closes the sheet and the page stays', (
    tester,
  ) async {
    await _pump(tester);
    await _open(tester);

    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('A form'), findsOneWidget);
  });

  // IS-020
  testWidgets('swiping the sheet down closes it', (tester) async {
    await _pump(tester);
    await _open(tester);

    await tester.fling(find.text(_name), const Offset(0, 600), 2000);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('A form'), findsOneWidget);
  });

  // IS-021
  testWidgets('tapping outside the sheet closes it', (tester) async {
    await _pump(tester);
    await _open(tester);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('A form'), findsOneWidget);
  });

  // IS-022
  testWidgets('going back closes only the sheet', (tester) async {
    await _pump(tester);
    await _open(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('A form'), findsOneWidget);
  });

  // IS-011
  testWidgets('what was typed on the page is kept', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'Everyone looked at me');
    await _open(tester);

    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();

    expect(find.text('Everyone looked at me'), findsOneWidget);
  });

  // IS-024
  testWidgets('a sheet taller than the screen scrolls to the button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(
      tester,
      page: _Page(lines: [for (var i = 1; i <= 6; i++) 'Part $i']),
    );
    await _open(tester);

    expect(tester.takeException(), isNull);
    await tester.dragUntilVisible(
      find.text('I understand'),
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(SingleChildScrollView),
      ),
      const Offset(0, -80),
    );
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
  });

  // IS-025
  testWidgets('the sheet is named by its title for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await _open(tester);

    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.namesRoute == true &&
            w.properties.label == _name,
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  // IS-026
  testWidgets('I understand is at least 48 high', (tester) async {
    await _pump(tester);
    await _open(tester);

    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(48),
    );
  });
}
