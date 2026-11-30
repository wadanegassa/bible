import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../providers/bible_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/app_surface.dart';
import '../widgets/verse_action_toolbar.dart';
import '../widgets/verse_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String _submitted = '';

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BibleProvider>().loadHistory(notify: true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _search([String? value]) {
    final query = (value ?? _controller.text).trim();
    if (value != null) {
      _controller
        ..text = value
        ..selection = TextSelection.collapsed(offset: value.length);
    }
    if (query.isEmpty) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    setState(() => _submitted = query);
    context.read<BibleProvider>().search(query);
  }

  void _clear() {
    _controller.clear();
    setState(() => _submitted = '');
    context.read<BibleProvider>().search('');
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);
    final bible = context.watch<BibleProvider>();
    final version = bible.currentVersion?.shortName ??
        bible.currentTranslation.toUpperCase();
    final results = _submitted.isEmpty ? const [] : bible.searchResults;
    final hasQuery = _controller.text.trim().isNotEmpty;

    final Widget body;
    if (bible.isLoading && _submitted.isNotEmpty) {
      body = const Center(child: CircularProgressIndicator(strokeWidth: 2));
    } else if (_submitted.isEmpty) {
      body = _SearchHome(
        bible: bible,
        strings: s,
        onPick: _search,
      );
    } else if (results.isEmpty) {
      body = AppEmptyState(
        icon: LucideIcons.searchX,
        title: s.noVersesFound,
        subtitle: '$version · “$_submitted”',
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        itemCount: results.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Text(
                    s.searchResultsCount(results.length, version),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }
          final verse = results[i - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppSurface(
              padding: const EdgeInsets.fromLTRB(10, 6, 8, 8),
              onTap: () => VerseActionToolbar.show(context, verse, bible),
              child: VerseTile(
                verse: verse,
                showHeader: true,
                onBookmarkToggle: () => bible.toggleBookmark(verse),
                onTap: () => VerseActionToolbar.show(context, verse, bible),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(s.search),
        centerTitle: false,
      ),
      body: AppColumn(
        maxWidth: 720,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: _SearchField(
                controller: _controller,
                focusNode: _focus,
                hintText: s.searchBibleHint,
                versionLabel: version,
                showClear: hasQuery,
                focused: _focus.hasFocus,
                onChanged: (_) => setState(() {}),
                onSubmitted: _search,
                onClear: _clear,
                onSearchTap: () => _search(),
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final String versionLabel;
  final bool showClear;
  final bool focused;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final VoidCallback onSearchTap;

  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.versionLabel,
    required this.showClear,
    required this.focused,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: focused
              ? scheme.primary.withValues(alpha: 0.55)
              : scheme.outlineVariant,
          width: focused ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: focused ? 0.10 : 0.04),
            blurRadius: focused ? 18 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(
            LucideIcons.search,
            size: 18,
            color: focused ? scheme.primary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.25),
              decoration: InputDecoration(
                isDense: true,
                hintText: hintText,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 4),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              versionLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (showClear)
            IconButton(
              tooltip: s.clearAction,
              visualDensity: VisualDensity.compact,
              onPressed: onClear,
              icon: Icon(
                LucideIcons.x,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            IconButton(
              tooltip: s.search,
              visualDensity: VisualDensity.compact,
              onPressed: onSearchTap,
              icon: Icon(
                LucideIcons.arrowRight,
                size: 17,
                color: scheme.primary,
              ),
            ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }
}

class _SearchHome extends StatelessWidget {
  final BibleProvider bible;
  final AppStrings strings;
  final ValueChanged<String> onPick;

  const _SearchHome({
    required this.bible,
    required this.strings,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fontId = context.select<ThemeProvider, String>((t) => t.fontId);
    final suggestions = strings.searchSuggestionWords(bible.currentLanguageCode);
    final recent = bible.history.take(5).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      children: [
        AppSurface(
          emphasized: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  LucideIcons.bookOpen,
                  size: 18,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.search,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.searchVersionPrompt,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.4,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          strings.searchTryWordsLabel,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final word in suggestions)
              _SuggestionChip(
                label: word,
                fontId: fontId,
                onTap: () => onPick(word),
              ),
          ],
        ),
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            strings.searchRecentLabel,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in recent)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppSurface(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                onTap: () async {
                  final bookId = item['book_id']?.toString();
                  final chapterRaw = item['chapter'];
                  final chapter = chapterRaw is int
                      ? chapterRaw
                      : int.tryParse('$chapterRaw');
                  if (bookId == null || chapter == null) return;
                  await bible.loadChapter(bookId, chapter);
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                },
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.history,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _historyLabel(item),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: scheme.outline,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }

  String _historyLabel(Map<String, dynamic> item) {
    final book = item['book_name']?.toString() ??
        item['book_id']?.toString() ??
        '';
    final chapter = item['chapter'];
    if (chapter is int) return '$book $chapter';
    return book;
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;
  final String fontId;
  final VoidCallback onTap;

  const _SuggestionChip({
    required this.label,
    required this.fontId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.sparkles,
                size: 14,
                color: scheme.primary,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: AppTheme.reading(
                  fontId,
                  fontSize: 14.5,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
