import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/settings/logic/theme_choice.dart';
import 'package:lumi_cbt/features/settings/widgets/settings_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

Future<ThoughtsTestApp> _open(WidgetTester tester, {String? saved}) async {
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  final app = await ThoughtsTestApp.pump(
    tester,
    seed: saved == null
        ? null
        : (dao) => dao.attachedDatabase.appSettingsDao.saveSetting(
            themeModeKey,
            saved,
          ),
  );
  app.router.go('/settings');
  await app.settle();
  return app;
}

Finder get _tile => find.widgetWithText(SettingsTile, 'Theme');

Finder _row(String label) => find.widgetWithText(ListTile, label);

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

Brightness _shown(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

Future<String?> _stored(ThoughtsTestApp app) async =>
    app.tester.runAsync<String?>(
      () => app.db.appSettingsDao.watchSetting(themeModeKey).first,
    );

Future<void> _openDialog(ThoughtsTestApp app) async {
  await app.tester.tap(_tile);
  await app.settle();
}

void main() {
  // SE-001, SE-002, SE-003
  testWidgets('Interface comes first and Storage second', (tester) async {
    await _open(tester);

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Settings')),
      findsOneWidget,
    );
    final order = [
      _top(tester, find.text('Interface')),
      _top(tester, _tile),
      _top(tester, find.text('Storage')),
      _top(tester, find.text('Export data')),
      _top(tester, find.text('Import data')),
      _top(tester, find.text('Delete everything')),
    ];
    expect(order, [...order]..sort());
    expect(find.byType(Card), findsNothing);
  });

  // SE-004, SE-005
  testWidgets('the Storage section is as it was', (tester) async {
    await _open(tester);

    expect(
      find.text(
        'Export a file that contains your data. This file can be '
        'imported back to the app',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Delete all thoughts, ratings, exercises, supplements, diary '
        'entries, exposures and daily basics',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Exported files are not encrypted. Keep them somewhere private.',
      ),
      findsOneWidget,
    );
  });

  // SE-013
  testWidgets('a fresh install shows Theme and System default', (tester) async {
    await _open(tester);

    expect(
      find.descendant(
        of: _tile,
        matching: find.byIcon(Icons.brightness_6_outlined),
      ),
      findsOneWidget,
    );
    expect(find.descendant(of: _tile, matching: find.text('Theme')), findsOne);
    expect(
      find.descendant(of: _tile, matching: find.text('System default')),
      findsOneWidget,
    );
  });

  // SE-015
  testWidgets('the Theme tile has the same name and hint styles as Storage', (
    tester,
  ) async {
    await _open(tester);

    TextStyle? style(Finder f) => tester.widget<Text>(f).style;
    final themeName = find.descendant(of: _tile, matching: find.text('Theme'));
    final themeHint = find.descendant(
      of: _tile,
      matching: find.text('System default'),
    );
    final exportName = find.text('Export data');
    final exportHint = find.textContaining('Export a file that contains');

    expect(style(themeName)?.fontSize, style(exportName)?.fontSize);
    expect(style(themeName)?.fontWeight, style(exportName)?.fontWeight);
    expect(style(themeName)?.color, style(exportName)?.color);
    expect(style(themeHint)?.fontSize, style(exportHint)?.fontSize);
    expect(style(themeHint)?.color, style(exportHint)?.color);
  });

  // SE-017
  testWidgets('the dialog lists System default, Light and Dark in order', (
    tester,
  ) async {
    final app = await _open(tester);

    await _openDialog(app);

    expect(
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.text('Theme'),
      ),
      findsOneWidget,
    );
    final order = [
      _top(tester, _row('System default')),
      _top(tester, _row('Light')),
      _top(tester, _row('Dark')),
    ];
    expect(order, [...order]..sort());
  });

  // SE-018
  testWidgets('the current choice is marked', (tester) async {
    final app = await _open(tester, saved: 'light');

    await _openDialog(app);

    bool selected(String label) =>
        tester.widget<ListTile>(_row(label)).selected;
    expect(selected('Light'), isTrue);
    expect(selected('System default'), isFalse);
    expect(selected('Dark'), isFalse);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(2));
  });

  // SE-014, SE-019
  testWidgets('choosing Dark closes the dialog and turns the app dark', (
    tester,
  ) async {
    final app = await _open(tester);
    expect(_shown(tester), Brightness.light);
    await _openDialog(app);

    await tester.tap(_row('Dark'));
    await app.settle();

    expect(find.byType(SimpleDialog), findsNothing);
    expect(_shown(tester), Brightness.dark);
    expect(
      find.descendant(of: _tile, matching: find.text('Dark')),
      findsOneWidget,
    );
    expect(await _stored(app), 'dark');
  });

  // SE-020
  testWidgets('tapping the marked row closes the dialog and changes nothing', (
    tester,
  ) async {
    final app = await _open(tester, saved: 'dark');
    await _openDialog(app);

    await tester.tap(_row('Dark'));
    await app.settle();

    expect(find.byType(SimpleDialog), findsNothing);
    expect(_shown(tester), Brightness.dark);
    expect(await _stored(app), 'dark');
  });

  // SE-021
  testWidgets('going back closes the dialog and keeps the choice', (
    tester,
  ) async {
    final app = await _open(tester, saved: 'light');
    await _openDialog(app);

    await tester.binding.handlePopRoute();
    await app.settle();

    expect(find.byType(SimpleDialog), findsNothing);
    expect(await _stored(app), 'light');
    expect(find.text('Settings'), findsWidgets);
  });

  // SE-022
  testWidgets('tapping outside closes the dialog and keeps the choice', (
    tester,
  ) async {
    final app = await _open(tester, saved: 'light');
    await _openDialog(app);

    await tester.tapAt(const Offset(5, 5));
    await app.settle();

    expect(find.byType(SimpleDialog), findsNothing);
    expect(await _stored(app), 'light');
  });

  // SE-023
  testWidgets('the tile and each row are at least 48 high', (tester) async {
    final app = await _open(tester);
    expect(tester.getSize(_tile).height, greaterThanOrEqualTo(48));

    await _openDialog(app);

    for (final label in ['System default', 'Light', 'Dark']) {
      expect(tester.getSize(_row(label)).height, greaterThanOrEqualTo(48));
    }
  });

  // SE-024
  testWidgets('the tile is read as Theme, System default', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester);

    expect(find.bySemanticsLabel('Theme, System default'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Theme, System default'))
          .flagsCollection
          .isButton,
      isTrue,
    );
    handle.dispose();
  });

  // SE-025
  testWidgets('the rows are read with Dark said to be selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await _open(tester, saved: 'dark');
    await _openDialog(app);

    final dark = tester.getSemantics(_row('Dark'));
    final light = tester.getSemantics(_row('Light'));

    expect(dark.label, contains('Dark'));
    expect(dark.flagsCollection.isSelected, Tristate.isTrue);
    expect(light.flagsCollection.isSelected, isNot(Tristate.isTrue));
    handle.dispose();
  });
}
