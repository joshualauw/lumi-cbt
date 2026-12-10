import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A button that opens whatever [onOpen] shows (a dialog or a sheet), over a
/// real in-memory database, for widget tests of the exposure pieces.
class ExposureHost {
  ExposureHost._(this.tester, this.db);

  final WidgetTester tester;
  final AppDatabase db;

  static Future<ExposureHost> pump(
    WidgetTester tester, {
    required Future<void> Function(BuildContext context) onOpen,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
    tester.view.physicalSize = const Size(360 * 3, 800 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => onOpen(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return ExposureHost._(tester, db);
  }

  /// A thought saved at [now], returning its id.
  Future<int> thought(
    String anxious, {
    String situation = 'At school',
    int now = 1000,
  }) async {
    final id = await tester.runAsync(
      () => db.thoughtsDao.createThought(
        priority: ThoughtPriority.medium,
        situation: situation,
        anxiousThought: anxious,
        rating: 7,
        now: now,
      ),
    );
    return id!;
  }

  Future<void> open() async {
    await tester.tap(find.text('open'));
    await settle();
  }

  /// Lets database events arrive and animations finish.
  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Taps the slider on the whole number [n], 0 to 10.
  Future<void> chooseScore(int n) async {
    final rect = tester.getRect(find.byType(Slider));
    // The track starts and ends one overlay radius inside the widget.
    final x = rect.left + 20 + (rect.width - 40) * n / 10;
    await tester.tapAt(Offset(x, rect.center.dy));
    await tester.pump();
  }

  Future<List<Exposure>> exposures() async =>
      (await tester.runAsync(() => db.select(db.exposures).get()))!;
}
