import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart';
import 'package:lumi_cbt/features/summary/widgets/thought_chooser.dart';
import 'package:lumi_cbt/features/thoughts/logic/thought_list_query.dart';
import 'package:lumi_cbt/features/thoughts/widgets/priority_flag.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

ThoughtSummary _thought(
  int id,
  String text,
  String situation,
  ThoughtPriority? priority,
  int createdAt,
) => ThoughtSummary(
  id: id,
  situation: situation,
  anxiousThought: text,
  createdAt: createdAt,
  updatedAt: createdAt,
  currentRating: 6,
  priority: priority,
);

void main() {
  // TS-003, TS-004, TS-005, TS-007, TS-008, TS-010
  testWidgets('ThoughtChooser shows Material dropdown in Priority order with no Priority label, meets touch target, and selects on tap', (
    tester,
  ) async {
    final ordered = applyThoughtListQuery(
      [
        _thought(1, 'Legacy thought', 'Old sit', null, 5000),
        _thought(2, 'Low thought', 'Low sit', ThoughtPriority.low, 4000),
        _thought(3, 'Medium thought', 'Med sit', ThoughtPriority.medium, 3000),
        _thought(4, 'High older', 'Old meeting', ThoughtPriority.high, 1000),
        _thought(5, 'High newer', 'New meeting', ThoughtPriority.high, 2000),
      ],
      query: '',
      sort: ThoughtSort.priorityHighest,
    );

    int? chosenId;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ThoughtChooser(
              selected: ordered.first,
              thoughts: ordered,
              onSelected: (id) => chosenId = id,
            ),
          ),
        ),
      ),
    );

    // Dropdown field is >= 48dp and shows the selected thought.
    final chooserFinder = find.byType(ThoughtChooser);
    expect(tester.getSize(chooserFinder).height, greaterThanOrEqualTo(48));
    expect(find.text('Thought'), findsOneWidget);
    expect(find.text('High newer'), findsOneWidget);

    // Tap to open dropdown menu.
    await tester.tap(find.byKey(const ValueKey('summary-thought-dropdown')));
    await tester.pumpAndSettle();

    // Order in menu is High newer -> High older -> Medium -> Low -> Legacy (null).
    final highNewY = tester.getTopLeft(find.text('High newer').last).dy;
    final highOldY = tester.getTopLeft(find.text('High older').last).dy;
    final medY = tester.getTopLeft(find.text('Medium thought').last).dy;
    final lowY = tester.getTopLeft(find.text('Low thought').last).dy;
    final legacyY = tester.getTopLeft(find.text('Legacy thought').last).dy;
    expect(highNewY, lessThan(highOldY));
    expect(highOldY, lessThan(medY));
    expect(medY, lessThan(lowY));
    expect(lowY, lessThan(legacyY));

    // No Priority label or PriorityFlag on menu items.
    expect(find.byType(PriorityFlag), findsNothing);
    expect(find.text('High'), findsNothing);
    expect(find.text('Medium'), findsNothing);
    expect(find.text('Low'), findsNothing);
    expect(find.textContaining('Priority'), findsNothing);

    // Tapping a menu item invokes callback and closes the menu.
    await tester.tap(find.text('Medium thought').last);
    await tester.pumpAndSettle();
    expect(chosenId, 3);
    expect(find.text('Med sit'), findsNothing);
  });
}
