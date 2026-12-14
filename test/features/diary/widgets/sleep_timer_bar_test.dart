import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/diary/widgets/sleep_timer_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

void main() {
  // BA-029, BA-033, BA-034, BA-035, BA-037
  testWidgets(
    'SleepTimerBar starts, cancels without saving, wakes up onto today preserving other basics, and persists',
    (tester) async {
      final app = await DiaryTestApp.pump(
        tester,
        seedDb: (db) => db.dailyBasicsDao.saveForDay(
          day: '2026-12-09',
          movement: 'active',
          movementNote: 'Morning walk',
        ),
      );

      expect(find.byType(SleepTimerBar), findsOneWidget);
      expect(find.text('Start sleep'), findsOneWidget);
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('Start sleep'),
                matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );

      // Start sleep -> persists immediately.
      await tester.tap(find.text('Start sleep'));
      await app.settle();
      expect(find.text('Sleeping since 14:30'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Cancel'), findsOneWidget);
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('Wake up'),
                matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSize(find.widgetWithText(OutlinedButton, 'Cancel')).height,
        greaterThanOrEqualTo(48),
      );

      // Cancel clears timer without modifying today's sleep.
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
      await app.settle();
      expect(find.text('Start sleep'), findsOneWidget);
      final afterCancel = await tester.runAsync(
        () => app.db.dailyBasicsDao.watchDay('2026-12-09').first,
      );
      expect(afterCancel?.sleepHours, isNull);
      expect(afterCancel?.movement, 'active');

      // Start sleep again, then Wake up -> saves onto today preserving movement.
      await tester.tap(find.text('Start sleep'));
      await app.settle();
      await tester.tap(find.text('Wake up'));
      await app.settle();
      expect(find.text('Start sleep'), findsOneWidget);

      final afterWake = await tester.runAsync(
        () => app.db.dailyBasicsDao.watchDay('2026-12-09').first,
      );
      expect(afterWake?.sleepHours, isNotNull);
      expect(afterWake?.sleepStart, isNotNull);
      expect(afterWake?.sleepEnd, isNotNull);
      expect(afterWake?.movement, 'active');
      expect(afterWake?.movementNote, 'Morning walk');
    },
  );
}
