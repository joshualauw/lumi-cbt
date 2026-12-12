import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

void main() {
  Finder info() => find.byTooltip('About Diary');

  // IS-032
  testWidgets('Diary app bar shows the About Diary info icon with 48dp target', (
    tester,
  ) async {
    await DiaryTestApp.pump(tester);

    expect(info(), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.info_outline),
      ),
      findsOneWidget,
    );
    expect(tester.getSize(info()).height, greaterThanOrEqualTo(48));
  });

  // IS-035
  testWidgets('tapping About Diary opens the Diary intro sheet and closes it', (
    tester,
  ) async {
    await DiaryTestApp.pump(tester);

    await tester.tap(info());
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byIcon(Icons.menu_book_outlined),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Diary'),
      ),
      findsOneWidget,
    );
    expect(find.text("What's here"), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.textContaining('Daily basics'),
      ),
      findsOneWidget,
    );
    expect(find.text('I understand'), findsOneWidget);

    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
  });
}
