import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The app bar title of the Things I like about me screens. An `AppBar` cuts
/// its title to one line, so this lets it wrap to a second, and grows the bar
/// with the text size so the second line is never clipped.
PreferredSizeWidget wrappingTitleAppBar(
  BuildContext context, {
  required String title,
  List<Widget> actions = const [],
}) {
  // Two lines of the 22 title text, each 28 high, at the user's text size. At
  // the normal size the bar keeps its usual height; above it, a little extra
  // keeps the second line from touching the bottom edge.
  final scale = MediaQuery.textScalerOf(context).scale(1);
  final twoLines = 2 * 28 * scale + 2;
  return AppBar(
    toolbarHeight: scale <= 1 ? kToolbarHeight : max(kToolbarHeight, twoLines),
    title: Text(
      title,
      maxLines: 2,
      softWrap: true,
      overflow: TextOverflow.ellipsis,
    ),
    actions: actions,
  );
}
