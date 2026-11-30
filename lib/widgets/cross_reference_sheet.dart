import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/services/cross_reference_service.dart';
import '../core/services/study_pack_service.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/verse_text.dart';
import '../data/models/bible_models.dart';
import '../providers/bible_provider.dart';
import '../providers/theme_provider.dart';

/// App's Ethiopian Cross logo tinted cleanly for cross-reference buttons.
class AppCrossIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const AppCrossIcon({super.key, this.size = 15.5, this.color});

  @override
  Widget build(BuildContext context) {
    return ImageIcon(
      const AssetImage('assets/icon/cross_glyph.png'),
      size: size,
      color: color,
    );
  }
}

class InlineCrossRefPanel extends StatefulWidget {
  final Verse verse;
  final VoidCallback onClose;

  const InlineCrossRefPanel({
    super.key,
    required this.verse,
    required this.onClose,
  });

  @override
  State<InlineCrossRefPanel> createState() => _InlineCrossRefPanelState();
}

class _InlineCrossRefPanelState extends State<InlineCrossRefPanel> {
  bool _loading = true;
  bool _isChapterContext = false;
  bool _showAll = false;
  List<_ResolvedCrossRef> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant InlineCrossRefPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.verse.id != widget.verse.id) {
      _showAll = false;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final bible = context.read<BibleProvider>();
    if (!StudyPackService.instance.hasCrossReferences &&
        !StudyPackService.instance.isInstalled) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _isChapterContext = false;
        _loading = false;
      });
      return;
    }

    try {
      final result = await CrossReferenceService.instance.getForVerse(
        widget.verse.bookId,
        widget.verse.chapter,
        widget.verse.verse,
      );

      final resolved = <_ResolvedCrossRef>[];
      for (final target in result.targets) {
        final verses = await bible.getVersesForCrossRef(target);
        resolved.add(_ResolvedCrossRef(target: target, verses: verses));
      }

      if (!mounted) return;
      setState(() {
        _items = resolved;
        _isChapterContext = result.isChapterContext;
        _loading = false;
      });
      return;
    } on StudyPackNotInstalledException {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _isChapterContext = false;
        _loading = false;
      });
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bible = context.watch<BibleProvider>();
    final s = AppStrings.of(context);
    final visibleItems = _showAll ? _items : _items.take(4).toList();

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 6, 4, 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.22 : 0.04,
            ),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3.5, color: scheme.primary),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppCrossIcon(
                          size: 15,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${s.crossReferences} · ${widget.verse.reference}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: s.cancel,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            LucideIcons.x,
                            size: 15,
                            color: scheme.onSurfaceVariant,
                          ),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            widget.onClose();
                          },
                        ),
                      ],
                    ),
                    if (!_loading && _isChapterContext && _items.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '${widget.verse.bookName} ${widget.verse.chapter}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    else if (_items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          s.noCrossReferences,
                          style: theme.textTheme.bodySmall,
                        ),
                      )
                    else ...[
                      for (var i = 0; i < visibleItems.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 12,
                            color: scheme.outlineVariant.withValues(alpha: 0.6),
                          ),
                        _CrossRefRow(
                          item: visibleItems[i],
                          bible: bible,
                        ),
                      ],
                      if (_items.length > 4)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                              ),
                              onPressed: () =>
                                  setState(() => _showAll = !_showAll),
                              icon: Icon(
                                _showAll
                                    ? LucideIcons.chevronUp
                                    : LucideIcons.chevronDown,
                                size: 14,
                              ),
                              label: Text(
                                _showAll
                                    ? 'Show fewer'
                                    : 'Show all ${_items.length}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CrossRefRow extends StatelessWidget {
  final _ResolvedCrossRef item;
  final BibleProvider bible;

  const _CrossRefRow({required this.item, required this.bible});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final target = item.target;
    final bookName = bible.getBookName(target.bookId);
    final label = target.formatted(bookName);
    final preview = item.verses.isEmpty
        ? null
        : item.verses.map((v) => cleanVerseText(v.text)).join(' ');
    final bookExists = bible.books.any((b) => b.id == target.bookId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (bookExists) ...[
              IconButton(
                tooltip: AppStrings.of(context).parallelReading,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                padding: EdgeInsets.zero,
                icon: Icon(
                  LucideIcons.columns,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  bible.openReferenceInParallel(
                    target.bookId,
                    target.startChapter,
                  );
                },
              ),
              IconButton(
                tooltip: AppStrings.of(context).readChapter,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                padding: EdgeInsets.zero,
                icon: Icon(
                  LucideIcons.arrowUpRight,
                  size: 15,
                  color: scheme.primary,
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  bible.loadChapter(target.bookId, target.startChapter);
                },
              ),
            ],
          ],
        ),
        if (preview != null && preview.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 6),
            child: Text(
              preview,
              style: AppTheme.reading(
                context.select<ThemeProvider, String>((t) => t.fontId),
                fontSize: 13.8,
                height: 1.48,
                color: scheme.onSurface,
              ),
            ),
          )
        else
          Text(
            AppStrings.of(context).outsideTranslationScope,
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}

class _ResolvedCrossRef {
  final CrossRefTarget target;
  final List<Verse> verses;

  const _ResolvedCrossRef({required this.target, required this.verses});
}
