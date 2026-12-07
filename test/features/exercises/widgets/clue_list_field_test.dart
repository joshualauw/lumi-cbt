import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/widgets/clue_list_field.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late List<String> latest;

  Future<void> pump(WidgetTester tester, {List<String> initial = const []}) {
    latest = const [];
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ClueListField(
              title: 'Clues',
              initial: initial,
              onChanged: (clues) => latest = clues,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('starts with one empty field when there are no clues', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Add a clue'), findsOneWidget);
  });

  testWidgets('adding a row adds a field and typing reports the texts', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Add a clue'));
    await tester.pump();
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.enterText(find.byType(TextField).first, 'one');
    await tester.enterText(find.byType(TextField).last, 'two');
    expect(latest, ['one', 'two']);
  });

  testWidgets('removing a row removes only that clue', (tester) async {
    await pump(tester, initial: ['one', 'two', 'three']);
    expect(find.byType(TextField), findsNWidgets(3));

    await tester.tap(find.byTooltip('Remove clue 2 from Clues'));
    await tester.pump();

    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('two'), findsNothing);
    expect(latest, ['one', 'three']);
  });

  testWidgets('shows the saved clues it starts from', (tester) async {
    await pump(tester, initial: ['Sam texted me']);
    await tester.pump();

    expect(find.text('Sam texted me'), findsOneWidget);
    expect(latest, ['Sam texted me']);
  });
}
