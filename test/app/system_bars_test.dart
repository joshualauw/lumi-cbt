import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/thoughts_test_app.dart';

/// The navigation bar style the app shell sets.
SystemUiOverlayStyle _barStyle(WidgetTester tester) {
  final regions = tester
      .widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      )
      .where((r) => r.value.systemNavigationBarColor != null);
  expect(regions, isNotEmpty);
  return regions.first.value;
}

void main() {
  // AT-010
  testWidgets('the light theme has dark navigation bar icons', (tester) async {
    await ThoughtsTestApp.pump(tester, themeMode: ThemeMode.light);

    final style = _barStyle(tester);

    expect(style.systemNavigationBarIconBrightness, Brightness.dark);
    expect(
      style.systemNavigationBarColor,
      NavigationBarTheme.of(tester.element(find.byType(NavigationBar)))
          .backgroundColor,
    );
  });

  // AT-011
  testWidgets('the dark theme has light navigation bar icons', (tester) async {
    await ThoughtsTestApp.pump(tester, themeMode: ThemeMode.dark);

    final style = _barStyle(tester);

    expect(style.systemNavigationBarIconBrightness, Brightness.light);
    expect(
      style.systemNavigationBarColor,
      NavigationBarTheme.of(tester.element(find.byType(NavigationBar)))
          .backgroundColor,
    );
  });
}
