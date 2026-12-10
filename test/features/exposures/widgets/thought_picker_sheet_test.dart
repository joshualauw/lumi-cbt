import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exposures/widgets/thought_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/exposure_host.dart';

void main() {
  late List<ThoughtPick?> picks;

  Future<ExposureHost> open(
    WidgetTester tester, {
    bool withThoughts = true,
  }) async {
    picks = [];
    final host = await ExposureHost.pump(
      tester,
      onOpen: (context) async =>
          picks.add(await showThoughtPickerSheet(context, day: '2026-12-08')),
    );
    if (withThoughts) {
      final a = await host.thought(
        'Oldest thought',
        situation: 'Sit A',
        now: 1000,
      );
      await host.thought('Middle thought', situation: 'Sit B', now: 2000);
      await host.thought('Newest thought', situation: 'Sit C', now: 3000);
      await tester.runAsync(
        () => host.db.exposuresDao.saveExposure(
          thoughtId: a,
          day: '2026-12-08',
          score: 9,
        ),
      );
    }
    await host.open();
    return host;
  }

  // EX-009, EX-010
  testWidgets('it lists the thoughts newest first with both texts', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Which thought did you face?'), findsOneWidget);
    final tops = [
      for (final t in ['Newest thought', 'Middle thought', 'Oldest thought'])
        tester.getTopLeft(find.text(t)).dy,
    ];
    expect(tops, [...tops]..sort());
    for (final s in ['Sit A', 'Sit B', 'Sit C']) {
      expect(find.text(s), findsOneWidget);
    }
  });

  // EX-011
  testWidgets('a thought faced that day shows its score and returns it', (
    tester,
  ) async {
    final host = await open(tester);

    expect(find.text('Logged 9/10'), findsOneWidget);
    await tester.tap(find.text('Oldest thought'));
    await host.settle();

    final pick = picks.single;
    expect(pick, isA<PickedExposure>());
    expect((pick! as PickedExposure).exposure.exposure.score, 9);
  });

  // EX-014
  testWidgets('a thought not faced yet is returned as a new pick', (
    tester,
  ) async {
    final host = await open(tester);

    await tester.tap(find.text('Newest thought'));
    await host.settle();

    final pick = picks.single;
    expect(pick, isA<PickedThought>());
    expect((pick! as PickedThought).thought.anxiousThought, 'Newest thought');
  });

  // EX-012
  testWidgets('with no thoughts it says where to start', (tester) async {
    await open(tester, withThoughts: false);

    expect(
      find.text('You have no thoughts yet. Capture one in Thoughts first.'),
      findsOneWidget,
    );
    expect(find.textContaining('Logged'), findsNothing);
  });

  // EX-013
  testWidgets('closing the sheet picks nothing', (tester) async {
    final host = await open(tester);

    await tester.tapAt(const Offset(180, 20));
    await host.settle();

    expect(find.text('Which thought did you face?'), findsNothing);
    expect(picks, [null]);
    expect(await host.exposures(), hasLength(1));
  });

  // EX-041, EX-044
  testWidgets('rows are buttons at least 48 high', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);

    final row = find.bySemanticsLabel(
      'Sit A. Oldest thought. Logged 9 out of 10.',
    );
    expect(row, findsOneWidget);
    expect(tester.getSemantics(row).flagsCollection.isButton, isTrue);
    for (final text in ['Newest thought', 'Middle thought', 'Oldest thought']) {
      final inkWell = find.ancestor(
        of: find.text(text),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(inkWell).height, greaterThanOrEqualTo(48));
    }
    handle.dispose();
  });
}
