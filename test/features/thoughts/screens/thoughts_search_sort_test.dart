import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/thoughts/widgets/thought_row.dart';
import 'package:lumi_cbt/features/thoughts/widgets/thought_search_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> pumpSeeded(WidgetTester tester) {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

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
          situation: 'Before the exam',
          anxiousThought: 'I will fail',
          rating: 9,
          now: 3000,
        );
        await dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 'At the cafe',
          anxiousThought: 'Everyone is staring',
          rating: 3,
          now: 2000,
        );
      },
    );
  }

  double topOf(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  Future<void> chooseSort(
    WidgetTester tester,
    ThoughtsTestApp app,
    String category,
    String option,
  ) async {
    await tester.tap(find.byTooltip('Sort thoughts'));
    await app.settle();
    await tester.tap(find.text(category));
    await app.settle();
    await tester.tap(find.text(option));
    await app.settle();
  }

  // TL-061, TL-067, TL-078
  testWidgets(
    'pill search bar replaces AppBar and defaults to Priority Highest',
    (tester) async {
      await pumpSeeded(tester);

      expect(find.byType(AppBar), findsNothing);
      expect(find.byType(ThoughtSearchBar), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.menu), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ThoughtSearchBar),
          matching: find.byIcon(Icons.more_vert),
        ),
        findsNothing,
      );
      final sortButton = find.byTooltip('Sort thoughts');
      expect(sortButton, findsOneWidget);
      expect(tester.getSize(sortButton).height, greaterThanOrEqualTo(48));

      // Default sort: High -> Medium -> Low.
      expect(
        topOf(tester, 'I will freeze up'),
        lessThan(topOf(tester, 'Everyone is staring')),
      );
      expect(
        topOf(tester, 'Everyone is staring'),
        lessThan(topOf(tester, 'I will fail')),
      );
    },
  );

  // TL-062, TL-063, TL-064, TL-065, TL-066, TL-067
  testWidgets(
    'search matches anxious thought and situation, clears, and shows no matches',
    (tester) async {
      final app = await pumpSeeded(tester);
      final searchField = find.byType(TextField);

      // Match anxious thought case-insensitively.
      await tester.enterText(searchField, 'FREEZE');
      await app.settle();
      expect(find.text('I will freeze up'), findsOneWidget);
      expect(find.text('I will fail'), findsNothing);
      expect(find.text('Everyone is staring'), findsNothing);

      final clearButton = find.byTooltip('Clear search');
      expect(clearButton, findsOneWidget);
      expect(tester.getSize(clearButton).height, greaterThanOrEqualTo(48));

      // Match situation.
      await tester.enterText(searchField, 'exam');
      await app.settle();
      expect(find.text('I will fail'), findsOneWidget);
      expect(find.text('I will freeze up'), findsNothing);

      // No matches state (distinct from first-capture empty message).
      await tester.enterText(searchField, 'dentist');
      await app.settle();
      expect(find.text('No thoughts match your search.'), findsOneWidget);
      expect(find.textContaining('No thoughts yet'), findsNothing);

      // Clear restores all thoughts.
      await tester.tap(clearButton);
      await app.settle();
      expect(find.byType(ThoughtRow), findsNWidgets(3));
      expect(find.byTooltip('Clear search'), findsNothing);
    },
  );

  // TL-068, TL-069, TL-070, TL-077
  testWidgets(
    'two-level sort dropdown shows categories, expands, navigates back, and marks active option',
    (tester) async {
      final app = await pumpSeeded(tester);

      await tester.tap(find.byTooltip('Sort thoughts'));
      await app.settle();

      expect(find.text('Created date'), findsOneWidget);
      expect(find.text('Belief rating'), findsOneWidget);
      expect(find.text('Priority'), findsOneWidget);

      // Active category (Priority) caret uses primary color.
      final primary = Theme.of(tester.element(find.text('Priority')))
          .colorScheme
          .primary;
      final carets = tester
          .widgetList<Icon>(find.byIcon(Icons.arrow_right))
          .toList();
      expect(carets, hasLength(3));
      expect(carets[0].color, isNot(primary));
      expect(carets[1].color, isNot(primary));
      expect(carets[2].color, primary);

      // Expand Priority: Highest selected, Lowest unselected.
      await tester.tap(find.text('Priority'));
      await app.settle();
      expect(find.text('Highest'), findsOneWidget);
      expect(find.text('Lowest'), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);

      // Back to categories.
      await tester.tap(find.byIcon(Icons.arrow_left));
      await app.settle();
      expect(find.text('Created date'), findsOneWidget);
      expect(find.text('Belief rating'), findsOneWidget);

      // Expand Created date.
      await tester.tap(find.text('Created date'));
      await app.settle();
      expect(find.text('Newest'), findsOneWidget);
      expect(find.text('Oldest'), findsOneWidget);
    },
  );

  // TL-071, TL-072, TL-073, TL-075
  testWidgets(
    'sorting by Created date, Belief rating, and Priority reorders thoughts',
    (tester) async {
      final app = await pumpSeeded(tester);

      // Created date -> Newest: exam (3000), cafe (2000), presenting (1000).
      await chooseSort(tester, app, 'Created date', 'Newest');
      expect(
        topOf(tester, 'I will fail'),
        lessThan(topOf(tester, 'Everyone is staring')),
      );
      expect(
        topOf(tester, 'Everyone is staring'),
        lessThan(topOf(tester, 'I will freeze up')),
      );

      // Created date -> Oldest.
      await chooseSort(tester, app, 'Created date', 'Oldest');
      expect(
        topOf(tester, 'I will freeze up'),
        lessThan(topOf(tester, 'Everyone is staring')),
      );

      // Belief rating -> Highest: exam (9), presenting (6), cafe (3).
      await chooseSort(tester, app, 'Belief rating', 'Highest');
      expect(
        topOf(tester, 'I will fail'),
        lessThan(topOf(tester, 'I will freeze up')),
      );
      expect(
        topOf(tester, 'I will freeze up'),
        lessThan(topOf(tester, 'Everyone is staring')),
      );

      // Search + sort together ("before" matches exam (9) and presenting (6)).
      await tester.enterText(find.byType(TextField), 'before');
      await app.settle();
      expect(find.byType(ThoughtRow), findsNWidgets(2));
      expect(
        topOf(tester, 'I will fail'),
        lessThan(topOf(tester, 'I will freeze up')),
      );

      await tester.tap(find.byTooltip('Clear search'));
      await app.settle();

      // Priority -> Lowest: low (exam), medium (cafe), high (presenting).
      await chooseSort(tester, app, 'Priority', 'Lowest');
      expect(
        topOf(tester, 'I will fail'),
        lessThan(topOf(tester, 'Everyone is staring')),
      );
      expect(
        topOf(tester, 'Everyone is staring'),
        lessThan(topOf(tester, 'I will freeze up')),
      );
    },
  );

  // TL-074
  testWidgets(
    'sort stays active across detail navigation in the same session',
    (tester) async {
      final app = await pumpSeeded(tester);

      await chooseSort(tester, app, 'Belief rating', 'Lowest');
      expect(
        topOf(tester, 'Everyone is staring'),
        lessThan(topOf(tester, 'I will freeze up')),
      );

      await tester.tap(find.text('Everyone is staring'));
      await app.settle();
      app.router.pop();
      await app.settle();

      expect(
        topOf(tester, 'Everyone is staring'),
        lessThan(topOf(tester, 'I will freeze up')),
      );
    },
  );

  // TL-076
  testWidgets('rescoring a thought re-sorts immediately under Belief rating', (
    tester,
  ) async {
    final app = await pumpSeeded(tester);

    await chooseSort(tester, app, 'Belief rating', 'Highest');
    expect(
      topOf(tester, 'I will fail'),
      lessThan(topOf(tester, 'Everyone is staring')),
    );

    // Rescore "Everyone is staring" (currently 3) up to 10 via DB write.
    await tester.runAsync(
      () => app.db.thoughtsDao.addRating(thoughtId: 3, value: 10),
    );
    await app.settle();

    expect(
      topOf(tester, 'Everyone is staring'),
      lessThan(topOf(tester, 'I will fail')),
    );
  });
}
