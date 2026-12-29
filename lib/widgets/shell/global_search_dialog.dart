import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../themes/app_colors.dart';

/// A single row in the global search results.
class GlobalSearchEntry {
  final String category;
  final String title;
  final String? subtitle;
  final IconData icon;
  final int destinationIndex;

  const GlobalSearchEntry({
    required this.category,
    required this.title,
    required this.icon,
    required this.destinationIndex,
    this.subtitle,
  });
}

/// Command-palette style search available from the top bar and Ctrl+K.
/// Searches menu destinations, raw materials and products in one place.
Future<void> showGlobalSearch(
  BuildContext context, {
  required List<GlobalSearchEntry> entries,
  required ValueChanged<GlobalSearchEntry> onSelected,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) =>
        _GlobalSearchDialog(entries: entries, onSelected: onSelected),
  );
}

class _GlobalSearchDialog extends StatefulWidget {
  final List<GlobalSearchEntry> entries;
  final ValueChanged<GlobalSearchEntry> onSelected;

  const _GlobalSearchDialog({required this.entries, required this.onSelected});

  @override
  State<_GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends State<_GlobalSearchDialog> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  int _highlighted = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<GlobalSearchEntry> get _results {
    final query = _controller.text.trim().toLowerCase();
    if (query.isEmpty) return widget.entries.take(8).toList();
    return widget.entries
        .where(
          (e) =>
              e.title.toLowerCase().contains(query) ||
              (e.subtitle?.toLowerCase().contains(query) ?? false) ||
              e.category.toLowerCase().contains(query),
        )
        .take(12)
        .toList();
  }

  void _open(GlobalSearchEntry entry) {
    Navigator.of(context).pop();
    widget.onSelected(entry);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final results = _results;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown &&
        results.isNotEmpty) {
      setState(() => _highlighted = (_highlighted + 1) % results.length);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp && results.isNotEmpty) {
      setState(
        () =>
            _highlighted = (_highlighted - 1 + results.length) % results.length,
      );
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter && results.isNotEmpty) {
      _open(results[_highlighted.clamp(0, results.length - 1)]);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      Navigator.of(context).pop();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final results = _results;
    if (_highlighted >= results.length) _highlighted = 0;

    String? previousCategory;

    return Dialog(
      alignment: Alignment.topCenter,
      insetPadding: const EdgeInsets.only(
        top: 96,
        left: 24,
        right: 24,
        bottom: 24,
      ),
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 520),
        child: Focus(
          onKeyEvent: _handleKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: TextField(
                  controller: _controller,
                  focusNode: _searchFocus,
                  onChanged: (_) => setState(() => _highlighted = 0),
                  style: const TextStyle(fontSize: 15),
                  decoration: InputDecoration(
                    hintText:
                        l10n?.globalSearchHint ??
                        'Cari menu, bahan, atau produk…',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    filled: false,
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _controller.clear();
                              setState(() => _highlighted = 0);
                            },
                          ),
                  ),
                ),
              ),
              Divider(
                height: 1,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
              if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(28),
                  child: Text(
                    l10n?.globalSearchNoResults(_controller.text) ??
                        'Tidak ada hasil untuk "${_controller.text}".',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final entry = results[index];
                      final showCategory = entry.category != previousCategory;
                      previousCategory = entry.category;
                      final selected = index == _highlighted;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showCategory)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
                              child: Text(
                                entry.category.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.9,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          Material(
                            color: selected
                                ? context.appColors.accentSurface
                                : Colors.transparent,
                            child: InkWell(
                              onTap: () => _open(entry),
                              onHover: (_) =>
                                  setState(() => _highlighted = index),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      entry.icon,
                                      size: 18,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                          if (entry.subtitle != null)
                                            Text(
                                              entry.subtitle!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (selected)
                                      Icon(
                                        Icons.keyboard_return,
                                        size: 15,
                                        color: context.appColors.accent,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                ),
                child: Text(
                  l10n?.globalSearchFooterHint ??
                      '↑↓ pilih · Enter buka · Esc tutup',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
