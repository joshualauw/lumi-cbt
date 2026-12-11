import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/thought_list_query.dart';
import '../providers/thought_providers.dart';
import 'thought_sort_menu.dart';

/// Pill-shaped search and sort bar at the top of the Thoughts area.
class ThoughtSearchBar extends ConsumerStatefulWidget {
  const ThoughtSearchBar({super.key});

  @override
  ConsumerState<ThoughtSearchBar> createState() => _ThoughtSearchBarState();
}

class _ThoughtSearchBarState extends ConsumerState<ThoughtSearchBar> {
  late final TextEditingController _controller;
  final GlobalKey _sortButtonKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(thoughtListQueryProvider).query,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    ref.read(thoughtListQueryProvider.notifier).setQuery('');
  }

  Future<void> _openSort(ThoughtSort current) async {
    FocusScope.of(context).unfocus();
    final picked = await showThoughtSortMenu(
      context,
      anchorKey: _sortButtonKey,
      current: current,
    );
    if (picked != null && mounted) {
      ref.read(thoughtListQueryProvider.notifier).setSort(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final queryState = ref.watch(thoughtListQueryProvider);
    if (_controller.text != queryState.query) {
      _controller.value = TextEditingValue(
        text: queryState.query,
        selection: TextSelection.collapsed(offset: queryState.query.length),
      );
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.sm,
        Spacing.lg,
        Spacing.sm,
      ),
      child: Material(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              const SizedBox(width: Spacing.lg),
              Icon(Icons.search, color: colors.onSurfaceVariant),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: (value) => ref
                      .read(thoughtListQueryProvider.notifier)
                      .setQuery(value),
                  textInputAction: TextInputAction.search,
                  style: theme.textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (queryState.query.isNotEmpty)
                IconButton(
                  tooltip: 'Clear search',
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: _clear,
                  icon: const Icon(Icons.close),
                ),
              IconButton(
                key: _sortButtonKey,
                tooltip: 'Sort thoughts',
                style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => _openSort(queryState.sort),
                icon: const Icon(Icons.swap_vert),
              ),
              const SizedBox(width: Spacing.xs),
            ],
          ),
        ),
      ),
    );
  }
}
