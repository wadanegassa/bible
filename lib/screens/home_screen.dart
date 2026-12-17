import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/l10n/app_strings.dart';
import '../core/services/play_update_service.dart';
import '../core/theme/app_theme.dart';
import '../data/models/bible_models.dart';
import '../data/models/bible_version_models.dart';
import '../providers/bible_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/app_surface.dart';
import '../widgets/parallel_reader_view.dart';
import '../widgets/royal_navigator_hub.dart';
import '../widgets/verse_action_toolbar.dart';
import '../widgets/verse_card_creator.dart';
import '../widgets/verse_tile.dart';
import 'library_screen.dart';
import 'my_notes_screen.dart';
import 'plans_screen.dart';
import 'reminders_screen.dart';
import 'saved_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'strongs_dictionary_screen.dart';
import 'church_history_screen.dart';
import 'today_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scroll = ScrollController();
  final ValueNotifier<double?> _pinchFontSize = ValueNotifier<double?>(null);
  final ValueNotifier<int?> _pinchBadgePt = ValueNotifier<int?>(null);
  final Map<int, Offset> _activePointers = {};
  double? _pinchStartDist;
  double? _pinchStartFont;
  bool _isPinching = false;
  Timer? _pinchBadgeTimer;
  bool _focusMode = false;
  String? _shownPassage;
  String? _fontSyncedTranslation;
  final Set<String> _selectedVerseKeys = <String>{};

  bool get _selectionMode => _selectedVerseKeys.isNotEmpty;

  String _verseKey(Verse verse) =>
      verse.dbId?.toString() ?? '${verse.bookId}_${verse.chapter}_${verse.verse}';

  void _clearSelection() {
    if (_selectedVerseKeys.isEmpty) return;
    setState(() => _selectedVerseKeys.clear());
  }

  void _startOrToggleSelection(Verse verse) {
    final key = _verseKey(verse);
    setState(() {
      if (_selectedVerseKeys.contains(key)) {
        _selectedVerseKeys.remove(key);
      } else {
        _selectedVerseKeys.add(key);
      }
    });
  }

  List<Verse> _selectedVerses(BibleProvider bible) {
    return bible.verses
        .where((v) => _selectedVerseKeys.contains(_verseKey(v)))
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PlayUpdateService.instance.checkForUpdateOnce();
    });
  }

  @override
  void dispose() {
    _pinchBadgeTimer?.cancel();
    _pinchFontSize.dispose();
    _pinchBadgePt.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _handlePointerDown(PointerDownEvent event, bool canPinch) {
    _activePointers[event.pointer] = event.position;
    if (!canPinch || _activePointers.length != 2) return;

    final pts = _activePointers.values.toList(growable: false);
    final dist = (pts[0] - pts[1]).distance;
    _pinchStartDist = dist < 24.0 ? 24.0 : dist;
    _pinchStartFont =
        _pinchFontSize.value ?? context.read<ThemeProvider>().fontSize;
    _pinchBadgeTimer?.cancel();
    if (!_isPinching) {
      setState(() => _isPinching = true);
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_activePointers.containsKey(event.pointer)) return;
    _activePointers[event.pointer] = event.position;
    if (!_isPinching ||
        _activePointers.length < 2 ||
        _pinchStartDist == null ||
        _pinchStartFont == null) {
      return;
    }

    final pts = _activePointers.values.toList(growable: false);
    final dist = (pts[0] - pts[1]).distance;
    final scale = (dist / _pinchStartDist!).clamp(0.45, 2.5);
    final next = (_pinchStartFont! * scale).clamp(13.0, 36.0);
    final smooth = (next * 4).round() / 4.0;
    _pinchFontSize.value = smooth;
    _pinchBadgePt.value = smooth.round();
  }

  void _handlePointerEnd(int pointerId) {
    _activePointers.remove(pointerId);
    if (!_isPinching || _activePointers.length >= 2) return;

    final finalSize = _pinchFontSize.value;
    _pinchStartDist = null;
    _pinchStartFont = null;

    if (finalSize != null) {
      context.read<ThemeProvider>().setFontSize(finalSize);
      _pinchFontSize.value = null;
    }

    _pinchBadgeTimer?.cancel();
    _pinchBadgeTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) _pinchBadgePt.value = null;
    });
    setState(() => _isPinching = false);
  }

  void _openBookPicker() {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const RoyalNavigatorHub(),
      ),
    );
  }

  void _resetScrollOnNewPassage(BibleProvider bible) {
    final passage =
        '${bible.currentTranslation}.${bible.currentBook?.id}.${bible.currentChapter}';
    if (passage == _shownPassage) return;
    _shownPassage = passage;
    if (_selectedVerseKeys.isNotEmpty) {
      _selectedVerseKeys.clear();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _syncReadingFont(BibleProvider bible) {
    if (bible.isInitializing) return;
    final id = bible.currentTranslation;
    if (id.isEmpty || id == _fontSyncedTranslation) return;
    _fontSyncedTranslation = id;
    final lang = bible.currentLanguageCode;
    final script = bible.currentVersion?.script;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ThemeProvider>().syncForBible(
            languageCode: lang,
            script: script,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Consumer<BibleProvider>(
      builder: (context, bible, _) {
        _resetScrollOnNewPassage(bible);
        _syncReadingFont(bible);
        final ready = !bible.isInitializing &&
            bible.errorMessage == null &&
            bible.verses.isNotEmpty;

        final readerScrollable = CustomScrollView(
          controller: _scroll,
          scrollCacheExtent: const ScrollCacheExtent.pixels(640),
          physics: _isPinching ? const NeverScrollableScrollPhysics() : null,
          slivers: [
            ..._body(context, bible, s),
          ],
        );

        final readerStack = Stack(
          children: [
            if (bible.parallelEnabled && ready)
              ParallelReaderView(
                bible: bible,
                primaryPane: readerScrollable,
                fontSizeListenable: _pinchFontSize,
                freezeScroll: _isPinching,
              )
            else
              readerScrollable,
            Positioned(
              top: 14,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: ValueListenableBuilder<int?>(
                    valueListenable: _pinchBadgePt,
                    builder: (context, pt, _) {
                      final scheme = Theme.of(context).colorScheme;
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 160),
                        child: pt == null
                            ? const SizedBox.shrink()
                            : Container(
                                key: const ValueKey('pinch_badge'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHigh
                                      .withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: scheme.outlineVariant),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.16),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      LucideIcons.type,
                                      size: 14,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$pt pt',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(color: scheme.primary),
                                    ),
                                  ],
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (ready && _selectionMode)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: _VerseSelectionBar(
                    count: _selectedVerseKeys.length,
                    strings: s,
                    onClear: _clearSelection,
                    onCopy: () {
                      final verses = _selectedVerses(bible);
                      if (verses.isEmpty) return;
                      Clipboard.setData(
                        ClipboardData(text: bible.formatVersesCopy(verses)),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.verseCopied)),
                      );
                      _clearSelection();
                    },
                    onShare: () {
                      final verses = _selectedVerses(bible);
                      if (verses.isEmpty) return;
                      final text = bible.formatVersesCopy(verses);
                      if (verses.length == 1) {
                        VerseCardCreator.show(
                          context,
                          verses.first,
                          shareText: text,
                        );
                      } else {
                        SharePlus.instance.share(ShareParams(text: text));
                      }
                      _clearSelection();
                    },
                    onBookmark: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final verses = _selectedVerses(bible);
                      for (final v in verses) {
                        if (!v.isBookmarked) {
                          await bible.toggleBookmark(v);
                        }
                      }
                      messenger.showSnackBar(
                        SnackBar(content: Text(s.savedLabel)),
                      );
                      if (!mounted) return;
                      _clearSelection();
                    },
                    onHighlight: (color) async {
                      final verses = _selectedVerses(bible);
                      await bible.updateHighlights(verses, color);
                      if (!mounted) return;
                      _clearSelection();
                    },
                  ),
                ),
              )
            else if (ready && !_focusMode)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Center(
                      child: _PassageControls(
                        bible: bible,
                        strings: s,
                        onPickPassage: _openBookPicker,
                      ),
                    ),
                  ),
                ),
              )
            else if (ready && _focusMode)
              Positioned(
                left: 16,
                right: 16,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FocusChipButton(
                          icon: LucideIcons.bookOpen,
                          label: bible.currentBook?.name ?? s.booksAndChapters,
                          onTap: _openBookPicker,
                        ),
                        _FocusChipButton(
                          icon: LucideIcons.minimize2,
                          label: s.showControls,
                          emphasized: true,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _focusMode = false);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );

        final bodyContent = _focusMode
            ? SafeArea(top: true, bottom: false, child: readerStack)
            : readerStack;

        final mainContent = Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (e) => _handlePointerDown(e, ready),
          onPointerMove: _handlePointerMove,
          onPointerUp: (e) => _handlePointerEnd(e.pointer),
          onPointerCancel: (e) => _handlePointerEnd(e.pointer),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: ready &&
                    !bible.parallelEnabled &&
                    !_isPinching &&
                    !_selectionMode
                ? (details) {
                    final v = details.primaryVelocity ?? 0;
                    if (v.abs() < 450) return;
                    HapticFeedback.selectionClick();
                    v < 0 ? bible.nextChapter() : bible.prevChapter();
                  }
                : null,
            child: bodyContent,
          ),
        );

        return PopScope(
          canPop: !_selectionMode,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _selectionMode) {
              _clearSelection();
            }
          },
          child: Scaffold(
            appBar: _focusMode
                ? null
                : _StaticReaderAppBar(
                    bible: bible,
                    strings: s,
                    focusMode: _focusMode,
                    onToggleFocusMode: () =>
                        setState(() => _focusMode = !_focusMode),
                  ),
            body: mainContent,
          ),
        );
      },
    );
  }

  List<Widget> _body(
    BuildContext context,
    BibleProvider bible,
    AppStrings s,
  ) {
    final theme = Theme.of(context);

    if (bible.isInitializing) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(height: 16),
                Text(
                  bible.loadingMessage ?? s.openingBible,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ];
    }

    if (bible.errorMessage != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyState(
            icon: LucideIcons.cloudOff,
            title: s.appTitle,
            subtitle: bible.errorMessage!,
            actionLabel: s.retryAction,
            onAction: () => bible.init(),
          ),
        ),
      ];
    }

    if (bible.verses.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyState(
            icon: LucideIcons.bookOpen,
            title: s.chooseBookChapter,
            subtitle: s.booksAndChapters,
            actionLabel: s.booksAndChapters,
            onAction: _openBookPicker,
          ),
        ),
      ];
    }

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            bible.parallelEnabled ? 4 : 14,
            6,
            bible.parallelEnabled ? 4 : 14,
            8,
          ),
          child: AppColumn(
            maxWidth: 680,
            child: Text(
              s.chapterTitle(bible.currentChapter),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          bible.parallelEnabled ? 4 : 14,
          0,
          bible.parallelEnabled ? 4 : 14,
          0,
        ),
        sliver: SliverList.builder(
          itemCount: bible.verses.length,
          itemBuilder: (context, index) {
            final verse = bible.verses[index];
            final key = _verseKey(verse);
            final selected = _selectedVerseKeys.contains(key);
            return ValueListenableBuilder<double?>(
              key: ValueKey('v_${verse.dbId ?? verse.id}'),
              valueListenable: _pinchFontSize,
              builder: (context, fontOverride, _) => RepaintBoundary(
                child: AppColumn(
                  maxWidth: 680,
                  child: VerseTile(
                    verse: verse,
                    fontSizeOverride: fontOverride,
                    selected: selected,
                    selectionMode: _selectionMode,
                    onBookmarkToggle: () => bible.toggleBookmark(verse),
                    onLongPress: () {
                      HapticFeedback.mediumImpact();
                      _startOrToggleSelection(verse);
                    },
                    onTap: () {
                      HapticFeedback.selectionClick();
                      if (_selectionMode) {
                        _startOrToggleSelection(verse);
                        return;
                      }
                      VerseActionToolbar.show(
                        context,
                        verse,
                        bible,
                        onSelectMore: () {
                          HapticFeedback.mediumImpact();
                          _startOrToggleSelection(verse);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: _selectionMode ? 88 : (_focusMode ? 48 : 112),
        ),
      ),
    ];
  }
}

class _VerseSelectionBar extends StatelessWidget {
  final int count;
  final AppStrings strings;
  final VoidCallback onClear;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final ValueChanged<String?> onHighlight;

  const _VerseSelectionBar({
    required this.count,
    required this.strings,
    required this.onClear,
    required this.onCopy,
    required this.onShare,
    required this.onBookmark,
    required this.onHighlight,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = VerseActionToolbar.highlightColors;

    return Material(
      elevation: 6,
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 6, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.versesSelected(count),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _SelectionIconButton(
                  icon: LucideIcons.copy,
                  tooltip: strings.copy,
                  onTap: onCopy,
                ),
                _SelectionIconButton(
                  icon: LucideIcons.bookmarkPlus,
                  tooltip: strings.bookmarks,
                  onTap: onBookmark,
                ),
                _SelectionIconButton(
                  icon: LucideIcons.share2,
                  tooltip: strings.share,
                  onTap: onShare,
                ),
                _SelectionIconButton(
                  icon: LucideIcons.x,
                  tooltip: strings.cancel,
                  onTap: onClear,
                ),
              ],
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 28,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: colors.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Tooltip(
                      message: strings.clearHighlight,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onHighlight(null);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: scheme.outline),
                          ),
                          child: Icon(
                            LucideIcons.eraser,
                            size: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  final entry = colors.entries.elementAt(index - 1);
                  return Tooltip(
                    message: entry.key,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onHighlight(VerseActionToolbar.hexOf(entry.value));
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: entry.value,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.12),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectionIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _SelectionIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      tooltip: tooltip,
      onPressed: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      icon: Icon(icon, size: 18, color: scheme.primary),
    );
  }
}

class _StaticReaderAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final BibleProvider bible;
  final AppStrings strings;
  final bool focusMode;
  final VoidCallback onToggleFocusMode;

  const _StaticReaderAppBar({
    required this.bible,
    required this.strings,
    required this.focusMode,
    required this.onToggleFocusMode,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 2);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final book = bible.currentBook?.name;
    final chapter = bible.currentChapter;
    final title = book == null || book.isEmpty
        ? strings.appTitle
        : '$book ${chapter ?? ''}'.trim();

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.serif(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      actions: [
        _VersionMenu(bible: bible, strings: strings),
        const SizedBox(width: 2),
        IconButton(
          tooltip: strings.parallelReading,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          onPressed: () {
            HapticFeedback.selectionClick();
            if (bible.parallelEnabled) {
              bible.toggleParallel();
            } else {
              showParallelVersionPicker(context, bible);
            }
          },
          style: bible.parallelEnabled
              ? IconButton.styleFrom(
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.primary,
                )
              : null,
          icon: Icon(
            LucideIcons.columns,
            size: 18,
            color: bible.parallelEnabled ? scheme.primary : scheme.onSurface,
          ),
        ),
        IconButton(
          tooltip: strings.search,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          icon: const Icon(LucideIcons.search, size: 18),
          onPressed: () {
            HapticFeedback.selectionClick();
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            );
          },
        ),
        _MoreMenuButton(
          bible: bible,
          strings: strings,
          focusMode: focusMode,
          onToggleFocusMode: onToggleFocusMode,
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2),
        child: LinearProgressIndicator(
          value: bible.bookProgress.clamp(0.0, 1.0),
          minHeight: 2,
          backgroundColor: Colors.transparent,
          color: scheme.primary.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _MoreMenuButton extends StatelessWidget {
  final BibleProvider bible;
  final AppStrings strings;
  final bool focusMode;
  final VoidCallback onToggleFocusMode;

  const _MoreMenuButton({
    required this.bible,
    required this.strings,
    required this.focusMode,
    required this.onToggleFocusMode,
  });

  void _push(
    BuildContext context,
    Widget Function(VoidCallback backToReader) builder,
  ) {
    final nav = Navigator.of(context);
    void backToReader() => nav.popUntil((r) => r.isFirst);
    nav.push(MaterialPageRoute(builder: (_) => builder(backToReader)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      tooltip: strings.appTitle,
      icon: const Icon(LucideIcons.moreVertical, size: 19),
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      onSelected: (value) {
        HapticFeedback.selectionClick();
        switch (value) {
          case 'today':
            _push(context, (back) => TodayScreen(onOpenReader: back));
            break;
          case 'notes':
            _push(context, (back) => MyNotesScreen(onOpenReader: back));
            break;
          case 'saved':
            _push(context, (back) => SavedScreen(onOpenReader: back));
            break;
          case 'strongs':
            _push(context, (_) => const StrongsDictionaryScreen());
            break;
          case 'church_history':
            _push(context, (_) => const ChurchHistoryScreen());
            break;
          case 'plans':
            _push(context, (back) => PlansScreen(onOpenReader: back));
            break;
          case 'reminders':
            _push(context, (_) => const RemindersScreen());
            break;
          case 'library':
            _push(context, (_) => const LibraryScreen());
            break;
          case 'focus':
            onToggleFocusMode();
            break;
          case 'settings':
            _push(context, (_) => const SettingsScreen());
            break;
          case 'share':
            SharePlus.instance.share(
              ShareParams(
                text: '${strings.appTitle} · ${strings.byLiq}',
              ),
            );
            break;
        }
      },
      itemBuilder: (context) => [
        _menuItem(context, 'today', LucideIcons.sunrise, strings.menuToday),
        _menuItem(context, 'notes', LucideIcons.fileEdit, strings.menuMyNotes),
        _menuItem(context, 'saved', LucideIcons.bookmark, strings.menuSaved),
        _menuItem(context, 'strongs', LucideIcons.languages, strings.menuStrongs),
        _menuItem(
          context,
          'church_history',
          LucideIcons.landmark,
          strings.menuChurchHistory,
        ),
        _menuItem(context, 'plans', LucideIcons.calendarCheck, strings.menuPlans),
        _menuItem(context, 'reminders', LucideIcons.bellRing, strings.menuReminders),
        _menuItem(context, 'library', LucideIcons.library, strings.menuLibrary),
        _menuItem(
          context,
          'focus',
          focusMode ? LucideIcons.minimize2 : LucideIcons.maximize2,
          focusMode ? strings.showControls : strings.focusMode,
        ),
        const PopupMenuDivider(),
        _menuItem(context, 'settings', LucideIcons.settings, strings.menuSettings),
        PopupMenuItem<String>(
          value: 'share',
          child: Row(
            children: [
              Icon(LucideIcons.share2, size: 18, color: scheme.primary),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  strings.menuShareApp,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  PopupMenuItem<String> _menuItem(
    BuildContext context,
    String value,
    IconData icon,
    String label,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom on-screen controls: previous · open books · next.
class _PassageControls extends StatelessWidget {
  final BibleProvider bible;
  final AppStrings strings;
  final VoidCallback onPickPassage;

  const _PassageControls({
    required this.bible,
    required this.strings,
    required this.onPickPassage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final books = bible.books;
    final book = bible.currentBook;
    final chapter = bible.currentChapter ?? 1;
    final index = book == null ? -1 : books.indexWhere((b) => b.id == book.id);
    final hasPrev = chapter > 1 || index > 0;
    final hasNext = book != null &&
        (chapter < book.chapterCount || (index != -1 && index < books.length - 1));

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavCircle(
            icon: LucideIcons.chevronLeft,
            tooltip: strings.previousChapter,
            enabled: hasPrev,
            onTap: () {
              HapticFeedback.selectionClick();
              bible.prevChapter();
            },
          ),
          Tooltip(
            message: strings.chooseBookChapter,
            child: Material(
              color: scheme.primary,
              shape: const CircleBorder(),
              elevation: theme.brightness == Brightness.dark ? 6 : 3,
              shadowColor: Colors.black.withValues(alpha: 0.35),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onPickPassage();
                },
                child: SizedBox(
                  width: 58,
                  height: 58,
                  child: Icon(
                    LucideIcons.bookOpen,
                    color: scheme.onPrimary,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
          _NavCircle(
            icon: LucideIcons.chevronRight,
            tooltip: strings.nextChapter,
            enabled: hasNext,
            onTap: () {
              HapticFeedback.selectionClick();
              bible.nextChapter();
            },
          ),
        ],
      ),
    );
  }
}

class _NavCircle extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  const _NavCircle({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: CircleBorder(side: BorderSide(color: scheme.outlineVariant)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: enabled ? scheme.onSurface : scheme.outline,
            ),
          ),
        ),
      ),
    );
  }
}

class _FocusChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool emphasized;

  const _FocusChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = emphasized
        ? scheme.primary
        : scheme.surface.withValues(alpha: 0.94);
    final fg = emphasized ? scheme.onPrimary : scheme.onSurface;
    return Material(
      color: bg,
      shape: StadiumBorder(
        side: BorderSide(
          color: emphasized ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.28),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 130),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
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

class _VersionMenu extends StatelessWidget {
  final BibleProvider bible;
  final AppStrings strings;

  const _VersionMenu({required this.bible, required this.strings});

  @override
  Widget build(BuildContext context) {
    final versions = bible.versionCardVersions;
    if (versions.isEmpty) return const SizedBox.shrink();
    final current = bible.currentVersion ?? versions.first;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: PopupMenuButton<String>(
        tooltip: strings.changeVersion,
        position: PopupMenuPosition.under,
        offset: const Offset(0, 6),
        constraints: const BoxConstraints(minWidth: 260, maxWidth: 320),
        onSelected: (id) {
          if (id == '__library__') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LibraryScreen()),
            );
            return;
          }
          HapticFeedback.selectionClick();
          bible.setTranslation(id);
        },
        itemBuilder: (context) {
          return [
            for (final v in versions) _item(context, v),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              value: '__library__',
              child: Row(
                children: [
                  Icon(
                    LucideIcons.plus,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    strings.moreBibles,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ],
              ),
            ),
          ];
        },
        child: IgnorePointer(
          child: AppPill(
            label: current.shortName,
            trailingIcon: LucideIcons.chevronDown,
            onTap: () {},
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _item(BuildContext context, BibleVersion v) {
    final theme = Theme.of(context);
    final selected = v.id == bible.currentTranslation;
    return PopupMenuItem<String>(
      value: v.id,
      height: 58,
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: selected
                ? Icon(LucideIcons.check, size: 17, color: theme.colorScheme.primary)
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  v.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? theme.colorScheme.primary : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    v.shortName,
                    if (v.language.isNotEmpty) v.language,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
