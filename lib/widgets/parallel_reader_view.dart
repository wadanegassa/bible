import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../data/models/bible_models.dart';
import '../data/models/bible_version_models.dart';
import '../providers/bible_provider.dart';
import '../screens/library_screen.dart';
import 'royal_navigator_hub.dart';
import 'verse_action_toolbar.dart';
import 'verse_tile.dart';

/// Opens a clean bottom sheet showing ONLY downloaded Bible versions to start
/// or switch Left-Right Parallel reading.
Future<void> showParallelVersionPicker(
  BuildContext context,
  BibleProvider bible, {
  bool forPrimary = false,
}) async {
  final s = AppStrings.read(context);
  final versions = bible.parallelPickerVersions;
  final activeId =
      forPrimary ? bible.currentTranslation : bible.parallelTranslation;

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final scheme = theme.colorScheme;
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.columns, size: 18, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.parallelReading,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.48,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: versions.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                  itemBuilder: (_, index) {
                    final BibleVersion v = versions[index];
                    final isCurrentPrimary = v.id == bible.currentTranslation;
                    final isSelected = bible.parallelEnabled && v.id == activeId;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      leading: CircleAvatar(
                        radius: 17,
                        backgroundColor: isSelected
                            ? scheme.primary
                            : scheme.surfaceContainerLow,
                        child: Icon(
                          isSelected ? LucideIcons.check : LucideIcons.bookOpen,
                          size: 16,
                          color: isSelected
                              ? scheme.onPrimary
                              : scheme.primary,
                        ),
                      ),
                      title: Text(
                        v.fullname,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        isCurrentPrimary && !forPrimary
                            ? '${v.shortName} · ${v.language} · Primary'
                            : '${v.shortName} · ${v.language}',
                        style: theme.textTheme.bodySmall,
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.pop(ctx);
                        if (forPrimary) {
                          bible.setTranslation(v.id);
                        } else {
                          bible.openParallelWithVersion(v.id);
                        }
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LibraryScreen()),
                  );
                },
                icon: const Icon(LucideIcons.download, size: 16),
                label: Text(s.moreBibles),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class ParallelReaderView extends StatefulWidget {
  final BibleProvider bible;
  final Widget primaryPane;
  final ValueListenable<double?>? fontSizeListenable;
  final bool freezeScroll;

  const ParallelReaderView({
    super.key,
    required this.bible,
    required this.primaryPane,
    this.fontSizeListenable,
    this.freezeScroll = false,
  });

  @override
  State<ParallelReaderView> createState() => _ParallelReaderViewState();
}

class _ParallelReaderViewState extends State<ParallelReaderView> {
  double? _dragRatio;

  @override
  void didUpdateWidget(covariant ParallelReaderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_dragRatio != null &&
        oldWidget.bible.parallelRatio != widget.bible.parallelRatio) {
      _dragRatio = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bible = widget.bible;
    final swapped = bible.parallelSwapped;
    final secondaryPane = _SecondaryBiblePane(
      bible: bible,
      fontSizeListenable: widget.fontSizeListenable,
      freezeScroll: widget.freezeScroll,
    );

    final leftPane = swapped ? secondaryPane : widget.primaryPane;
    final rightPane = swapped ? widget.primaryPane : secondaryPane;

    final leftLabel = swapped
        ? (bible.parallelVersion?.shortName ??
            bible.parallelTranslation.toUpperCase())
        : (bible.currentVersion?.shortName ??
            bible.currentTranslation.toUpperCase());
    final rightLabel = swapped
        ? (bible.currentVersion?.shortName ??
            bible.currentTranslation.toUpperCase())
        : (bible.parallelVersion?.shortName ??
            bible.parallelTranslation.toUpperCase());

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        const dividerWidth = 26.0;
        final usable = (totalWidth - dividerWidth).clamp(160.0, double.infinity);
        final activeRatio = _dragRatio ?? bible.parallelRatio;
        final leftWidth =
            (usable * activeRatio).clamp(usable * 0.28, usable * 0.72);
        final rightWidth = usable - leftWidth;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: leftWidth, child: leftPane),
            _DashedCenterDivider(
              width: dividerWidth,
              leftLabel: leftLabel,
              rightLabel: rightLabel,
              synced: bible.parallelSynced,
              onDragDelta: (dx) {
                setState(() {
                  final next = ((leftWidth + dx) / usable).clamp(0.28, 0.72);
                  _dragRatio = next;
                });
              },
              onDragEnd: () {
                final finalRatio = _dragRatio;
                _dragRatio = null;
                if (finalRatio != null) {
                  bible.setParallelRatio(finalRatio);
                  bible.commitParallelRatio();
                }
              },
              onTapLeftVersion: () => showParallelVersionPicker(
                context,
                bible,
                forPrimary: !swapped,
              ),
              onTapRightVersion: () => showParallelVersionPicker(
                context,
                bible,
                forPrimary: swapped,
              ),
              onTapSync: () {
                HapticFeedback.selectionClick();
                bible.setParallelSynced(!bible.parallelSynced);
              },
              onSwap: () {
                HapticFeedback.mediumImpact();
                bible.swapParallelPanes();
              },
            ),
            SizedBox(width: rightWidth, child: rightPane),
          ],
        );
      },
    );
  }
}

class _DashedCenterDivider extends StatelessWidget {
  final double width;
  final String leftLabel;
  final String rightLabel;
  final bool synced;
  final ValueChanged<double> onDragDelta;
  final VoidCallback onDragEnd;
  final VoidCallback onTapLeftVersion;
  final VoidCallback onTapRightVersion;
  final VoidCallback onTapSync;
  final VoidCallback onSwap;

  const _DashedCenterDivider({
    required this.width,
    required this.leftLabel,
    required this.rightLabel,
    required this.synced,
    required this.onDragDelta,
    required this.onDragEnd,
    required this.onTapLeftVersion,
    required this.onTapRightVersion,
    required this.onTapSync,
    required this.onSwap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (d) => onDragDelta(d.delta.dx),
      onHorizontalDragEnd: (_) => onDragEnd(),
      child: SizedBox(
        width: width,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DashedLinePainter(
                  color: scheme.outline.withValues(alpha: 0.55),
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SidewaysVersionTag(
                  label: leftLabel,
                  onTap: onTapLeftVersion,
                ),
                const SizedBox(height: 16),
                _SidewaysVersionTag(
                  label: rightLabel,
                  onTap: onTapRightVersion,
                ),
                const SizedBox(height: 22),
                Tooltip(
                  message: synced
                      ? 'Synced · Tap to unlock, hold to swap sides'
                      : 'Independent · Tap to sync, hold to swap sides',
                  child: Material(
                    color: synced ? scheme.primary : scheme.surfaceContainerHigh,
                    shape: CircleBorder(
                      side: BorderSide(
                        color: synced ? scheme.primary : scheme.outline,
                      ),
                    ),
                    elevation: 2,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onTapSync,
                      onLongPress: onSwap,
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: Icon(
                          synced ? LucideIcons.repeat : LucideIcons.unlink,
                          size: 13,
                          color: synced ? scheme.onPrimary : scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SidewaysVersionTag extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SidewaysVersionTag({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
          child: RotatedBox(
            quarterTurns: 3,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTheme.sans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  LucideIcons.chevronRight,
                  size: 10,
                  color: scheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;

  const _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    const dash = 6.0;
    const gap = 6.0;
    var y = 6.0;
    while (y < size.height - 6) {
      canvas.drawLine(Offset(x, y), Offset(x, (y + dash).clamp(0, size.height)), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SecondaryBiblePane extends StatelessWidget {
  final BibleProvider bible;
  final ValueListenable<double?>? fontSizeListenable;
  final bool freezeScroll;

  const _SecondaryBiblePane({
    required this.bible,
    this.fontSizeListenable,
    this.freezeScroll = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);
    final bookName = bible.parallelBook?.name ?? bible.currentBook?.name ?? '';
    final chapter = bible.parallelChapter;

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 4, 2),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          fullscreenDialog: true,
                          builder: (_) => RoyalNavigatorHub(
                            title:
                                '${s.parallelReading} · ${s.booksAndChapters}',
                            languageCodeOverride:
                                bible.parallelVersion?.languageCode,
                            booksOverride: bible.parallelBooks.isNotEmpty
                                ? bible.parallelBooks
                                : bible.books,
                            currentBookIdOverride: bible.parallelBook?.id,
                            currentChapterOverride: bible.parallelChapter,
                            onSelectPassage: (Book book, int ch) {
                              bible.setParallelSynced(false);
                              bible.loadParallelChapter(book.id, ch);
                            },
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              bookName.isEmpty
                                  ? s.booksAndChapters
                                  : '$bookName $chapter',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.serif(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            LucideIcons.chevronDown,
                            size: 13,
                            color: scheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.cancel,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    bible.toggleParallel();
                  },
                  icon: Icon(
                    LucideIcons.x,
                    size: 15,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!bible.parallelSynced && bible.parallelBook != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: s.prevShort,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    padding: EdgeInsets.zero,
                    onPressed: bible.prevParallelChapter,
                    icon: const Icon(LucideIcons.chevronLeft, size: 15),
                  ),
                  Flexible(
                    child: Text(
                      s.independentReading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: s.nextShort,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    padding: EdgeInsets.zero,
                    onPressed: bible.nextParallelChapter,
                    icon: const Icon(LucideIcons.chevronRight, size: 15),
                  ),
                ],
              ),
            ),
          Expanded(
            child: bible.parallelLoading
                ? const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : bible.parallelError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            bible.parallelError!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(4, 4, 6, 80),
                        scrollCacheExtent: const ScrollCacheExtent.pixels(640),
                        physics: freezeScroll
                            ? const NeverScrollableScrollPhysics()
                            : null,
                        itemCount: bible.parallelVerses.length,
                        itemBuilder: (context, index) {
                          final v = bible.parallelVerses[index];
                          Widget tileFor(double? fontOverride) => RepaintBoundary(
                                key: ValueKey('pv_${v.dbId ?? v.id}'),
                                child: VerseTile(
                                  verse: v,
                                  rtlOverride: bible.isParallelRtl,
                                  fontSizeOverride: fontOverride,
                                  onBookmarkToggle: () => bible.toggleBookmark(v),
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    VerseActionToolbar.show(context, v, bible);
                                  },
                                ),
                              );
                          if (fontSizeListenable == null) {
                            return tileFor(null);
                          }
                          return ValueListenableBuilder<double?>(
                            valueListenable: fontSizeListenable!,
                            builder: (_, fontOverride, _) =>
                                tileFor(fontOverride),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
