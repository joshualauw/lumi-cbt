import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/settings/providers/app_info_providers.dart';
import 'package:lumi_cbt/features/settings/providers/theme_providers.dart';
import 'package:lumi_cbt/features/settings/screens/settings_screen.dart';
import 'package:lumi_cbt/features/settings/widgets/storage_section.dart';
import 'package:lumi_cbt/features/settings/widgets/settings_tile.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(800, 1200);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // The Interface and About sections read saved theme and package version;
        // these tests are about the screen's look, so no database is opened.
        themeModeProvider.overrideWith((ref) => Stream.value(ThemeMode.system)),
        appVersionProvider.overrideWith((ref) async => '1.0.0'),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: const SettingsScreen()),
    ),
  );
}

/// The four tiles of the Storage section, not the Theme tile above them.
Finder get _storageTiles => find.descendant(
  of: find.byType(StorageSection),
  matching: find.byType(SettingsTile),
);

void main() {
  const exportName = 'Export data';
  const exportPdfName = 'Export as PDF';
  const importName = 'Import data';
  const deleteName = 'Delete everything';

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  // SE-001
  testWidgets('the screen is titled Settings', (tester) async {
    await _pump(tester);

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Settings')),
      findsOneWidget,
    );
  });

  // SE-002, SE-003
  testWidgets('a Storage label comes first, then the four plain tiles', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Storage'), findsOneWidget);
    expect(find.byType(Card), findsNothing);
    expect(find.byType(Divider), findsNothing);
    final order = [
      top(tester, 'Interface'),
      top(tester, 'Storage'),
      top(tester, exportName),
      top(tester, exportPdfName),
      top(tester, importName),
      top(tester, deleteName),
      top(tester, 'About'),
      top(tester, 'About Lumi'),
    ];
    expect(order, [...order]..sort());
    expect(_storageTiles, findsNWidgets(4));
  });

  // SE-004
  testWidgets('each tile has its description', (tester) async {
    await _pump(tester);

    expect(
      find.text(
        'Export a file that contains your data. This file can be imported '
        'back to the app',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Export a readable PDF report of your thoughts, diary and supplements',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Import your data from a file that was exported by this app. Any '
        'existing data will be replaced',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Delete all thoughts, ratings, exercises, supplements, diary entries, '
        'exposures and daily basics',
      ),
      findsOneWidget,
    );
  });

  // SE-005
  testWidgets('a line says exported files are not encrypted', (tester) async {
    await _pump(tester);

    expect(
      find.text(
        'Exported files are not encrypted. Keep them somewhere private.',
      ),
      findsOneWidget,
    );
  });

  // SE-006, SE-007
  testWidgets('Delete everything is in the error colour with its own icon', (
    tester,
  ) async {
    await _pump(tester);
    final error = buildAppTheme().colorScheme.error;

    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    expect(colorOf(deleteName), error);
    expect(colorOf(exportName), isNot(error));
    expect(colorOf(exportPdfName), isNot(error));
    expect(colorOf(importName), isNot(error));
    expect(
      tester.widget<Icon>(find.byIcon(Icons.delete_forever_outlined)).color,
      error,
    );
    expect(find.byIcon(Icons.output), findsOneWidget);
    expect(find.byIcon(Icons.description_outlined), findsOneWidget);
    expect(find.byIcon(Icons.input), findsOneWidget);
  });

  // SE-012
  testWidgets('names and descriptions have the catalog card title and hint '
      'styles', (tester) async {
    await _pump(tester);
    // The theme as the screen sees it, with the platform's text sizes.
    final theme = Theme.of(tester.element(find.byType(SettingsTile).first));
    final scheme = theme.colorScheme;

    final name = tester.widget<Text>(find.text(exportName)).style!;
    final description = tester
        .widget<Text>(find.textContaining('Export a file that contains'))
        .style!;
    // The same text styles as a CatalogCard: titleMedium and bodyMedium.
    expect(name.fontSize, theme.textTheme.titleMedium!.fontSize);
    expect(name.fontWeight, theme.textTheme.titleMedium!.fontWeight);
    expect(description.fontSize, theme.textTheme.bodyMedium!.fontSize);
    expect(description.fontWeight, theme.textTheme.bodyMedium!.fontWeight);
    expect(description.color, scheme.onSurfaceVariant);
    expect(name.color, scheme.onSurface);
    // The same small gap between them as in a CatalogCard.
    final gap =
        tester
            .getTopLeft(find.textContaining('Export a file that contains'))
            .dy -
        tester.getBottomLeft(find.text(exportName)).dy;
    expect(gap, closeTo(Spacing.xs, 0.5));
  });

  // SE-008
  testWidgets('each tile is one button at least 48 high', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    for (final tile in tester.widgetList(find.byType(SettingsTile))) {
      final finder = find.byWidget(tile);
      expect(tester.getSemantics(finder).flagsCollection.isButton, isTrue);
      expect(tester.getSize(finder).height, greaterThanOrEqualTo(48));
    }
    handle.dispose();
  });

  // SE-009
  testWidgets('a tile is read as its name and description', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    expect(
      find.bySemanticsLabel(
        'Import data, Import your data from a file that was exported by this '
        'app. Any existing data will be replaced',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  // DA-008
  testWidgets(
    'Delete everything is a tile, with no trash icon in the app bar',
    (tester) async {
      await _pump(tester);

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.delete_outline),
        ),
        findsNothing,
      );
      expect(find.byType(SettingsTile), findsWidgets);
      expect(find.text(deleteName), findsOneWidget);
    },
  );
}
