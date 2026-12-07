import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Goes back one screen, or to [fallback] when there is nothing to go back to
/// (for example after opening a screen by its path).
void popOrGo(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}
