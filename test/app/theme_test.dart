import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/settings/logic/theme_choice.dart';
import 'package:lumi_cbt/features/thoughts/widgets/thought_search_bar.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/thoughts_test_app.dart';

Brightness _shown(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

void _phone(WidgetTester tester, Brightness brightness) {
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
}

void main() {
  // AT-004
  testWidgets('Light on a dark phone is light', (tester) async {
    _phone(tester, Brightness.dark);

    await ThoughtsTestApp.pump(tester, themeMode: ThemeMode.light);

    expect(_shown(tester), Brightness.light);
  });

  // AT-005
  testWidgets('Dark on a light phone is dark', (tester) async {
    _phone(tester, Brightness.light);

    await ThoughtsTestApp.pump(tester, themeMode: ThemeMode.dark);

    expect(_shown(tester), Brightness.dark);
  });

  // AT-006
  testWidgets('System default follows the phone while the app is open', (
    tester,
  ) async {
    _phone(tester, Brightness.dark);
    await ThoughtsTestApp.pump(tester, themeMode: ThemeMode.system);
    expect(_shown(tester), Brightness.dark);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    // The theme change animates, so give it its 200 milliseconds.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(_shown(tester), Brightness.light);
  });

  // AT-007
  testWidgets('a fresh install is System default', (tester) async {
    _phone(tester, Brightness.dark);

    await ThoughtsTestApp.pump(tester);

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
    expect(_shown(tester), Brightness.dark);
  });

  // AT-008
  testWidgets('a saved Dark choice applies when the app starts', (
    tester,
  ) async {
    _phone(tester, Brightness.light);

    await ThoughtsTestApp.pump(
      tester,
      seed: (dao) =>
          dao.attachedDatabase.appSettingsDao.saveSetting(themeModeKey, 'dark'),
    );

    expect(_shown(tester), Brightness.dark);
  });

  // AT-008
  testWidgets('saving a choice turns the running app to it at once', (
    tester,
  ) async {
    _phone(tester, Brightness.light);
    final app = await ThoughtsTestApp.pump(tester);
    expect(_shown(tester), Brightness.light);

    await tester.runAsync(
      () => app.db.appSettingsDao.saveSetting(themeModeKey, 'dark'),
    );
    await app.settle();

    expect(_shown(tester), Brightness.dark);
  });

  // AT-009
  testWidgets('an unknown stored value is System default', (tester) async {
    _phone(tester, Brightness.light);

    await ThoughtsTestApp.pump(
      tester,
      seed: (dao) => dao.attachedDatabase.appSettingsDao.saveSetting(
        themeModeKey,
        'purple',
      ),
    );

    expect(_shown(tester), Brightness.light);
  });

  // AT-003
  testWidgets('both themes have the same layout and sizes', (tester) async {
    _phone(tester, Brightness.light);
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) => dao.createThought(
        priority: ThoughtPriority.medium,
        situation: 'Before the exam',
        anxiousThought: 'I will fail',
        rating: 7,
        now: 1000,
      ),
    );
    List<Rect> layout() => [
      tester.getRect(find.byType(NavigationBar)),
      tester.getRect(find.byType(ThoughtSearchBar)),
      tester.getRect(find.text('I will fail')),
    ];
    final light = layout();
    expect(_shown(tester), Brightness.light);

    await tester.runAsync(
      () => app.db.appSettingsDao.saveSetting(themeModeKey, 'dark'),
    );
    await app.settle();

    expect(_shown(tester), Brightness.dark);
    expect(layout(), light);
  });

  // AT-001
  testWidgets('the dark theme is built from the same seed with a dark scheme', (
    tester,
  ) async {
    final light = buildAppTheme().colorScheme;
    final dark = buildAppTheme(brightness: Brightness.dark).colorScheme;

    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(
      dark.surface.computeLuminance(),
      lessThan(light.surface.computeLuminance()),
    );
    expect(
      dark.onSurface.computeLuminance(),
      greaterThan(light.onSurface.computeLuminance()),
    );
    // The same green family: both primaries come from the one seed.
    expect(dark.primary, isNot(light.primary));
  });
}
