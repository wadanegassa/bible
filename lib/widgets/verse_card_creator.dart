import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/verse_text.dart';
import '../data/models/bible_models.dart';

enum _StoryRatio {
  story(9 / 16, '9:16'),
  post(4 / 5, '4:5'),
  square(1.0, '1:1');

  final double ratio;
  final String label;
  const _StoryRatio(this.ratio, this.label);
}

enum _StoryPattern {
  glow,
  arch,
  rays,
  minimal,
}

class _StoryTheme {
  final String id;
  final String name;
  final List<Color> colors;
  final Color textColor;
  final Color accentColor;
  final Color mutedColor;

  const _StoryTheme({
    required this.id,
    required this.name,
    required this.colors,
    required this.textColor,
    required this.accentColor,
    required this.mutedColor,
  });
}

class VerseCardCreator extends StatefulWidget {
  final Verse verse;
  final String shareText;
  final bool isDailyVerse;

  const VerseCardCreator({
    super.key,
    required this.verse,
    required this.shareText,
    this.isDailyVerse = false,
  });

  static void show(
    BuildContext context,
    Verse verse, {
    String? shareText,
    bool isDailyVerse = false,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => VerseCardCreator(
        verse: verse,
        shareText: shareText ?? '${cleanVerseText(verse.text)}\n\n${verse.reference}',
        isDailyVerse: isDailyVerse,
      ),
    );
  }

  @override
  State<VerseCardCreator> createState() => _VerseCardCreatorState();
}

class _VerseCardCreatorState extends State<VerseCardCreator> {
  static const List<_StoryTheme> _themes = [
    _StoryTheme(
      id: 'axum_gold',
      name: 'Axum Gold',
      colors: [Color(0xFF0A0F24), Color(0xFF172245), Color(0xFF281D3A)],
      textColor: Color(0xFFFBF7EE),
      accentColor: Color(0xFFE7B94B),
      mutedColor: Color(0xFFD5CBB8),
    ),
    _StoryTheme(
      id: 'dawn_rose',
      name: 'Morning Dawn',
      colors: [Color(0xFFFDF0DF), Color(0xFFF5C5A3), Color(0xFFD8848E)],
      textColor: Color(0xFF2A181D),
      accentColor: Color(0xFF8C2D45),
      mutedColor: Color(0xFF5D3A42),
    ),
    _StoryTheme(
      id: 'parchment',
      name: 'Parchment',
      colors: [Color(0xFFFDF9EF), Color(0xFFF3E6CA), Color(0xFFE8D5B0)],
      textColor: Color(0xFF2B2115),
      accentColor: Color(0xFF8D5B21),
      mutedColor: Color(0xFF6B5842),
    ),
    _StoryTheme(
      id: 'cedar_emerald',
      name: 'Cedar Deep',
      colors: [Color(0xFF071F1C), Color(0xFF103B34), Color(0xFF1E5748)],
      textColor: Color(0xFFF2FAF7),
      accentColor: Color(0xFF7DE2B8),
      mutedColor: Color(0xFFC0DDD2),
    ),
    _StoryTheme(
      id: 'royal_dusk',
      name: 'Royal Dusk',
      colors: [Color(0xFF1E1038), Color(0xFF4B2877), Color(0xFFA95588)],
      textColor: Color(0xFFFAF6FF),
      accentColor: Color(0xFFF7C97E),
      mutedColor: Color(0xFFE3D5F2),
    ),
    _StoryTheme(
      id: 'terracotta',
      name: 'Sunset Fire',
      colors: [Color(0xFF47161B), Color(0xFF9C3F28), Color(0xFFE6964B)],
      textColor: Color(0xFFFFF8F0),
      accentColor: Color(0xFFFFDF9B),
      mutedColor: Color(0xFFF6DBC8),
    ),
    _StoryTheme(
      id: 'arctic_sky',
      name: 'Still Water',
      colors: [Color(0xFF0D253F), Color(0xFF1C4C78), Color(0xFF4D89B8)],
      textColor: Color(0xFFF4FAFF),
      accentColor: Color(0xFFA3D9FF),
      mutedColor: Color(0xFFCDE6F8),
    ),
    _StoryTheme(
      id: 'obsidian',
      name: 'Midnight',
      colors: [Color(0xFF07080D), Color(0xFF121520), Color(0xFF1D2233)],
      textColor: Color(0xFFF5F6FA),
      accentColor: Color(0xFFC6A962),
      mutedColor: Color(0xFFB5BAC9),
    ),
  ];

  final GlobalKey _captureKey = GlobalKey();
  final TextEditingController _noteCtrl = TextEditingController();

  int _selectedTab = 0; // 0: Background, 1: Font, 2: Layout, 3: Details
  int _themeIndex = 0;
  String _fontId = AppTheme.fonts.first.id;
  _StoryRatio _ratio = _StoryRatio.story;
  _StoryPattern _pattern = _StoryPattern.arch;
  TextAlign _align = TextAlign.center;
  double _fontSize = 20;
  bool _showQuotes = true;
  bool _showVersion = true;
  late bool _showDailyBadge = widget.isDailyVerse;
  Color? _customInk;
  bool _exporting = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  String? get _versionLine => widget.shareText.contains(' · ')
      ? widget.shareText.substring(widget.shareText.lastIndexOf(' · ') + 3)
      : null;

  String get _copyPayload {
    final note = _noteCtrl.text.trim();
    if (note.isEmpty) return widget.shareText;
    return '${widget.shareText}\n\n$note';
  }

  Future<void> _shareAsImage() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    HapticFeedback.mediumImpact();
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _captureKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Story preview unavailable');
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Unable to encode PNG');
      }
      final tempDir = await getTemporaryDirectory();
      final outFile = File(
        '${tempDir.path}/bible_story_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await outFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

      if (!mounted) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(outFile.path, mimeType: 'image/png')],
          text: _copyPayload,
        ),
      );
    } catch (e) {
      debugPrint('Story image export failed: $e');
      if (!mounted) return;
      final s = AppStrings.read(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.storyImageFailed)),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);
    final storyTheme = _themes[_themeIndex];
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 40;
    final maxCanvasHeight =
        MediaQuery.sizeOf(context).height * (keyboardOpen ? 0.22 : 0.36);

    final tabs = [
      (0, LucideIcons.palette, s.backgroundLabel),
      (1, LucideIcons.type, s.fontLabel),
      (2, LucideIcons.layoutTemplate, s.layoutLabel),
      (3, LucideIcons.slidersHorizontal, s.tuneLabel),
    ];

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
            child: Row(
              children: [
                Icon(LucideIcons.sparkles, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(s.storyStudioTitle, style: theme.textTheme.titleMedium),
                ),
                IconButton(
                  tooltip: s.copy,
                  icon: const Icon(LucideIcons.copy, size: 18),
                  onPressed: () async {
                    HapticFeedback.selectionClick();
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(ClipboardData(text: _copyPayload));
                    if (!context.mounted) return;
                    messenger.showSnackBar(SnackBar(content: Text(s.verseCopied)));
                  },
                ),
                IconButton(
                  tooltip: s.share,
                  icon: const Icon(LucideIcons.send, size: 18),
                  onPressed: () =>
                      SharePlus.instance.share(ShareParams(text: _copyPayload)),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxCanvasHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AspectRatio(
                  aspectRatio: _ratio.ratio,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: RepaintBoundary(
                        key: _captureKey,
                        child: SizedBox(
                          width: 360,
                          height: 360 / _ratio.ratio,
                          child: MediaQuery(
                            data: MediaQuery.of(context).copyWith(
                              textScaler: TextScaler.noScaling,
                            ),
                            child: _StoryCanvasCard(
                              verse: widget.verse,
                              versionLine: _showVersion ? _versionLine : null,
                              themeData: storyTheme,
                              pattern: _pattern,
                              fontId: _fontId,
                              fontSize: _fontSize,
                              align: _align,
                              showQuotes: _showQuotes,
                              showDailyBadge: _showDailyBadge,
                              dailyBadgeLabel: s.verseOfTheDay,
                              note: _noteCtrl.text.trim(),
                              customInk: _customInk,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final (idx, icon, label) in tabs) ...[
                  if (idx > 0) const SizedBox(width: 8),
                  ChoiceChip(
                    avatar: Icon(
                      icon,
                      size: 15,
                      color: _selectedTab == idx
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    label: Text(label),
                    showCheckmark: false,
                    selected: _selectedTab == idx,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedTab = idx);
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 110),
            child: switch (_selectedTab) {
              0 => _buildBackgroundControls(scheme),
              1 => _buildFontControls(scheme),
              2 => _buildLayoutControls(s, scheme),
              _ => _buildDetailsControls(s, scheme),
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: FilledButton.icon(
              onPressed: _exporting ? null : _shareAsImage,
              icon: _exporting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons.share2, size: 17),
              label: Text(s.shareStoryImage),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildBackgroundControls(ColorScheme scheme) {
    const patterns = [
      (_StoryPattern.arch, 'Arch'),
      (_StoryPattern.glow, 'Glow'),
      (_StoryPattern.rays, 'Rays'),
      (_StoryPattern.minimal, 'Clean'),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (var i = 0; i < _themes.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _themeIndex = i;
                      _customInk = null;
                    });
                  },
                  child: SizedBox(
                    width: 64,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: _themes[i].colors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(
                              color: i == _themeIndex
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              width: i == _themeIndex ? 3 : 1,
                            ),
                          ),
                          child: i == _themeIndex
                              ? Icon(
                                  LucideIcons.check,
                                  size: 18,
                                  color: _themes[i].accentColor,
                                )
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _themes[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                                fontWeight: i == _themeIndex ? FontWeight.w700 : null,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (var i = 0; i < patterns.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(patterns[i].$2),
                  selected: patterns[i].$1 == _pattern,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _pattern = patterns[i].$1),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFontControls(ColorScheme scheme) {
    final inks = <Color?>[
      null,
      const Color(0xFFFFFFFF),
      const Color(0xFFE7B94B),
      const Color(0xFF1D1A16),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (var i = 0; i < AppTheme.fonts.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                ChoiceChip(
                  selected: AppTheme.fonts[i].id == _fontId,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _fontId = AppTheme.fonts[i].id);
                  },
                  label: Text(
                    AppTheme.fonts[i].name,
                    style: AppTheme.reading(
                      AppTheme.fonts[i].id,
                      fontSize: 13,
                      color: AppTheme.fonts[i].id == _fontId
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final ink in inks)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _customInk = ink),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ink ?? _themes[_themeIndex].textColor,
                      border: Border.all(
                        color: _customInk == ink ? scheme.primary : scheme.outlineVariant,
                        width: _customInk == ink ? 2.5 : 1,
                      ),
                    ),
                    child: ink == null
                        ? Icon(
                            LucideIcons.wand2,
                            size: 13,
                            color: _themes[_themeIndex].colors.first,
                          )
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildLayoutControls(AppStrings s, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final r in _StoryRatio.values)
                ChoiceChip(
                  label: Text(r.label),
                  selected: _ratio == r,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _ratio = r),
                ),
              IconButton.filledTonal(
                visualDensity: VisualDensity.compact,
                icon: const Icon(LucideIcons.alignLeft, size: 16),
                style: IconButton.styleFrom(
                  backgroundColor: _align == TextAlign.start
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                ),
                onPressed: () => setState(() => _align = TextAlign.start),
              ),
              IconButton.filledTonal(
                visualDensity: VisualDensity.compact,
                icon: const Icon(LucideIcons.alignCenter, size: 16),
                style: IconButton.styleFrom(
                  backgroundColor: _align == TextAlign.center
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                ),
                onPressed: () => setState(() => _align = TextAlign.center),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.textSizeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Text(
                '${_fontSize.round()}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
          Slider(
            min: 14,
            max: 28,
            divisions: 14,
            value: _fontSize,
            onChanged: (v) => setState(() => _fontSize = v),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsControls(AppStrings s, ColorScheme scheme) {
    return LayoutBuilder(
      builder: (_, box) {
        final chipLabelMax = (box.maxWidth - 110).clamp(110.0, 320.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  FilterChip(
                    label: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: chipLabelMax),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(s.showDailyBadgeLabel, maxLines: 1),
                      ),
                    ),
                    selected: _showDailyBadge,
                    visualDensity: VisualDensity.compact,
                    onSelected: (v) => setState(() => _showDailyBadge = v),
                  ),
                  if (_versionLine != null)
                    FilterChip(
                      label: Text(_versionLine!),
                      selected: _showVersion,
                      visualDensity: VisualDensity.compact,
                      onSelected: (v) => setState(() => _showVersion = v),
                    ),
                  FilterChip(
                    label: const Text('“ ”'),
                    selected: _showQuotes,
                    visualDensity: VisualDensity.compact,
                    onSelected: (v) => setState(() => _showQuotes = v),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteCtrl,
                maxLength: 80,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  isDense: true,
                  counterText: '',
                  hintText: s.personalNoteHint,
                  prefixIcon: const Icon(LucideIcons.pencil, size: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StoryCanvasCard extends StatelessWidget {
  final Verse verse;
  final String? versionLine;
  final _StoryTheme themeData;
  final _StoryPattern pattern;
  final String fontId;
  final double fontSize;
  final TextAlign align;
  final bool showQuotes;
  final bool showDailyBadge;
  final String dailyBadgeLabel;
  final String note;
  final Color? customInk;

  const _StoryCanvasCard({
    required this.verse,
    required this.versionLine,
    required this.themeData,
    required this.pattern,
    required this.fontId,
    required this.fontSize,
    required this.align,
    required this.showQuotes,
    required this.showDailyBadge,
    required this.dailyBadgeLabel,
    required this.note,
    required this.customInk,
  });

  @override
  Widget build(BuildContext context) {
    final ink = customInk ?? themeData.textColor;
    final muted = customInk != null
        ? customInk!.withValues(alpha: 0.78)
        : themeData.mutedColor;
    final crossAxis =
        align == TextAlign.center ? CrossAxisAlignment.center : CrossAxisAlignment.start;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: themeData.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _StoryBackdropPainter(
              pattern: pattern,
              accent: themeData.accentColor,
              ink: ink,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: crossAxis,
              children: [
                if (showDailyBadge)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: themeData.accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: themeData.accentColor.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      dailyBadgeLabel,
                      style: AppTheme.sans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: themeData.accentColor,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 8),
                const SizedBox(height: 12),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, box) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: align == TextAlign.center
                          ? Alignment.center
                          : Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: box.maxWidth),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: crossAxis,
                          children: [
                            if (showQuotes)
                              Text(
                                '“',
                                style: AppTheme.reading(
                                  fontId,
                                  fontSize: fontSize * 1.85,
                                  height: 0.65,
                                  color: themeData.accentColor,
                                ),
                              ),
                            const SizedBox(height: 6),
                            Text(
                              cleanVerseText(verse.text),
                              textAlign: align,
                              style: AppTheme.reading(
                                fontId,
                                fontSize: fontSize,
                                height: 1.48,
                                color: ink,
                              ),
                            ),
                            if (note.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                note,
                                textAlign: align,
                                style: AppTheme.sans(
                                  fontSize: 12.5,
                                  height: 1.35,
                                  color: muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: crossAxis,
                  children: [
                    Container(
                      width: 32,
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: themeData.accentColor.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Text(
                      versionLine == null
                          ? verse.reference
                          : '${verse.reference} · $versionLine',
                      textAlign: align,
                      style: AppTheme.sans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.25,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryBackdropPainter extends CustomPainter {
  final _StoryPattern pattern;
  final Color accent;
  final Color ink;

  const _StoryBackdropPainter({
    required this.pattern,
    required this.accent,
    required this.ink,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (pattern == _StoryPattern.minimal) return;

    if (pattern == _StoryPattern.glow) {
      final glowPaint = Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.35),
          size.shortestSide * 0.75,
          [accent.withValues(alpha: 0.24), accent.withValues(alpha: 0.0)],
        );
      canvas.drawRect(Offset.zero & size, glowPaint);
      return;
    }

    if (pattern == _StoryPattern.arch) {
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = accent.withValues(alpha: 0.28);
      final inset = 12.0;
      final r = (size.width - inset * 2) * 0.45;
      final path = Path()
        ..moveTo(inset, size.height - inset)
        ..lineTo(inset, inset + r)
        ..arcToPoint(
          Offset(size.width - inset, inset + r),
          radius: Radius.circular(r),
        )
        ..lineTo(size.width - inset, size.height - inset)
        ..close();
      canvas.drawPath(path, stroke);

      final innerPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = ink.withValues(alpha: 0.12);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(inset + 5, inset + 5, size.width - (inset + 5) * 2,
              size.height - (inset + 5) * 2),
          const Radius.circular(14),
        ),
        innerPaint,
      );
      return;
    }

    // Rays
    final origin = Offset(size.width * 0.5, -size.height * 0.05);
    final rayPaint = Paint()
      ..strokeWidth = 1.1
      ..color = accent.withValues(alpha: 0.16);
    const count = 14;
    final len = size.longestSide * 1.3;
    for (var i = 0; i < count; i++) {
      final angle = math.pi * (0.15 + (0.70 * i / (count - 1)));
      final target = Offset(
        origin.dx + math.cos(angle) * len,
        origin.dy + math.sin(angle) * len,
      );
      canvas.drawLine(origin, target, rayPaint);
    }
  }

  @override
  bool shouldRepaint(_StoryBackdropPainter oldDelegate) =>
      oldDelegate.pattern != pattern ||
      oldDelegate.accent != accent ||
      oldDelegate.ink != ink;
}
