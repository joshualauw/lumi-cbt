import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Default phone logical size for full-screen mockup frames.
const Size mockupPhoneSize = Size(360, 760);

bool _fontsLoaded = false;

/// Loads real Roboto and MaterialIcons fonts from the local Flutter SDK so
/// golden PNGs render readable text and icons instead of Flutter's test boxes.
Future<void> loadMockupFonts() async {
  if (_fontsLoaded) return;

  final fontsDir = _findMaterialFontsDir();
  if (fontsDir == null) {
    throw StateError(
      'Could not locate Flutter SDK material_fonts directory. '
      'Ensure FLUTTER_ROOT is set or run via `flutter test`.',
    );
  }

  final roboto = FontLoader('Roboto');
  const robotoFiles = [
    'roboto-thin.ttf',
    'roboto-light.ttf',
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
    'roboto-italic.ttf',
    'roboto-mediumitalic.ttf',
    'roboto-bolditalic.ttf',
  ];
  for (final name in robotoFiles) {
    final file = File('${fontsDir.path}${Platform.pathSeparator}$name');
    if (file.existsSync()) {
      roboto.addFont(_readFont(file));
    }
  }
  await roboto.load();

  final iconsFile = File(
    '${fontsDir.path}${Platform.pathSeparator}materialicons-regular.otf',
  );
  if (iconsFile.existsSync()) {
    final icons = FontLoader('MaterialIcons')..addFont(_readFont(iconsFile));
    await icons.load();
  }

  _fontsLoaded = true;
}

Future<ByteData> _readFont(File file) {
  return Future<ByteData>.value(ByteData.sublistView(file.readAsBytesSync()));
}

Directory? _findMaterialFontsDir() {
  final candidates = <String>[];
  final envRoot = Platform.environment['FLUTTER_ROOT'];
  if (envRoot != null && envRoot.isNotEmpty) {
    candidates.add(envRoot);
  }

  // Walk up from the running flutter_tester binary to find bin/cache/artifacts.
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 10; i++) {
    candidates.add(dir.path);
    final parent = dir.parent;
    if (parent.path == dir.path) break;
    dir = parent;
  }

  final sep = Platform.pathSeparator;
  for (final root in candidates) {
    final candidate = Directory(
      '$root${sep}bin${sep}cache${sep}artifacts${sep}material_fonts',
    );
    if (candidate.existsSync()) return candidate;
  }
  return null;
}

Uri _frameUri(
  String change,
  String id,
  Brightness brightness, {
  Directory? outputDir,
}) {
  final mode = brightness == Brightness.light ? 'light' : 'dark';
  final dir = outputDir?.path ?? 'openspec/changes/$change/frames';
  final path = '$dir${Platform.pathSeparator}${id}_$mode.png';
  return Uri.file(File(path).absolute.path);
}

ThemeData _mockupTheme(Brightness brightness) {
  return buildAppTheme(brightness: brightness)
      .copyWith(platform: TargetPlatform.android);
}

/// Renders a full-screen mockup frame in both light and dark themes into
/// `openspec/changes/<change>/frames/<id>_{light,dark}.png`.
Future<void> captureMockupScreen(
  WidgetTester tester, {
  required String change,
  required String id,
  required Widget child,
  Size size = mockupPhoneSize,
  double devicePixelRatio = 2.0,
  Directory? outputDir,
}) async {
  await loadMockupFonts();

  tester.view.devicePixelRatio = devicePixelRatio;
  tester.view.physicalSize = Size(
    size.width * devicePixelRatio,
    size.height * devicePixelRatio,
  );
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  for (final brightness in const [Brightness.light, Brightness.dark]) {
    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp(
          key: ValueKey(brightness),
          debugShowCheckedModeBanner: false,
          theme: _mockupTheme(brightness),
          themeAnimationDuration: Duration.zero,
          home: child,
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(boundaryKey),
      matchesGoldenFile(
        _frameUri(change, id, brightness, outputDir: outputDir),
      ),
    );
  }
}

/// Renders an isolated widget, card, dialog, or bottom sheet at its natural
/// height in both light and dark themes into
/// `openspec/changes/<change>/frames/<id>_{light,dark}.png`.
Future<void> captureMockupWidget(
  WidgetTester tester, {
  required String change,
  required String id,
  required Widget child,
  double width = 360,
  double maxHeight = 1200,
  EdgeInsetsGeometry padding = const EdgeInsets.all(Spacing.lg),
  double devicePixelRatio = 2.0,
  Directory? outputDir,
}) async {
  await loadMockupFonts();

  tester.view.devicePixelRatio = devicePixelRatio;
  tester.view.physicalSize = Size(
    (width + 32) * devicePixelRatio,
    maxHeight * devicePixelRatio,
  );
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  for (final brightness in const [Brightness.light, Brightness.dark]) {
    final boundaryKey = GlobalKey();
    final theme = _mockupTheme(brightness);
    await tester.pumpWidget(
      MaterialApp(
        key: ValueKey(brightness),
        debugShowCheckedModeBanner: false,
        theme: theme,
        themeAnimationDuration: Duration.zero,
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: boundaryKey,
            child: Material(
              color: theme.colorScheme.surface,
              child: SizedBox(
                width: width,
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(boundaryKey),
      matchesGoldenFile(
        _frameUri(change, id, brightness, outputDir: outputDir),
      ),
    );
  }
}

/// Muted placeholder box for unchanged surrounding UI in a mockup frame.
class UnchangedPlaceholder extends StatelessWidget {
  const UnchangedPlaceholder({
    required this.label,
    this.height = 72,
    super.key,
  });

  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant, width: 1.5),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
  }
}
