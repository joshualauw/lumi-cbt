import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/widgets/saved_checkmark.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, {bool reducedMotion = false}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
        child: child!,
      ),
      home: const Scaffold(body: Center(child: SavedCheckmark())),
    ),
  );
}

double _checkProgress(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(SavedCheckmark),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as SavedCheckPainter).progress;
}

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(SavedCheckmark),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  // ES-013
  testWidgets('pops in once, then stays still and complete', (tester) async {
    await _pump(tester);
    expect(_opacity(tester), 0);
    expect(_checkProgress(tester), 0);

    await tester.pump(SavedCheckmark.duration ~/ 2);
    expect(_opacity(tester), greaterThan(0));
    expect(_checkProgress(tester), lessThan(1));

    await tester.pump(SavedCheckmark.duration);
    expect(_opacity(tester), 1);
    expect(_checkProgress(tester), 1);

    await tester.pump(const Duration(seconds: 5));
    expect(_opacity(tester), 1);
    expect(_checkProgress(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  // ES-014
  testWidgets('is complete at once with reduced motion', (tester) async {
    await _pump(tester, reducedMotion: true);

    expect(_opacity(tester), 1);
    expect(_checkProgress(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('is a green circle with a light check, hidden from readers', (
    tester,
  ) async {
    await _pump(tester, reducedMotion: true);

    final colors = buildAppTheme().colorScheme;
    final circle = tester.widget<Container>(
      find.descendant(
        of: find.byType(SavedCheckmark),
        matching: find.byType(Container),
      ),
    );
    expect((circle.decoration! as BoxDecoration).color, colors.primary);
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(SavedCheckmark),
        matching: find.byType(CustomPaint),
      ),
    );
    expect((paint.painter! as SavedCheckPainter).color, colors.onPrimary);
    expect(
      find.descendant(
        of: find.byType(SavedCheckmark),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
  });
}
