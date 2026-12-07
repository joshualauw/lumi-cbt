import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:material_ui/material_ui.dart';

/// A tiny screen with a trash icon in its app bar that runs [confirmDelete]
/// and records what it returned.
class _Harness extends StatefulWidget {
  const _Harness();

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  bool? result;
  int deletes = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thing'),
        actions: [
          DeleteIconButton(
            tooltip: 'Delete thing',
            onPressed: () async {
              final confirmed = await confirmDelete(
                context,
                title: 'Delete this thing?',
                message: 'It is deleted for good. This cannot be undone.',
              );
              setState(() {
                result = confirmed;
                if (confirmed) deletes++;
              });
            },
          ),
        ],
      ),
      body: Text('result: $result, deletes: $deletes'),
    );
  }
}

void main() {
  Future<void> pump(WidgetTester tester) =>
      tester.pumpWidget(const MaterialApp(home: _Harness()));

  // DA-001
  testWidgets('the trash icon sits at the top right of the app bar', (
    tester,
  ) async {
    await pump(tester);

    final icon = find.byIcon(deleteIcon);
    expect(icon, findsOneWidget);
    expect(find.byTooltip('Delete thing'), findsOneWidget);
    // Inside the app bar, in its right half, above the body.
    final bar = tester.getRect(find.byType(AppBar));
    final spot = tester.getCenter(icon);
    expect(bar.contains(spot), isTrue);
    expect(spot.dx, greaterThan(bar.center.dx));
    expect(spot.dy, lessThan(bar.bottom));
  });

  // DA-004
  testWidgets('the confirmation shows its text before anything is decided', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byIcon(deleteIcon));
    await tester.pumpAndSettle();

    expect(find.text('Delete this thing?'), findsOneWidget);
    expect(
      find.text('It is deleted for good. This cannot be undone.'),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('result: null, deletes: 0'), findsOneWidget);
  });

  // DA-005
  group('not confirmed', () {
    testWidgets('Cancel returns false', (tester) async {
      await pump(tester);
      await tester.tap(find.byIcon(deleteIcon));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('result: false, deletes: 0'), findsOneWidget);
      expect(find.text('Delete this thing?'), findsNothing);
    });

    testWidgets('tapping outside the dialog returns false', (tester) async {
      await pump(tester);
      await tester.tap(find.byIcon(deleteIcon));
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.text('result: false, deletes: 0'), findsOneWidget);
    });
  });

  // DA-006
  testWidgets('Delete returns true', (tester) async {
    await pump(tester);
    await tester.tap(find.byIcon(deleteIcon));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('result: true, deletes: 1'), findsOneWidget);
  });
}
