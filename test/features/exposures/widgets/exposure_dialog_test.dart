import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/exposures/widgets/exposure_dialog.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/exposure_host.dart';

void main() {
  late List<bool> results;
  late int thoughtId;
  Exposure? existing;

  Future<ExposureHost> open(
    WidgetTester tester, {
    bool withExisting = false,
  }) async {
    results = [];
    existing = null;
    late ExposureHost host;
    host = await ExposureHost.pump(
      tester,
      onOpen: (context) async => results.add(
        await showExposureDialog(
          context,
          thoughtId: thoughtId,
          situation: 'Going to events alone',
          anxiousThought: 'I might look out of place',
          day: '2026-12-08',
          existing: existing,
        ),
      ),
    );
    thoughtId = await host.thought(
      'I might look out of place',
      situation: 'Going to events alone',
    );
    if (withExisting) {
      await tester.runAsync(
        () => host.db.exposuresDao.saveExposure(
          thoughtId: thoughtId,
          day: '2026-12-08',
          score: 7,
          note: 'Went fine',
        ),
      );
      existing = (await host.exposures()).single;
    }
    await host.open();
    return host;
  }

  FilledButton save(WidgetTester tester) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));

  // EX-015, EX-039
  testWidgets('it shows the thought, the slider, its labels and the note', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('How did it go?'), findsOneWidget);
    expect(find.text('Going to events alone'), findsOneWidget);
    expect(find.text('I might look out of place'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('0 = badly'), findsOneWidget);
    expect(find.text('10 = great'), findsOneWidget);
    expect(find.text('Note (optional)'), findsOneWidget);
    expect(find.textContaining('Last rating'), findsNothing);
    expect(find.textContaining('Belief'), findsNothing);
  });

  // EX-016
  testWidgets('it opens with no score and Save off', (tester) async {
    await open(tester);

    expect(find.text('Move the slider to choose a score'), findsOneWidget);
    expect(save(tester).onPressed, isNull);
  });

  // EX-017, EX-018
  testWidgets('choosing 9 shows it and turns Save on, in whole numbers', (
    tester,
  ) async {
    final host = await open(tester);

    await host.chooseScore(9);

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.value, 9);
    expect(slider.min, 0);
    expect(slider.max, 10);
    expect(slider.divisions, 10);
    expect(slider.label, '9');
    expect(save(tester).onPressed, isNotNull);
  });

  // EX-019
  testWidgets('Save stores the score and note for that thought and day', (
    tester,
  ) async {
    final host = await open(tester);

    await host.chooseScore(9);
    await tester.enterText(find.byType(TextField), '  I aced it  ');
    await tester.tap(find.text('Save'));
    await host.settle();

    expect(results, [true]);
    final saved = (await host.exposures()).single;
    expect(saved.thoughtId, thoughtId);
    expect(saved.day, '2026-12-08');
    expect(saved.score, 9);
    expect(saved.note, 'I aced it');
  });

  // EX-020, EX-021
  testWidgets('a score alone, or spaces as the note, saves with no note', (
    tester,
  ) async {
    final host = await open(tester);
    await host.chooseScore(4);
    await tester.tap(find.text('Save'));
    await host.settle();
    expect((await host.exposures()).single.note, '');

    await tester.runAsync(() => host.db.exposuresDao.deleteExposure(1));
    await host.open();
    await host.chooseScore(6);
    await tester.enterText(find.byType(TextField), '     ');
    await tester.tap(find.text('Save'));
    await host.settle();
    final row = (await host.exposures()).single;
    expect(row.score, 6);
    expect(row.note, '');
  });

  // EX-022
  testWidgets('Cancel, tapping outside and going back save nothing', (
    tester,
  ) async {
    final host = await open(tester);
    await host.chooseScore(8);

    for (final dismiss in <Future<void> Function()>[
      () => tester.tap(find.text('Cancel')),
      () => tester.tapAt(const Offset(5, 5)),
      () => tester.binding.handlePopRoute(),
    ]) {
      if (find.text('How did it go?').evaluate().isEmpty) await host.open();
      await dismiss();
      await host.settle();
      expect(find.text('How did it go?'), findsNothing);
    }
    expect(results, [false, false, false]);
    expect(await host.exposures(), isEmpty);
  });

  // EX-023
  testWidgets('0 is a score: Save turns on and 0 is stored', (tester) async {
    final host = await open(tester);

    await host.chooseScore(0);

    expect(tester.widget<Slider>(find.byType(Slider)).value, 0);
    expect(save(tester).onPressed, isNotNull);
    await tester.tap(find.text('Save'));
    await host.settle();
    expect((await host.exposures()).single.score, 0);
  });

  // EX-029
  testWidgets('an existing exposure opens with its score and note', (
    tester,
  ) async {
    final host = await open(tester, withExisting: true);

    expect(tester.widget<Slider>(find.byType(Slider)).value, 7);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Went fine',
    );
    expect(save(tester).onPressed, isNotNull);

    await tester.enterText(find.byType(TextField), 'Changed');
    await tester.tap(find.text('Save'));
    await host.settle();
    final row = (await host.exposures()).single;
    expect(row.score, 7);
    expect(row.note, 'Changed');
  });

  // EX-043
  testWidgets('the slider is named Score and says when it is not chosen', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final host = await open(tester);

    expect(find.bySemanticsLabel('Score'), findsOneWidget);
    String? spoken() => tester
        .widget<Slider>(find.byType(Slider))
        .semanticFormatterCallback!(5);
    expect(spoken(), 'Not chosen yet');

    await host.chooseScore(9);
    expect(
      tester.widget<Slider>(find.byType(Slider)).semanticFormatterCallback!(9),
      '9',
    );
    handle.dispose();
  });
}
