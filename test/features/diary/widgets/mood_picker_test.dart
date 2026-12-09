import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/diary/widgets/mood_picker.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, {String? error}) async {
  Mood? selected;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: const EdgeInsets.all(16),
            child: MoodPicker(
              selected: selected,
              error: error,
              onChanged: (m) => setState(() => selected = m),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  // DN-001, DN-002
  testWidgets('six emoji from the saddest to the happiest', (tester) async {
    await _pump(tester);

    final lefts = [
      for (final m in Mood.values) tester.getCenter(find.text(m.emoji)).dx,
    ];
    expect(lefts, [...lefts]..sort());
    expect(find.byType(InkWell), findsNWidgets(6));
  });

  // DN-017, DN-032
  testWidgets('one mood at a time, with its name in text', (tester) async {
    await _pump(tester);
    expect(find.text('Good'), findsNothing);

    await tester.tap(find.text('😊'));
    await tester.pump();
    expect(find.text('Good'), findsOneWidget);

    await tester.tap(find.text('🙁'));
    await tester.pump();
    expect(find.text('Bad'), findsOneWidget);
    expect(find.text('Good'), findsNothing);
  });

  // DN-003
  testWidgets('no number is shown for any mood', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('😄'));
    await tester.pump();

    for (final t in tester.widgetList<Text>(find.byType(Text))) {
      expect(RegExp(r'\d').hasMatch(t.data ?? ''), isFalse);
    }
  });

  // DN-030
  testWidgets('each button is at least 48 by 48', (tester) async {
    await _pump(tester);

    for (final inkWell in tester.widgetList(find.byType(InkWell))) {
      final size = tester.getSize(find.byWidget(inkWell));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  // DN-031
  testWidgets('a button is read as its name and whether it is chosen', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    final good = find.bySemanticsLabel('Good');
    expect(
      tester.getSemantics(good).flagsCollection.isSelected,
      isNot(Tristate.isTrue),
    );

    await tester.tap(find.text('😊'));
    await tester.pump();

    // Once chosen, the name below the row is also read, so take the button.
    final button = find.bySemanticsLabel('Good').first;
    expect(
      tester.getSemantics(button).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(tester.getSemantics(button).flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  test('an error replaces the name', () {
    expect(validateMood(null), 'Pick a mood');
    expect(validateMood(Mood.good), isNull);
  });
}
