import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/app/lumi_app.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/diary/providers/diary_providers.dart';
import 'package:lumi_cbt/features/diary/screens/diary_screen.dart';
import 'package:lumi_cbt/features/exercises/screens/exercises_screen.dart';
import 'package:lumi_cbt/features/settings/providers/theme_providers.dart';
import 'package:lumi_cbt/features/settings/screens/settings_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/supplements_screen.dart';
import 'package:lumi_cbt/features/thoughts/providers/thought_providers.dart';
import 'package:lumi_cbt/features/thoughts/screens/thoughts_screen.dart';
import 'package:material_ui/material_ui.dart';

Widget _app() {
  return ProviderScope(
    overrides: [
      databaseReadyProvider.overrideWith((ref) async {}),
      // LumiApp reads the saved theme; these tests need no database for it.
      themeModeProvider.overrideWith((ref) => Stream.value(ThemeMode.system)),
      // These tests are about navigation, so Thoughts shows an empty list.
      thoughtsProvider.overrideWith((ref) => Stream.value(const [])),
      monthEntriesProvider.overrideWith((ref, key) => Stream.value(const {})),
    ],
    child: const LumiApp(),
  );
}

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();
}

int _selectedIndex(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

Finder _barLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  // AN-001, AN-012
  testWidgets(
    'bar lists the five areas, Diary between Exercises and Supplements',
    (tester) async {
      await _pumpApp(tester);

      final labels = [
        'Thoughts',
        'Exercises',
        'Diary',
        'Supplements',
        'Settings',
      ];
      for (final label in labels) {
        expect(_barLabel(label), findsOneWidget);
      }
      final lefts = [
        for (final label in labels) tester.getTopLeft(_barLabel(label)).dx,
      ];
      expect(lefts, [...lefts]..sort());
    },
  );

  // AN-011
  testWidgets('Diary opens from the bar and is marked selected', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(_barLabel('Diary'));
    await tester.pumpAndSettle();

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(_selectedIndex(tester), 2);
  });

  // AN-013
  testWidgets('five items fit: labels are whole and each item is 48 high', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360 * 3, 800 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _pumpApp(tester);

    final bar = tester.getRect(find.byType(NavigationBar));
    for (final label in [
      'Thoughts',
      'Exercises',
      'Diary',
      'Supplements',
      'Settings',
    ]) {
      final rect = tester.getRect(_barLabel(label));
      expect(rect.left, greaterThanOrEqualTo(bar.left));
      expect(rect.right, lessThanOrEqualTo(bar.right));
    }
    expect(
      tester.getSize(find.byType(NavigationBar)).height,
      greaterThanOrEqualTo(48),
    );
    final destinations = find.byType(NavigationDestination);
    expect(destinations, findsNWidgets(5));
    for (final d in tester.widgetList(destinations)) {
      expect(tester.getSize(find.byWidget(d)).height, greaterThanOrEqualTo(48));
    }
  });

  // AN-009, AN-010
  testWidgets('Supplements opens from the bar and is marked selected', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(_barLabel('Supplements'));
    await tester.pumpAndSettle();

    expect(find.byType(SupplementsScreen), findsOneWidget);
    expect(_selectedIndex(tester), 3);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  // AN-004
  testWidgets('bar stays visible on every area', (tester) async {
    await _pumpApp(tester);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(_barLabel('Exercises'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(_barLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  // AN-007, AN-008
  testWidgets('Settings opens from the bar and Thoughts returns', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(_barLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(_selectedIndex(tester), 4);

    await tester.tap(_barLabel('Thoughts'));
    await tester.pumpAndSettle();
    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);
    expect(_selectedIndex(tester), 0);
  });

  // AN-002, AN-003
  testWidgets('tapping a destination switches the area and the selection', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(_barLabel('Exercises'));
    await tester.pumpAndSettle();
    expect(find.byType(ExercisesScreen), findsOneWidget);
    expect(find.byType(ThoughtsScreen), findsNothing);
    expect(_selectedIndex(tester), 1);

    await tester.tap(_barLabel('Thoughts'));
    await tester.pumpAndSettle();
    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect(_selectedIndex(tester), 0);
  });

  // AN-005
  testWidgets('a fresh start shows the Diary, with Diary selected', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(find.byType(ThoughtsScreen), findsNothing);
    expect(_selectedIndex(tester), 2);
  });

  // AN-006
  testWidgets('restarting after leaving on Exercises opens the Diary', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(_barLabel('Exercises'));
    await tester.pumpAndSettle();
    expect(find.byType(ExercisesScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _pumpApp(tester);

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(_selectedIndex(tester), 2);
  });

  // AN-014
  testWidgets('Thoughts is one tap away from the start', (tester) async {
    await _pumpApp(tester);

    await tester.tap(_barLabel('Thoughts'));
    await tester.pumpAndSettle();

    expect(find.byType(ThoughtsScreen), findsOneWidget);
    expect(_selectedIndex(tester), 0);
  });

  // AN-015
  testWidgets('the bar keeps its order, Diary still third', (tester) async {
    await _pumpApp(tester);

    final destinations = tester
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .map((d) => d.label)
        .toList();
    expect(destinations, [
      'Thoughts',
      'Exercises',
      'Diary',
      'Supplements',
      'Settings',
    ]);
  });
}
