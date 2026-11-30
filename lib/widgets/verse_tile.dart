import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/verse_text.dart';
import '../data/models/bible_models.dart';
import '../providers/bible_provider.dart';
import '../providers/theme_provider.dart';
import 'cross_reference_sheet.dart';

class VerseTile extends StatelessWidget {
  final Verse verse;
  final VoidCallback onBookmarkToggle;
  final bool showHeader;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onCrossRefTap;
  final bool? rtlOverride;
  final bool allowInlineCrossRef;
  final double? fontSizeOverride;
  final bool selected;
  final bool selectionMode;

  const VerseTile({
    super.key,
    required this.verse,
    required this.onBookmarkToggle,
    required this.onTap,
    this.onLongPress,
    this.onCrossRefTap,
    this.showHeader = false,
    this.rtlOverride,
    this.allowInlineCrossRef = true,
    this.fontSizeOverride,
    this.selected = false,
    this.selectionMode = false,
  });

  Color? _highlight() {
    final raw = verse.highlightColor;
    if (raw == null) return null;
    try {
      return Color(int.parse('0x${raw.replaceAll('#', '')}'));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final baseFont = fontSizeOverride ??
        context.select<ThemeProvider, double>((t) => t.fontSize);
    final fontId = context.select<ThemeProvider, String>((t) => t.fontId);
    final familyBoost =
        context.select<BibleProvider, double>((b) => b.familyMode ? 2.0 : 0.0);
    final fontSize = baseFont + familyBoost;
    final isRtl = rtlOverride ??
        context.select<BibleProvider, bool>((b) => b.isRtl);
    final highlight = _highlight();
    final isDark = theme.brightness == Brightness.dark;
    final body = cleanVerseText(verse.text);
    final expanded = allowInlineCrossRef &&
        context.select<BibleProvider, bool>((b) => b.isCrossRefExpanded(verse));
    final highlightColor = highlight?.withValues(alpha: isDark ? 0.34 : 0.38);

    final bodyStyle = AppTheme.reading(
      fontId,
      fontSize: fontSize,
      color: scheme.onSurface,
    );

    final crossRefSpan = WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 6),
        child: Tooltip(
          message: AppStrings.read(context).crossReferences,
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () {
              HapticFeedback.selectionClick();
              if (onCrossRefTap != null) {
                onCrossRefTap!();
              } else {
                context.read<BibleProvider>().toggleCrossRef(verse);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 2.5,
              ),
              decoration: expanded
                  ? BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    )
                  : null,
              child: AppCrossIcon(
                size: 15.5,
                color: expanded
                    ? scheme.primary
                    : scheme.primary.withValues(alpha: 0.78),
              ),
            ),
          ),
        ),
      ),
    );

    final isDropCap = !showHeader && verse.verse == 1 && body.isNotEmpty;

    final crossRef = selectionMode ? null : crossRefSpan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: isDark ? 0.42 : 0.55)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                10,
                showHeader ? 8 : (isDropCap ? 6 : 2.5),
                6,
                showHeader ? 8 : 2.5,
              ),
              child: Directionality(
                textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showHeader)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          verse.reference,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (selectionMode)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: 8,
                              top: 2,
                            ),
                            child: Icon(
                              selected
                                  ? LucideIcons.checkCircle2
                                  : LucideIcons.circle,
                              size: 18,
                              color: selected
                                  ? scheme.primary
                                  : scheme.outline,
                            ),
                          ),
                        Expanded(
                          child: isDropCap
                              ? _DropCapVerseBody(
                                  number: '${verse.verse}',
                                  body: body,
                                  bodyStyle: bodyStyle,
                                  fontId: fontId,
                                  highlightColor: highlightColor,
                                  textDirection: isRtl
                                      ? TextDirection.rtl
                                      : TextDirection.ltr,
                                  crossRefSpan: crossRef,
                                )
                              : Text.rich(
                                  TextSpan(
                                    children: [
                                      if (!showHeader)
                                        WidgetSpan(
                                          alignment:
                                              PlaceholderAlignment.baseline,
                                          baseline: TextBaseline.alphabetic,
                                          child: Padding(
                                            padding:
                                                const EdgeInsetsDirectional.only(
                                              end: 7,
                                            ),
                                            child: Text(
                                              '${verse.verse}',
                                              style: AppTheme.sans(
                                                fontSize: (fontSize * 0.62)
                                                    .clamp(11, 15)
                                                    .toDouble(),
                                                fontWeight: FontWeight.w600,
                                                color: scheme.primary,
                                                height: 1,
                                              ),
                                            ),
                                          ),
                                        ),
                                      TextSpan(
                                        text: body,
                                        style: highlightColor == null
                                            ? null
                                            : TextStyle(
                                                backgroundColor: highlightColor,
                                              ),
                                      ),
                                      if (crossRef != null) crossRef,
                                    ],
                                  ),
                                  style: bodyStyle,
                                ),
                        ),
                        if (verse.isBookmarked)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 6,
                              top: 3,
                            ),
                            child: Icon(
                              LucideIcons.bookmark,
                              size: 14,
                              color: scheme.primary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: expanded && !selectionMode
              ? InlineCrossRefPanel(
                  verse: verse,
                  onClose: () =>
                      context.read<BibleProvider>().closeCrossRef(verse),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Renders verse 1 with a classic 2-line floating book drop-cap numeral,
/// memoizing its text split unless width, font size, or text changes.
class _DropCapVerseBody extends StatefulWidget {
  final String number;
  final String body;
  final TextStyle bodyStyle;
  final String fontId;
  final Color? highlightColor;
  final TextDirection textDirection;
  final InlineSpan? crossRefSpan;

  const _DropCapVerseBody({
    required this.number,
    required this.body,
    required this.bodyStyle,
    required this.fontId,
    required this.highlightColor,
    required this.textDirection,
    required this.crossRefSpan,
  });

  @override
  State<_DropCapVerseBody> createState() => _DropCapVerseBodyState();
}

class _DropCapVerseBodyState extends State<_DropCapVerseBody> {
  double? _cachedSideWidth;
  String? _cachedNumber;
  String? _cachedBody;
  double? _cachedFontSize;
  String? _cachedFontId;
  Color? _cachedDropColor;
  TextDirection? _cachedDir;
  String _firstPart = '';
  String _restPart = '';
  double _dropGap = 0;

  void _ensureSplit(double maxWidth, TextStyle dropStyle) {
    final fontSize = widget.bodyStyle.fontSize ?? 18.0;
    if (_cachedNumber != widget.number ||
        _cachedFontSize != fontSize ||
        _cachedFontId != widget.fontId ||
        _cachedDropColor != dropStyle.color ||
        _cachedDir != widget.textDirection) {
      final dropPainter = TextPainter(
        text: TextSpan(text: widget.number, style: dropStyle),
        textDirection: widget.textDirection,
      )..layout();
      _dropGap = dropPainter.width + 11.0;
      _cachedSideWidth = null;
    }

    final sideMaxWidth =
        (maxWidth - _dropGap).clamp(60.0, double.infinity);

    if (_cachedSideWidth == sideMaxWidth &&
        _cachedBody == widget.body &&
        _cachedFontSize == fontSize &&
        _cachedFontId == widget.fontId &&
        _cachedDir == widget.textDirection) {
      return;
    }

    final tp = TextPainter(
      text: TextSpan(text: widget.body, style: widget.bodyStyle),
      textDirection: widget.textDirection,
    )..layout(maxWidth: sideMaxWidth);

    final lines = tp.computeLineMetrics();
    int splitIndex = widget.body.length;
    if (lines.length > 2) {
      final line0End = tp.getLineBoundary(const TextPosition(offset: 0)).end;
      if (line0End < widget.body.length) {
        splitIndex = tp.getLineBoundary(TextPosition(offset: line0End)).end;
      }
    }

    _firstPart = widget.body.substring(0, splitIndex).trimRight();
    _restPart = splitIndex < widget.body.length
        ? widget.body.substring(splitIndex).trimLeft()
        : '';

    _cachedSideWidth = sideMaxWidth;
    _cachedNumber = widget.number;
    _cachedBody = widget.body;
    _cachedFontSize = fontSize;
    _cachedFontId = widget.fontId;
    _cachedDropColor = dropStyle.color;
    _cachedDir = widget.textDirection;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseFont = widget.bodyStyle.fontSize ?? 18.0;
    final dropStyle = AppTheme.reading(
      widget.fontId,
      fontSize: (baseFont * 2.55).clamp(36, 56).toDouble(),
      fontWeight: FontWeight.w700,
      color: scheme.primary,
      height: 0.92,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        _ensureSplit(constraints.maxWidth, dropStyle);
        final spanStyle = widget.highlightColor == null
            ? null
            : TextStyle(backgroundColor: widget.highlightColor);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 11, top: 2),
                  child: Text(widget.number, style: dropStyle),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: _firstPart, style: spanStyle),
                        if (_restPart.isEmpty && widget.crossRefSpan != null)
                          widget.crossRefSpan!,
                      ],
                    ),
                    style: widget.bodyStyle,
                  ),
                ),
              ],
            ),
            if (_restPart.isNotEmpty)
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: _restPart, style: spanStyle),
                    if (widget.crossRefSpan != null) widget.crossRefSpan!,
                  ],
                ),
                style: widget.bodyStyle,
              ),
          ],
        );
      },
    );
  }
}
