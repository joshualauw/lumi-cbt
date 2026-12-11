import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/diary_test_app.dart';
import '../helpers/thoughts_test_app.dart';

final _dark = buildAppTheme(brightness: Brightness.dark).colorScheme;

/// The checks every screen has to pass under the dark theme.
void _expectDark(WidgetTester tester) {
  final theme = Theme.of(tester.element(find.byType(Scaffold).first));
  expect(tester.takeException(), isNull);
  expect(theme.brightness, Brightness.dark);
  expect(theme.colorScheme.surface, _dark.surface);
  expect(theme.scaffoldBackgroundColor, _dark.surface);
}

/// The color a text is actually painted in.
Color? _textColor(WidgetTester tester, Finder finder) =>
    tester.renderObject<RenderParagraph>(finder).text.style?.color;

/// The color an icon is painted in, from the theme around it.
Color? _iconColor(WidgetTester tester, Finder finder) =>
    IconTheme.of(tester.element(finder)).color;

Finder _inBar(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

Future<ThoughtsTestApp> _pump(WidgetTester tester, String route) async {
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = await ThoughtsTestApp.pump(
    tester,
    themeMode: ThemeMode.dark,
    seed: (dao) async {
      await dao.createThought(
        priority: ThoughtPriority.high,
        situation: 'Before the exam',
        anxiousThought: 'I will fail',
        rating: 7,
        now: 1000,
      );
    },
  );
  app.router.go(route);
  await app.settle();
  return app;
}

void main() {
  // AT-002
  testWidgets('the Diary follows the dark theme', (tester) async {
    await DiaryTestApp.pump(tester, themeMode: ThemeMode.dark);
    // DiaryTestApp opens the Diary.

    _expectDark(tester);
    expect(_textColor(tester, _inBar('Diary')), _dark.onSurface);
    expect(_textColor(tester, find.text('December 2026')), _dark.onSurface);
  });

  // AT-002
  testWidgets('a thought detail follows the dark theme', (tester) async {
    await _pump(tester, '/thoughts/1');

    _expectDark(tester);
    expect(_textColor(tester, _inBar('Thought')), _dark.onSurface);
    expect(_textColor(tester, find.text('I will fail')), _dark.onSurface);
    expect(
      _iconColor(tester, find.byIcon(Icons.delete_outline)),
      _dark.onSurfaceVariant,
    );
  });

  // AT-002
  testWidgets('a Detective form follows the dark theme', (tester) async {
    await _pump(tester, '/exercises/detective/thought/1/edit');

    _expectDark(tester);
    expect(_textColor(tester, _inBar('Detective')), _dark.onSurface);
    expect(
      _iconColor(tester, find.byIcon(Icons.info_outline)),
      _dark.onSurfaceVariant,
    );
  });

  // AT-002
  testWidgets('a Detective view screen follows the dark theme', (tester) async {
    final app = await _pump(tester, '/thoughts/1');
    await tester.runAsync(
      () => app.db.exerciseRecordsDao.saveRecord(
        thoughtId: 1,
        exercise: 'detective',
        answers: '{"statement":"I can handle it"}',
      ),
    );
    app.router.go('/exercises/detective/thought/1');
    await app.settle();

    _expectDark(tester);
    expect(_textColor(tester, _inBar('Detective')), _dark.onSurface);
    expect(_textColor(tester, find.text('I can handle it')), _dark.onSurface);
    expect(
      _iconColor(tester, find.byIcon(Icons.edit_outlined)),
      _dark.onSurfaceVariant,
    );
  });

  // AT-002
  testWidgets('Settings follows the dark theme', (tester) async {
    await _pump(tester, '/settings');

    _expectDark(tester);
    expect(_textColor(tester, find.text('Export data')), _dark.onSurface);
    expect(
      _textColor(tester, find.textContaining('Export a file that contains')),
      _dark.onSurfaceVariant,
    );
    expect(_textColor(tester, find.text('Delete everything')), _dark.error);
  });

  // AT-002
  testWidgets('an intro sheet follows the dark theme', (tester) async {
    await _pump(tester, '/exercises/detective/thought/1/edit');

    await tester.tap(find.byTooltip('About Detective'));
    await tester.pumpAndSettle();

    _expectDark(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    final title = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text('Detective'),
    );
    expect(_textColor(tester, title), _dark.onSurface);
    final sheetColor = tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(BottomSheet),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;
    expect(sheetColor, _dark.surfaceContainerLow);
  });

  // AT-002
  testWidgets('a confirmation dialog follows the dark theme', (tester) async {
    final app = await _pump(tester, '/settings');

    await tester.tap(find.text('Delete everything'));
    await app.settle();

    _expectDark(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    final title = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Delete everything?'),
    );
    expect(_textColor(tester, title), _dark.onSurface);
  });
}
