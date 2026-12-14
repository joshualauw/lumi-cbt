import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/settings/widgets/pdf_export_dialog.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final today = DateTime(2026, 12, 14);

  Future<PdfExportRequest?> openDialog(
    WidgetTester tester,
    Future<void> Function() interact,
  ) async {
    PdfExportRequest? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showPdfExportDialog(context, now: today);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await interact();
    await tester.pumpAndSettle();
    return result;
  }

  // PE-001
  testWidgets('defaults to All time and returns null range on Export PDF', (
    tester,
  ) async {
    final result = await openDialog(tester, () async {
      expect(find.text('Export as PDF'), findsOneWidget);
      expect(find.text('All time'), findsOneWidget);
      expect(find.text('Custom range'), findsOneWidget);
      expect(find.text('Start date'), findsNothing);
      await tester.tap(find.text('Export PDF'));
    });

    expect(result, isNotNull);
    expect(result!.range, isNull);
  });

  // PE-002, PE-003
  testWidgets('selecting Custom range shows start and end dates and returns range', (
    tester,
  ) async {
    final result = await openDialog(tester, () async {
      await tester.tap(find.text('Custom range'));
      await tester.pump();
      expect(find.text('Start date'), findsOneWidget);
      expect(find.text('End date'), findsOneWidget);
      expect(find.text('14 Nov 2026'), findsOneWidget);
      expect(find.text('14 Dec 2026'), findsOneWidget);

      // Start date picker is constrained so dates after end date cannot be picked.
      await tester.tap(find.text('Start date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('10'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Export PDF'));
    });

    expect(result, isNotNull);
    expect(result!.range, isNotNull);
    expect(result.range!.start, DateTime(2026, 11, 10));
    expect(result.range!.end, DateTime(2026, 12, 14));
  });

  // PE-004
  testWidgets('Cancel returns null', (tester) async {
    final result = await openDialog(tester, () async {
      await tester.tap(find.text('Cancel'));
    });

    expect(result, isNull);
  });

  // PE-004
  testWidgets('tapping outside dismisses and returns null', (tester) async {
    final result = await openDialog(tester, () async {
      await tester.tapAt(const Offset(10, 10));
    });

    expect(result, isNull);
  });

  // PE-024
  testWidgets('dialog rows, date pickers, and buttons are at least 48 high', (
    tester,
  ) async {
    await openDialog(tester, () async {
      await tester.tap(find.text('Custom range'));
      await tester.pump();

      for (final label in [
        'All time',
        'Custom range',
        'Start date',
        'End date',
        'Cancel',
        'Export PDF',
      ]) {
        final target = find.ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate(
            (w) =>
                w is ListTile ||
                w is TextButton ||
                w is FilledButton ||
                w is InkWell,
          ),
        );
        expect(
          tester.getSize(target.first).height,
          greaterThanOrEqualTo(48),
          reason: '$label touch target must be >= 48dp',
        );
      }

      await tester.tap(find.text('Cancel'));
    });
  });
}
