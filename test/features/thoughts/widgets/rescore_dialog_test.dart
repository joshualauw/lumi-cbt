import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/thoughts/widgets/rescore_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  late AppDatabase db;
  late ThoughtSummary thought;
  late List<bool> results;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Opens the dialog for a thought rated 7, over a real in-memory database.
  Future<void> openDialog(WidgetTester tester) async {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
    final seeded = await tester.runAsync<ThoughtSummary?>(() async {
      final id = await db.thoughtsDao.createThought(
        priority: ThoughtPriority.medium,
        situation: 'At the party',
        anxiousThought: 'Nobody likes me',
        rating: 7,
        now: 1000,
      );
      return db.thoughtsDao.watchThought(id).first;
    });
    thought = seeded!;
    results = [];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => results.add(
                  await showRescoreDialog(context, thought: thought),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  FilledButton saveButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));

  double sliderValue(WidgetTester tester) =>
      tester.widget<Slider>(find.byType(Slider)).value;

  Future<void> moveToMin(WidgetTester tester) async {
    await tester.drag(find.byType(Slider), const Offset(-1000, 0));
    await tester.pump();
  }

  /// Taps the slider track at [rating] (1..10), to land on an exact value.
  Future<void> tapAtRating(WidgetTester tester, int rating) async {
    final box = tester.getRect(find.byType(Slider));
    const inset = 24.0;
    final x = box.left + inset + (box.width - 2 * inset) * (rating - 1) / 9;
    await tester.tapAt(Offset(x, box.center.dy));
    await tester.pump();
  }

  Future<List<int>> storedRatings() async {
    final rows = await db.thoughtsDao.watchRatings(thought.id).first;
    return [for (final r in rows) r.value];
  }

  // RE-001
  testWidgets('shows the title, the thought, the question and the buttons', (
    tester,
  ) async {
    await openDialog(tester);

    expect(find.text('Rescore'), findsOneWidget);
    expect(find.text('Nobody likes me'), findsOneWidget);
    expect(find.text('How strongly do you believe it now?'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  // RE-002, RE-004
  testWidgets('starts at the latest rating with band above Last rating and Save disabled', (
    tester,
  ) async {
    await openDialog(tester);

    expect(sliderValue(tester), 7);
    expect(find.text('7 · Manageable'), findsOneWidget);
    expect(find.text('Last rating: 7'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('7 · Manageable')).dy,
      lessThan(tester.getTopLeft(find.text('Last rating: 7')).dy),
    );
    expect(saveButton(tester).onPressed, isNull);
  });

  // RE-003, RE-005
  testWidgets('moving keeps the old rating shown, updates band, and enables Save', (
    tester,
  ) async {
    await openDialog(tester);

    await moveToMin(tester);

    expect(sliderValue(tester), 1);
    expect(find.text('1 · Comfortable'), findsOneWidget);
    expect(find.text('Last rating: 7'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNotNull);
  });

  // RE-006
  testWidgets('moving back to the latest rating disables Save again', (
    tester,
  ) async {
    await openDialog(tester);
    await moveToMin(tester);

    await tapAtRating(tester, 7);

    expect(sliderValue(tester), 7);
    expect(saveButton(tester).onPressed, isNull);
  });

  // RE-007
  testWidgets('Save adds the rating, closes and reports it', (tester) async {
    await openDialog(tester);
    await moveToMin(tester);

    await tester.tap(find.text('Save'));
    await settle(tester);

    expect(find.text('Rescore'), findsNothing);
    expect(results, [true]);
    expect(await tester.runAsync(storedRatings), [1, 7]);
  });

  // RE-008
  testWidgets('Cancel adds nothing and reports no save', (tester) async {
    await openDialog(tester);
    await moveToMin(tester);

    await tester.tap(find.text('Cancel'));
    await settle(tester);

    expect(find.text('Rescore'), findsNothing);
    expect(results, [false]);
    expect(await tester.runAsync(storedRatings), [7]);
  });
}
