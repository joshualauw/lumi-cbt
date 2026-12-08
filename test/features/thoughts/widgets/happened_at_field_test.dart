import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/widgets/happened_at_field.dart';
import 'package:material_ui/material_ui.dart';

/// Today for these tests, so the date picker's last day is fixed.
final _today = DateTime(2026, 12, 8, 15, 0);

/// The value the field starts with: this morning.
final _start = DateTime(2026, 12, 8, 10, 30).millisecondsSinceEpoch;

int _ms(int day, int hour, int minute) =>
    DateTime(2026, 12, day, hour, minute).millisecondsSinceEpoch;

void main() {
  late List<int> changes;

  Future<void> pump(WidgetTester tester, {String? errorText}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    changes = [];
    var value = _start;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Padding(
              padding: const EdgeInsets.all(16),
              child: HappenedAtField(
                value: value,
                errorText: errorText,
                now: () => _today,
                onChanged: (next) {
                  changes.add(next);
                  setState(() => value = next);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the label and the formatted date and time', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('When it happened'), findsOneWidget);
    expect(find.text('08/12/2026 10:30'), findsOneWidget);
  });

  // TC-026
  testWidgets('picking a day and a time reports the new value', (tester) async {
    await pump(tester);

    await tester.tap(find.byType(HappenedAtField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    // The time picker opens on the value's time, 10:30.
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(changes, [_ms(5, 10, 30)]);
    expect(find.text('05/12/2026 10:30'), findsOneWidget);
  });

  // TC-032
  testWidgets('cancelling the date picker keeps the value', (tester) async {
    await pump(tester);

    await tester.tap(find.byType(HappenedAtField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(changes, isEmpty);
    expect(find.text('08/12/2026 10:30'), findsOneWidget);
  });

  // TC-032
  testWidgets('cancelling the time picker keeps the value', (tester) async {
    await pump(tester);

    await tester.tap(find.byType(HappenedAtField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(changes, isEmpty);
    expect(find.text('08/12/2026 10:30'), findsOneWidget);
  });

  testWidgets('the date picker does not offer days after today', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byType(HappenedAtField));
    await tester.pumpAndSettle();
    // 9 December is tomorrow: it cannot be chosen, so the date stays today.
    await tester.tap(find.text('9'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('09/12/2026 10:30'), findsNothing);
    expect(changes, [_ms(8, 10, 30)]);
  });

  testWidgets('shows its error text under the field', (tester) async {
    await pump(tester, errorText: 'Choose a time that is not in the future');

    expect(
      find.text('Choose a time that is not in the future'),
      findsOneWidget,
    );
  });

  testWidgets('is at least 48dp tall', (tester) async {
    await pump(tester);

    expect(
      tester.getSize(find.byType(InkWell)).height,
      greaterThanOrEqualTo(48),
    );
  });
}
