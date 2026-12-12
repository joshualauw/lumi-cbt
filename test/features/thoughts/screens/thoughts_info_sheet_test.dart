import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/thoughts/widgets/thought_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Finder info() => find.byTooltip('About Thoughts');
  Finder sort() => find.byTooltip('Sort thoughts');

  Future<ThoughtsTestApp> openSeeded(WidgetTester tester) {
    return ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        await dao.createThought(
          priority: ThoughtPriority.high,
          situation: 'Before presenting',
          anxiousThought: 'I will freeze up',
          rating: 6,
          now: 1000,
        );
        await dao.createThought(
          priority: ThoughtPriority.low,
          situation: 'At the cafe',
          anxiousThought: 'Everyone is staring',
          rating: 3,
          now: 2000,
        );
      },
    );
  }

  // IS-033
  testWidgets(
    'Thoughts search bar shows About Thoughts to the right of Sort thoughts',
    (tester) async {
      await openSeeded(tester);

      expect(info(), findsOneWidget);
      expect(sort(), findsOneWidget);
      expect(tester.getSize(info()).height, greaterThanOrEqualTo(48));
      expect(
        tester.getCenter(info()).dx,
        greaterThan(tester.getCenter(sort()).dx),
      );
    },
  );

  // IS-036
  testWidgets(
    'tapping About Thoughts opens the Thoughts intro sheet and preserves '
    'search state',
    (tester) async {
      await openSeeded(tester);

      await tester.enterText(find.byType(TextField), 'cafe');
      await tester.pump();
      expect(find.byType(ThoughtRow), findsOneWidget);

      await tester.tap(info());
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byIcon(Icons.lightbulb_outline),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Thoughts'),
        ),
        findsOneWidget,
      );
      expect(find.text("What's here"), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.textContaining('Search and sort'),
        ),
        findsOneWidget,
      );
      expect(find.text('I understand'), findsOneWidget);

      await tester.tap(find.text('I understand'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('cafe'), findsOneWidget);
      expect(find.byType(ThoughtRow), findsOneWidget);
    },
  );
}
