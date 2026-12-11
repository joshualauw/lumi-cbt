import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
import 'package:lumi_cbt/features/thoughts/widgets/belief_gauge.dart';
import 'package:lumi_cbt/features/thoughts/widgets/belief_rating_card.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/belief_colors.dart';
import 'package:material_ui/material_ui.dart';

ThoughtSummary _thought(int rating) => ThoughtSummary(
  id: 1,
  situation: 'At the party',
  anxiousThought: 'Nobody likes me',
  createdAt: 1000,
  updatedAt: 1000,
  currentRating: rating,
);

Future<void> _pump(
  WidgetTester tester,
  int rating, {
  VoidCallback? onViewHistory,
  VoidCallback? onRescore,
  double textScale = 1,
  double width = 400,
}) {
  tester.view.physicalSize = Size(width, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: BeliefRatingCard(
            thought: _thought(rating),
            onViewHistory: onViewHistory ?? () {},
            onRescore: onRescore ?? () {},
          ),
        ),
      ),
    ),
  );
}

Finder _viewHistory() => find.widgetWithText(FilledButton, 'View history');
Finder _rescore() => find.widgetWithText(FilledButton, 'Rescore');

/// The painter of the gauge on the card.
BeliefGaugePainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(BeliefGauge),
      matching: find.byType(CustomPaint),
    ),
  );
  return paint.painter! as BeliefGaugePainter;
}

void main() {
  // TD-016
  testWidgets('shows the gauge, title with colored band beside it, and two buttons below', (
    tester,
  ) async {
    await _pump(tester, 8, width: 600);

    expect(find.byType(BeliefGauge), findsOneWidget);
    expect(
      find.descendant(of: find.byType(BeliefGauge), matching: find.text('8')),
      findsOneWidget,
    );
    expect(find.text('Belief rating'), findsOneWidget);
    expect(find.text('Unapproachable'), findsOneWidget);
    expect(find.text('How strongly you believe it now'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Unapproachable')).style?.color,
      beliefHighRingColor,
    );
    expect(_viewHistory(), findsOneWidget);
    expect(_rescore(), findsOneWidget);
    // The ring is left of the title, band sits beside title, subtitle below it,
    // and buttons below the header.
    final gauge = tester.getRect(find.byType(BeliefGauge));
    expect(
      tester.getCenter(find.text('Belief rating')).dx,
      greaterThan(gauge.right),
    );
    expect(
      tester.getCenter(find.text('Unapproachable')).dx,
      greaterThan(tester.getRect(find.text('Belief rating')).right),
    );
    expect(
      tester.getTopLeft(find.text('How strongly you believe it now')).dy,
      greaterThan(tester.getBottomLeft(find.text('Belief rating')).dy),
    );
    expect(tester.getTopLeft(_viewHistory()).dy, greaterThan(gauge.bottom));
    expect(tester.getTopLeft(_rescore()).dy, greaterThan(gauge.bottom));
  });

  // TD-035
  testWidgets('shows only the number: no /10 and no head icon', (tester) async {
    await _pump(tester, 8);

    expect(find.textContaining('/10', findRichText: true), findsNothing);
    expect(find.byIcon(Icons.psychology_outlined), findsNothing);
    expect(find.byIcon(Icons.psychology), findsNothing);
  });

  // TD-017
  testWidgets('the ring holds the rating it is given', (tester) async {
    for (final rating in [0, 4, 10]) {
      await _pump(tester, rating);
      expect(
        find.descendant(
          of: find.byType(BeliefGauge),
          matching: find.text('$rating'),
        ),
        findsOneWidget,
      );
      expect(_painter(tester).progress, rating / 10);
    }
  });

  // TD-018
  testWidgets('is read as Belief rating N out of 10, band', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, 8);

    expect(
      find.bySemanticsLabel('Belief rating 8 out of 10, Unapproachable'),
      findsOneWidget,
    );
    // The buttons stay reachable on their own.
    expect(find.bySemanticsLabel('View history'), findsOneWidget);
    expect(find.bySemanticsLabel('Rescore'), findsOneWidget);
    handle.dispose();
  });

  // TD-020, TD-021, TD-022
  testWidgets('the arc and band label take the color of their band', (
    tester,
  ) async {
    for (final (rating, color, label) in [
      (0, beliefLowRingColor, 'Comfortable'),
      (1, beliefLowRingColor, 'Comfortable'),
      (4, beliefLowRingColor, 'Comfortable'),
      (5, beliefMediumRingColor, 'Manageable'),
      (7, beliefMediumRingColor, 'Manageable'),
      (8, beliefHighRingColor, 'Unapproachable'),
      (10, beliefHighRingColor, 'Unapproachable'),
    ]) {
      await _pump(tester, rating);
      expect(_painter(tester).color, color, reason: '$rating');
      expect(find.text(label), findsOneWidget);
      expect(tester.widget<Text>(find.text(label)).style?.color, color);
    }
  });

  // TD-023
  testWidgets('the card stays plain and the number is dark text', (
    tester,
  ) async {
    final scheme = buildAppTheme().colorScheme;
    for (final rating in [2, 5, 9]) {
      await _pump(tester, rating);

      final card = tester.widget<Card>(find.byType(Card));
      expect(card.color == null || card.color == scheme.surface, isTrue);
      expect(_painter(tester).trackColor, scheme.outlineVariant);
      final style = tester.widget<Text>(find.text('$rating')).style;
      expect(style?.color == null || style!.color == scheme.onSurface, isTrue);
    }
  });

  // TD-025
  testWidgets('View history is a tonal button with a history icon, '
      'Rescore is filled, both at least 48dp tall', (tester) async {
    await _pump(tester, 8);

    final scheme = Theme.of(tester.element(find.byType(Card))).colorScheme;
    final material = tester.widget<Material>(
      find
          .descendant(of: _viewHistory(), matching: find.byType(Material))
          .first,
    );
    expect(material.color, scheme.secondaryContainer);
    expect(
      find.descendant(of: _viewHistory(), matching: find.byType(Ink)),
      findsNothing,
    );
    expect(
      find.descendant(of: _viewHistory(), matching: find.byIcon(Icons.history)),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsNWidgets(2));
    expect(tester.getSize(_viewHistory()).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(_rescore()).height, greaterThanOrEqualTo(48));
  });

  // TD-016
  testWidgets('the buttons sit side by side and are of equal width', (
    tester,
  ) async {
    await _pump(tester, 8);

    final history = tester.getRect(_viewHistory());
    final rescore = tester.getRect(_rescore());
    expect((history.center.dy - rescore.center.dy).abs(), lessThan(2));
    expect(history.center.dx, lessThan(rescore.center.dx));
    expect((history.width - rescore.width).abs(), lessThan(1));
  });

  testWidgets('the buttons call their callbacks', (tester) async {
    var history = 0;
    var rescore = 0;
    await _pump(
      tester,
      8,
      onViewHistory: () => history++,
      onRescore: () => rescore++,
    );

    await tester.tap(_viewHistory());
    await tester.tap(_rescore());

    expect((history, rescore), (1, 1));
  });

  testWidgets('the buttons stack at a large text scale with no overflow', (
    tester,
  ) async {
    await _pump(tester, 10, textScale: 2, width: 320);

    expect(tester.takeException(), isNull);
    final history = tester.getRect(_viewHistory());
    final rescore = tester.getRect(_rescore());
    expect(rescore.top, greaterThan(history.bottom - 1));
    expect(
      find.descendant(of: find.byType(BeliefGauge), matching: find.text('10')),
      findsOneWidget,
    );
  });
}
