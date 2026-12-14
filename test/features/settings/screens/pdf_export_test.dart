import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/settings/logic/pdf_report_generator.dart';
import 'package:lumi_cbt/features/settings/providers/storage_providers.dart';
import 'package:lumi_cbt/features/settings/widgets/settings_tile.dart';
import 'package:lumi_cbt/features/settings/widgets/storage_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../helpers/fake_backup_file_service.dart';
import '../../../helpers/settings_test_app.dart';

Future<PdfFontSet> _loadTestFonts() async {
  pw.Font readFont(String path) =>
      pw.Font.ttf(ByteData.sublistView(File(path).readAsBytesSync()));
  return PdfFontSet(
    regular: readFont('assets/fonts/Roboto-Regular.ttf'),
    bold: readFont('assets/fonts/Roboto-Bold.ttf'),
    italic: readFont('assets/fonts/Roboto-Italic.ttf'),
  );
}

void main() {
  final now = DateTime(2026, 12, 14, 10);

  Future<SettingsTestApp> pumpApp(
    WidgetTester tester, {
    FakeBackupFileService? files,
  }) => SettingsTestApp.pump(
    tester,
    now: now,
    files: files,
    overrides: [pdfFontLoaderProvider.overrideWithValue(_loadTestFonts)],
  );

  Future<void> exportAllTime(SettingsTestApp app) async {
    await app.tester.tap(find.text('Export as PDF'));
    await app.tester.pump();
    await app.tester.tap(find.text('Export PDF'));
    await app.settle();
  }

  // PE-005, PE-006, PE-009
  testWidgets('export as PDF suggests dated pdf name, saves, and confirms', (
    tester,
  ) async {
    final app = await pumpApp(tester);

    await exportAllTime(app);

    expect(app.files.savedNames, ['lumi-report-2026-12-14.pdf']);
    expect(app.files.savedMimeTypes, ['application/pdf']);
    expect(ascii.decode(app.files.savedBytes.single.sublist(0, 5)), '%PDF-');
    expect(find.text('PDF report saved'), findsOneWidget);
  });

  // PE-007
  testWidgets('closing the save dialog saves nothing and shows no snackbar', (
    tester,
  ) async {
    final files = FakeBackupFileService()..saves = false;
    final app = await pumpApp(tester, files: files);

    await exportAllTime(app);

    expect(files.savedNames, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  // PE-008
  testWidgets('a failing PDF save shows an error and keeps stored data', (
    tester,
  ) async {
    final files = FakeBackupFileService()..failWith = StateError('disk full');
    final app = await pumpApp(tester, files: files);
    await tester.runAsync(
      () => app.db.thoughtsDao.createThought(
        priority: ThoughtPriority.medium,
        situation: 'At work',
        anxiousThought: 'I will mess up',
        rating: 6,
      ),
    );

    await exportAllTime(app);

    expect(find.text('Could not save the PDF report'), findsOneWidget);
    final thoughts = await tester.runAsync(
      () => app.db.select(app.db.thoughts).get(),
    );
    expect(thoughts, hasLength(1));
  });

  // PE-010
  testWidgets('PDF export leaves stored data unchanged', (tester) async {
    final app = await pumpApp(tester);
    await tester.runAsync(
      () => app.db.thoughtsDao.createThought(
        priority: ThoughtPriority.high,
        situation: 's',
        anxiousThought: 't',
        rating: 8,
        now: 1000,
      ),
    );
    final before = await tester.runAsync(() => app.db.backupDao.readAll());

    await exportAllTime(app);
    final after = await tester.runAsync(() => app.db.backupDao.readAll());

    expect(after!.thoughts, before!.thoughts);
    expect(after.beliefRatings, before.beliefRatings);
  });

  // SE-010, SE-011
  testWidgets('all four Storage tiles are disabled while exporting PDF', (
    tester,
  ) async {
    final files = FakeBackupFileService()..gate = Completer<void>();
    final app = await pumpApp(tester, files: files);

    await tester.tap(find.text('Export as PDF'));
    await tester.pump();
    await tester.tap(find.text('Export PDF'));
    await app.settle();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    final storageTiles = find.descendant(
      of: find.byType(StorageSection),
      matching: find.byType(SettingsTile),
    );
    expect(storageTiles, findsNWidgets(4));
    for (final tile in tester.widgetList<SettingsTile>(storageTiles)) {
      expect(tile.onTap, isNull);
    }
    expect(
      tester
          .widget<SettingsTile>(find.widgetWithText(SettingsTile, 'Theme'))
          .onTap,
      isNotNull,
    );

    files.gate!.complete();
    await app.settle();

    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(
      tester
          .widget<SettingsTile>(
            find.widgetWithText(SettingsTile, 'Export as PDF'),
          )
          .onTap,
      isNotNull,
    );
  });
}
