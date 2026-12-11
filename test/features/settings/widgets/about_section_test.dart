import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/settings/providers/app_info_providers.dart';
import 'package:lumi_cbt/features/settings/providers/storage_providers.dart';
import 'package:lumi_cbt/features/settings/providers/theme_providers.dart';
import 'package:lumi_cbt/features/settings/screens/settings_screen.dart';
import 'package:lumi_cbt/features/settings/widgets/about_section.dart';
import 'package:lumi_cbt/features/settings/widgets/settings_tile.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class _BusyStorageNotifier extends StorageActions {
  @override
  bool build() => true;
}

Future<void> _pump(
  WidgetTester tester, {
  String version = '1.0.0',
  bool storageBusy = false,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        themeModeProvider.overrideWith((ref) => Stream.value(ThemeMode.system)),
        appVersionProvider.overrideWith((ref) async => version),
        if (storageBusy)
          storageActionsProvider.overrideWith(_BusyStorageNotifier.new),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: const SettingsScreen()),
    ),
  );
  if (storageBusy) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  } else {
    await tester.pumpAndSettle();
  }
}

void main() {
  // SE-026, SE-027, SE-029
  testWidgets(
    'About section follows Storage with About Lumi tile and version semantics',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, version: '1.2.3');

      expect(find.text('About'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Storage')).dy,
        lessThan(tester.getTopLeft(find.text('About')).dy),
      );
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
      expect(find.text('About Lumi'), findsOneWidget);
      expect(find.text('Version 1.2.3'), findsOneWidget);

      final tile = find.descendant(
        of: find.byType(AboutSection),
        matching: find.byType(SettingsTile),
      );
      expect(tester.getSize(tile).height, greaterThanOrEqualTo(48));
      expect(
        find.bySemanticsLabel('About Lumi, Version 1.2.3'),
        findsOneWidget,
      );
      handle.dispose();
    },
  );

  // SE-028
  testWidgets('About Lumi stays enabled while Storage is busy', (tester) async {
    await _pump(tester, storageBusy: true);

    await tester.tap(find.text('About Lumi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Lumi CBT'), findsOneWidget);
  });

  // SE-030, SE-031, SE-033
  testWidgets(
    'tapping About Lumi opens dialog with icon, version, and credit',
    (tester) async {
      await _pump(tester, version: '1.0.0');

      await tester.tap(find.text('About Lumi'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.bySemanticsLabel('Lumi CBT app icon'), findsOneWidget);
      expect(find.text('Lumi CBT'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Version 1.0.0'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('CBT Toolbox for Children'), findsOneWidget);

      final close = find.widgetWithText(TextButton, 'Close');
      expect(close, findsOneWidget);
      expect(tester.getSize(close).height, greaterThanOrEqualTo(48));

      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  // SE-032
  testWidgets('About dialog dismisses on outside tap and Back', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('About Lumi'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.text('About Lumi'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
