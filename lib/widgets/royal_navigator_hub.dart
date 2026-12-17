import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../data/models/bible_models.dart';
import '../providers/bible_provider.dart';
import '../providers/locale_provider.dart';

/// Master-detail book list + side-by-side chapter card (hidden until a book is picked).
class RoyalNavigatorHub extends StatefulWidget {
  final List<Book>? booksOverride;
  final String? currentBookIdOverride;
  final int? currentChapterOverride;
  final void Function(Book book, int chapter)? onSelectPassage;
  final String? title;
  final String? languageCodeOverride;

  const RoyalNavigatorHub({
    super.key,
    this.booksOverride,
    this.currentBookIdOverride,
    this.currentChapterOverride,
    this.onSelectPassage,
    this.title,
    this.languageCodeOverride,
  });

  @override
  State<RoyalNavigatorHub> createState() => _RoyalNavigatorHubState();
}

class _RoyalNavigatorHubState extends State<RoyalNavigatorHub> {
  late Testament _selectedTestament;
  Book? _selectedBook; // Starts null so chapters card stays hidden until user picks a book.
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final bible = context.read<BibleProvider>();
    final books = widget.booksOverride ?? bible.books;
    final currentId = widget.currentBookIdOverride ?? bible.currentBook?.id;
    Book? currentBook;
    if (currentId != null) {
      for (final b in books) {
        if (b.id == currentId) {
          currentBook = b;
          break;
        }
      }
    }
    _selectedTestament = currentBook?.testament ??
        (books.isNotEmpty ? books.first.testament : Testament.oldTestament);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _pickChapter(Book book, int chapter) {
    HapticFeedback.selectionClick();
    if (widget.onSelectPassage != null) {
      widget.onSelectPassage!(book, chapter);
    } else {
      context.read<BibleProvider>().loadChapter(book.id, chapter);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bible = context.watch<BibleProvider>();
    final locale = context.watch<LocaleProvider>();
    final effectiveLang = widget.languageCodeOverride != null && locale.isAuto
        ? widget.languageCodeOverride!
        : locale.resolve(bible.currentVersion?.languageCode);
    final s = AppStrings.forCode(effectiveLang);

    final allBooks = widget.booksOverride ?? bible.books;
    final currentBookId = widget.currentBookIdOverride ?? bible.currentBook?.id;
    final currentChapter = widget.currentChapterOverride ?? bible.currentChapter;

    final q = _searchQuery.trim().toLowerCase();
    final hasOld = allBooks.any((b) => b.testament == Testament.oldTestament);
    final hasNew = allBooks.any((b) => b.testament == Testament.newTestament);
    final hasDeutero =
        allBooks.any((b) => b.testament == Testament.deuterocanonical);

    // Ensure selected testament exists in partial/NT-only Bibles.
    if (_selectedTestament == Testament.oldTestament && !hasOld && hasNew) {
      _selectedTestament = Testament.newTestament;
    }

    final filteredBooks = allBooks.where((b) {
      if (q.isNotEmpty) return b.name.toLowerCase().contains(q);
      return b.testament == _selectedTestament;
    }).toList();

    final pickedBook = _selectedBook;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Text(
          widget.title ?? s.booksAndChapters,
          style: theme.textTheme.titleMedium,
        ),
        actions: [
          IconButton(
            tooltip: s.cancel,
            onPressed: () => Navigator.pop(context),
            icon: Icon(LucideIcons.x, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                textInputAction: TextInputAction.search,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.2),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: s.searchBooksHint,
                  prefixIcon: const Icon(LucideIcons.search, size: 16),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 36,
                  ),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(LucideIcons.x, size: 15),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ),
            if (q.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  children: [
                    if (hasOld)
                      _testamentTab(s.oldCovenant, Testament.oldTestament),
                    if (hasOld && hasNew) const SizedBox(width: 8),
                    if (hasNew)
                      _testamentTab(s.newCovenant, Testament.newTestament),
                    if (hasDeutero) ...[
                      const SizedBox(width: 8),
                      _testamentTab(s.deuterocanon, Testament.deuterocanonical),
                    ],
                  ],
                ),
              ),
            Divider(height: 1, color: scheme.outlineVariant),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Left pane: scrollable LIST of books (full width until a book is picked)
                  Expanded(
                    flex: 11,
                    child: filteredBooks.isEmpty
                        ? Center(
                            child: Text(
                              s.noBooksMatch,
                              style: theme.textTheme.bodySmall,
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            itemCount: filteredBooks.length,
                            separatorBuilder: (_, _) => Divider(
                              height: 1,
                              indent: 16,
                              color: scheme.outlineVariant.withValues(alpha: 0.45),
                            ),
                            itemBuilder: (context, index) {
                              final book = filteredBooks[index];
                              final isSelected = pickedBook?.id == book.id;
                              final isReading = currentBookId == book.id;
                              return InkWell(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _selectedBook = book);
                                },
                                child: Container(
                                  color: isSelected
                                      ? scheme.primaryContainer.withValues(alpha: 0.65)
                                      : Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 13,
                                  ),
                                  child: Row(
                                    children: [
                                      if (isSelected)
                                        Container(
                                          width: 3,
                                          height: 18,
                                          margin: const EdgeInsets.only(right: 10),
                                          decoration: BoxDecoration(
                                            color: scheme.primary,
                                            borderRadius: BorderRadius.circular(2),
                                          ),
                                        ),
                                      Expanded(
                                        child: Text(
                                          book.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontSize: 14.5,
                                            fontWeight: isSelected || isReading
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: isSelected || isReading
                                                ? scheme.primary
                                                : scheme.onSurface,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${book.chapterCount}',
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: isSelected
                                              ? scheme.primary
                                              : scheme.onSurfaceVariant,
                                        ),
                                      ),
                                      if (pickedBook == null) ...[
                                        const SizedBox(width: 4),
                                        Icon(
                                          LucideIcons.chevronRight,
                                          size: 15,
                                          color: scheme.outline,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  // Right pane: HIDDEN initially; appears beside the book list once user picks a book!
                  if (pickedBook != null) ...[
                    VerticalDivider(width: 1, color: scheme.outlineVariant),
                    Expanded(
                      flex: 10,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Container(
                          key: ValueKey('side-${pickedBook.id}'),
                          color: scheme.surfaceContainerLow.withValues(alpha: 0.45),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 10, 6, 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            pickedBook.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(color: scheme.primary),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            s.chaptersCount(
                                              pickedBook.chapterCount,
                                            ),
                                            style: theme.textTheme.labelSmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: s.cancel,
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () =>
                                          setState(() => _selectedBook = null),
                                      icon: Icon(
                                        LucideIcons.x,
                                        size: 16,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Divider(height: 1, color: scheme.outlineVariant),
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final cols = constraints.maxWidth > 360
                                        ? 5
                                        : (constraints.maxWidth > 220 ? 4 : 3);
                                    return GridView.builder(
                                      padding: const EdgeInsets.all(12),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: cols,
                                        crossAxisSpacing: 8,
                                        mainAxisSpacing: 8,
                                      ),
                                      itemCount: pickedBook.chapterCount,
                                      itemBuilder: (context, index) {
                                        final chapter = index + 1;
                                        final selected =
                                            pickedBook.id == currentBookId &&
                                                chapter == currentChapter;
                                        return Material(
                                          color: selected
                                              ? scheme.primary
                                              : scheme.surface,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            side: BorderSide(
                                              color: selected
                                                  ? scheme.primary
                                                  : scheme.outlineVariant,
                                            ),
                                          ),
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            onTap: () => _pickChapter(
                                              pickedBook,
                                              chapter,
                                            ),
                                            child: Center(
                                              child: Text(
                                                '$chapter',
                                                style: theme
                                                    .textTheme.labelLarge
                                                    ?.copyWith(
                                                  color: selected
                                                      ? scheme.onPrimary
                                                      : scheme.onSurface,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _testamentTab(String label, Testament testament) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = _selectedTestament == testament;

    return Expanded(
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() {
              _selectedTestament = testament;
              _selectedBook = null;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
