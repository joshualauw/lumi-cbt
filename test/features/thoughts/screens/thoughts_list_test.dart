import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/screens/new_thought_screen.dart';
import 'package:lumi_cbt/features/thoughts/screens/thought_detail_screen.dart';
import 'package:lumi_cbt/features/thoughts/widgets/belief_gauge.dart';
import 'package:lumi_cbt/theme/belief_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

int _ms(int month, int day) =>
    DateTime(2026, month, day, 12).millisecondsSinceEpoch;

void main() {
  group('with thoughts', () {
    // TL-001, TL-056, TL-059
    testWidgets(
      'a row shows the full-size gauge on the left with situation, thought and date',
      (tester) async {
        await ThoughtsTestApp.pump(
          tester,
          seed: (dao) async {
            await dao.createThought(
              priority: ThoughtPriority.medium,
              situation: 'Before the exam',
              anxiousThought: 'I will fail',
              rating: 9,
              now: _ms(12, 6),
            );
          },
        );

        expect(find.text('Before the exam'), findsOneWidget);
        expect(find.text('I will fail'), findsOneWidget);
        expect(find.text('06/12/2026 12:00'), findsOneWidget);
        expect(find.byType(BeliefGauge), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BeliefGauge),
            matching: find.text('9'),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('/10', findRichText: true), findsNothing);
        expect(
          tester.getSize(find.byType(BeliefGauge)),
          const Size.square(BeliefGauge.size),
        );
        expect(
          tester.getRect(find.byType(BeliefGauge)).right,
          lessThan(tester.getRect(find.text('I will fail')).left),
        );
        final painter =
            tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byType(BeliefGauge),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as BeliefGaugePainter;
        expect(painter.color, beliefHighRingColor);
      },
    );

    // TL-012
    testWidgets('the situation is above the thought, muted and smaller', (
      tester,
    ) async {
      await ThoughtsTestApp.pump(
        tester,
        seed: (dao) async {
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 'Before the exam',
            anxiousThought: 'I will fail',
            rating: 7,
            now: _ms(12, 6),
          );
        },
      );

      final situation = find.text('Before the exam');
      final thought = find.text('I will fail');

      // Above the thought.
      expect(
        tester.getTopLeft(situation).dy,
        lessThan(tester.getTopLeft(thought).dy),
      );

      // Quieter: the muted color, which the thought does not use.
      final colors = Theme.of(tester.element(situation)).colorScheme;
      final situationStyle = tester.widget<Text>(situation).style!;
      final thoughtStyle = tester.widget<Text>(thought).style!;
      expect(situationStyle.color, colors.onSurfaceVariant);
      expect(thoughtStyle.color, isNot(colors.onSurfaceVariant));

      // Smaller than the thought.
      expect(situationStyle.fontSize, lessThan(thoughtStyle.fontSize!));
    });

    // TL-052, TL-053, TL-055
    testWidgets('the date is under the thought, on the same left edge', (
      tester,
    ) async {
      await ThoughtsTestApp.pump(
        tester,
        seed: (dao) async {
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 'Before the exam',
            anxiousThought: 'I will fail',
            rating: 7,
            now: _ms(12, 6),
          );
        },
      );

      final thought = find.text('I will fail');
      final date = find.text('06/12/2026 12:00');
      expect(
        tester.getTopLeft(date).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(thought).dy),
      );
      expect(tester.getTopLeft(date).dx, tester.getTopLeft(thought).dx);
      expect(
        tester.getTopLeft(date).dx,
        tester.getTopLeft(find.text('Before the exam')).dx,
      );
      // The date is the last line of the card.
      final card = tester.getRect(find.byType(Card));
      expect(card.bottom - tester.getBottomLeft(date).dy, 16);
    });

    // TL-054
    testWidgets('the date is smaller than the thought and muted', (
      tester,
    ) async {
      await ThoughtsTestApp.pump(
        tester,
        seed: (dao) async {
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 'Before the exam',
            anxiousThought: 'I will fail',
            rating: 7,
            now: _ms(12, 6),
          );
        },
      );

      final date = find.text('06/12/2026 12:00');
      final colors = Theme.of(tester.element(date)).colorScheme;
      final style = tester.widget<Text>(date).style!;
      final thoughtSize = tester
          .widget<Text>(find.text('I will fail'))
          .style!
          .fontSize!;
      expect(style.color, colors.onSurfaceVariant);
      expect(style.fontSize, lessThan(thoughtSize));
    });

    // TL-002
    testWidgets('lists the later thought above the earlier one', (
      tester,
    ) async {
      await ThoughtsTestApp.pump(
        tester,
        seed: (dao) async {
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 's1',
            anxiousThought: 'Earlier thought',
            rating: 1,
            now: _ms(12, 1),
          );
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 's2',
            anxiousThought: 'Later thought',
            rating: 2,
            now: _ms(12, 5),
          );
        },
      );

      final later = tester.getTopLeft(find.text('Later thought')).dy;
      final earlier = tester.getTopLeft(find.text('Earlier thought')).dy;
      expect(later, lessThan(earlier));
    });

    // TL-013
    testWidgets('shows a long situation and thought completely', (
      tester,
    ) async {
      final longThought = List.filled(60, 'worry').join(' ');
      final longSituation = List.filled(60, 'context').join(' ');
      await ThoughtsTestApp.pump(
        tester,
        seed: (dao) async {
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: longSituation,
            anxiousThought: longThought,
            rating: 5,
          );
        },
      );

      for (final long in [longSituation, longThought]) {
        final text = tester.widget<Text>(find.text(long));
        expect(text.maxLines, isNull);
        expect(text.overflow, isNull);
        // Drawn as more than two lines, so nothing is cut off.
        expect(tester.getSize(find.text(long)).height, greaterThan(80));
      }
    });

    // TL-001, TL-046
    testWidgets('the row shows when it was saved, as DD/MM/YYYY HH:mm', (
      tester,
    ) async {
      await ThoughtsTestApp.pump(
        tester,
        seed: (dao) async {
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 'Before the exam',
            anxiousThought: 'I will fail',
            rating: 7,
            now: _ms(12, 6),
          );
        },
      );

      expect(find.text('06/12/2026 12:00'), findsOneWidget);
    });

    // TL-002
    testWidgets('a thought saved later is listed above one saved earlier', (
      tester,
    ) async {
      await ThoughtsTestApp.pump(
        tester,
        seed: (dao) async {
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 's1',
            anxiousThought: 'Saved first',
            rating: 1,
            now: _ms(12, 6),
          );
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 's2',
            anxiousThought: 'Saved last',
            rating: 2,
            now: _ms(12, 8),
          );
        },
      );

      final savedLast = tester.getTopLeft(find.text('Saved last')).dy;
      final savedFirst = tester.getTopLeft(find.text('Saved first')).dy;
      expect(savedLast, lessThan(savedFirst));
      expect(find.text('08/12/2026 12:00'), findsOneWidget);
      expect(find.text('06/12/2026 12:00'), findsOneWidget);
    });

    // TL-057
    testWidgets(
      'a thought with several ratings shows only the latest in its gauge',
      (tester) async {
        late int id;
        final app = await ThoughtsTestApp.pump(
          tester,
          seed: (dao) async {
            id = await dao.createThought(
              priority: ThoughtPriority.medium,
              situation: 's',
              anxiousThought: 't',
              rating: 8,
              now: 1000,
            );
            for (final (i, value) in [6, 10, 4].indexed) {
              await dao.addRating(thoughtId: id, value: value, now: 2000 + i);
            }
          },
        );

        expect(
          find.descendant(
            of: find.byType(BeliefGauge),
            matching: find.text('4'),
          ),
          findsOneWidget,
        );
        final painter =
            tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byType(BeliefGauge),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as BeliefGaugePainter;
        expect(painter.color, beliefLowRingColor);
        expect(find.textContaining('Belief rating'), findsNothing);
        expect(find.textContaining('→'), findsNothing);
        expect(find.widgetWithText(FilledButton, 'Expand'), findsNothing);
        expect(find.widgetWithText(FilledButton, 'Collapse'), findsNothing);
        expect(await app.ratingCount(), 4);
      },
    );

    // TL-060
    testWidgets('tapping the gauge on a card opens its detail', (tester) async {
      final app = await ThoughtsTestApp.pump(
        tester,
        seed: (dao) async {
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 'Before the exam',
            anxiousThought: 'I will fail',
            rating: 6,
            now: _ms(12, 6),
          );
        },
      );

      await tester.tap(find.byType(BeliefGauge));
      await app.settle();

      expect(find.byType(ThoughtDetailScreen), findsOneWidget);
    });

    // TL-007
    testWidgets('New thought opens the capture form', (tester) async {
      final app = await ThoughtsTestApp.pump(
        tester,
        seed: (dao) async {
          await dao.createThought(
            priority: ThoughtPriority.medium,
            situation: 's',
            anxiousThought: 't',
            rating: 5,
          );
        },
      );

      await tester.tap(find.byTooltip('New thought'));
      await app.settle();

      expect(find.byType(NewThoughtScreen), findsOneWidget);
    });
  });

  group('with no thoughts', () {
    const message =
        'No thoughts yet. When one comes up, tap the + button and write it '
        'down.';

    // TL-005
    testWidgets('shows the message and the New thought button', (tester) async {
      await ThoughtsTestApp.pump(tester);

      expect(find.text(message), findsOneWidget);
      expect(find.byTooltip('New thought'), findsOneWidget);
      // The button shows only a plus icon, no label.
      expect(find.text('New thought'), findsNothing);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    // TL-006
    testWidgets('the first saved thought replaces the message', (tester) async {
      final app = await ThoughtsTestApp.pump(tester);
      expect(find.text(message), findsOneWidget);

      await tester.runAsync(
        () => app.dao.createThought(
          priority: ThoughtPriority.medium,
          situation: 'situation',
          anxiousThought: 'first thought',
          rating: 5,
        ),
      );
      await app.settle();

      expect(find.text(message), findsNothing);
      expect(find.text('first thought'), findsOneWidget);
    });

    // TL-008
    testWidgets('New thought opens the capture form', (tester) async {
      final app = await ThoughtsTestApp.pump(tester);

      await tester.tap(find.byTooltip('New thought'));
      await app.settle();

      expect(find.byType(NewThoughtScreen), findsOneWidget);
    });
  });
}
