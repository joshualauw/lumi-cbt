import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/widgets/rating_picker.dart';
import 'package:material_ui/material_ui.dart';

const _hint = 'Move the slider to choose a rating';

/// Holds the chosen rating like the form does: nothing chosen at first.
class _Host extends StatefulWidget {
  const _Host({required this.seen});

  final List<int> seen;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int? _value;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: RatingPicker(
          value: _value,
          onChanged: (next) {
            widget.seen.add(next);
            setState(() => _value = next);
          },
        ),
      ),
    );
  }
}

void main() {
  // TC-017
  testWidgets('starts with nothing chosen: hint, no bubble, no change', (
    tester,
  ) async {
    final seen = <int>[];
    await tester.pumpWidget(_Host(seen: seen));

    expect(find.text(_hint), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).label, isNull);
    expect(seen, isEmpty);
  });

  // TC-006
  testWidgets('moves in whole numbers from 0 to 10 once chosen', (
    tester,
  ) async {
    final seen = <int>[];
    await tester.pumpWidget(_Host(seen: seen));

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 0);
    expect(slider.max, 10);
    expect(slider.divisions, 10);

    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    await tester.pump();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 0);
    expect(find.text(_hint), findsNothing);

    await tester.drag(find.byType(Slider), const Offset(1000, 0));
    await tester.pump();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 10);

    // Everything the user did landed on a whole number in range.
    expect(seen, isNotEmpty);
    expect(seen.every((value) => value >= 0 && value <= 10), isTrue);
  });

  // TC-017, TC-006
  testWidgets('tapping the resting thumb without moving chooses 5', (
    tester,
  ) async {
    final seen = <int>[];
    await tester.pumpWidget(_Host(seen: seen));

    await tester.tap(find.byType(Slider));
    await tester.pump();

    expect(seen, isNotEmpty);
    expect(seen.last, 5);
    expect(find.text(_hint), findsNothing);
  });

  testWidgets('once chosen it shows no number, only the end labels', (
    tester,
  ) async {
    await tester.pumpWidget(_Host(seen: []));
    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    await tester.pump();

    final texts = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(RatingPicker),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data)
        .toList();
    expect(texts, ['0 = not at all', '10 = completely']);
  });

  group('with a previous value', () {
    Future<void> pumpWithPrevious(WidgetTester tester, List<int> seen) {
      var value = 7;
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => RatingPicker(
                value: value,
                previousValue: 7,
                onChanged: (next) {
                  seen.add(next);
                  setState(() => value = next);
                },
              ),
            ),
          ),
        ),
      );
    }

    SliderTrackShape? trackShape(WidgetTester tester) =>
        SliderTheme.of(tester.element(find.byType(Slider))).trackShape;

    // RE-003
    testWidgets('marks it on the track and writes it below', (tester) async {
      await pumpWithPrevious(tester, []);

      final shape = trackShape(tester);
      expect(shape, isA<PreviousValueTrackShape>());
      expect((shape! as PreviousValueTrackShape).value, 7);
      expect(find.text('Last rating: 7'), findsOneWidget);
    });

    // RE-003
    testWidgets('keeps the mark after the slider moves', (tester) async {
      final seen = <int>[];
      await pumpWithPrevious(tester, seen);

      await tester.drag(find.byType(Slider), const Offset(-1000, 0));
      await tester.pump();

      expect(seen.last, 0);
      expect((trackShape(tester)! as PreviousValueTrackShape).value, 7);
      expect(find.text('Last rating: 7'), findsOneWidget);
    });

    testWidgets('without one there is no mark and no text', (tester) async {
      await tester.pumpWidget(_Host(seen: []));

      expect(trackShape(tester), isNot(isA<PreviousValueTrackShape>()));
      expect(find.textContaining('Last rating'), findsNothing);
    });
  });
}
