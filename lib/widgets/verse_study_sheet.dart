import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/l10n/app_strings.dart';
import '../core/services/strongs_service.dart';
import '../core/services/study_pack_service.dart';
import '../core/services/verse_study_service.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/verse_text.dart';
import '../data/models/bible_models.dart';

class VerseStudySheet extends StatefulWidget {
  final Verse verse;
  final String translationShort;
  final String translationId;
  final int initialTab; // 0 = Explanation, 1 = Church Fathers, 2 = Dictionary

  const VerseStudySheet({
    super.key,
    required this.verse,
    required this.translationShort,
    required this.translationId,
    this.initialTab = 0,
  });

  static Future<void> show(
    BuildContext context, {
    required Verse verse,
    required String translationShort,
    required String translationId,
    int initialTab = 0,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => VerseStudySheet(
        verse: verse,
        translationShort: translationShort,
        translationId: translationId,
        initialTab: initialTab,
      ),
    );
  }

  @override
  State<VerseStudySheet> createState() => _VerseStudySheetState();
}

class _VerseStudySheetState extends State<VerseStudySheet> {
  late int _tabIndex = widget.initialTab;
  bool _loading = true;
  bool _needsStudyPack = false;
  bool _downloadingPack = false;
  double? _downloadProgress;
  VerseExplanation? _explanation;
  List<FatherQuote> _fathers = const [];
  List<VerseWordStudy> _words = const [];
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  List<StrongsEntry> _extraMatches = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final pack = StudyPackService.instance;
    if (!pack.isInstalled) {
      if (!mounted) return;
      setState(() {
        _needsStudyPack = true;
        _loading = false;
        _explanation = null;
        _fathers = const [];
        _words = const [];
      });
      return;
    }

    try {
      final service = VerseStudyService.instance;
      final results = await Future.wait<dynamic>([
        service.getExplanation(
          widget.verse.bookId,
          widget.verse.chapter,
          widget.verse.verse,
          translationId: widget.translationId,
        ),
        service.getChurchFathers(
          widget.verse.bookId,
          widget.verse.chapter,
          widget.verse.verse,
        ),
        service.getWordDictionary(
          widget.verse.bookId,
          widget.verse.chapter,
          widget.verse.verse,
        ),
      ]);
      if (!mounted) return;
      setState(() {
        _needsStudyPack = false;
        _explanation = results[0] as VerseExplanation?;
        _fathers = results[1] as List<FatherQuote>;
        _words = results[2] as List<VerseWordStudy>;
        _loading = false;
      });
    } on StudyPackNotInstalledException {
      if (!mounted) return;
      setState(() {
        _needsStudyPack = true;
        _loading = false;
      });
    }
  }

  Future<void> _downloadStudyPack() async {
    if (_downloadingPack) return;
    setState(() {
      _downloadingPack = true;
      _downloadProgress = 0;
    });
    final ok = await StudyPackService.instance.install(
      onProgress: (p) {
        if (!mounted) return;
        setState(() => _downloadProgress = p);
      },
    );
    if (!mounted) return;
    setState(() {
      _downloadingPack = false;
      _downloadProgress = null;
    });
    if (ok) {
      setState(() => _loading = true);
      await _load();
    }
  }

  Future<void> _onSearch(String val) async {
    final trimmed = val.trim();
    setState(() => _query = trimmed);
    if (trimmed.isEmpty) {
      setState(() => _extraMatches = const []);
      return;
    }
    final hits = await StrongsService.instance.search(
      query: trimmed,
      limit: 40,
    );
    if (!mounted) return;
    setState(() => _extraMatches = hits);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.86,
      minChildSize: 0.50,
      maxChildSize: 0.96,
      builder: (_, controller) => SafeArea(
        top: false,
        child: CustomScrollView(
          controller: controller,
          slivers: [
            // Collapsible upper verse header — hides smoothly as user scrolls down.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.bookOpenCheck,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${widget.verse.reference} · ${widget.translationShort}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cleanVerseText(widget.verse.text),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Compact pinned tab bar so full card height stays unobstructed while scrolling.
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabHeaderDelegate(
                height: 54,
                backgroundColor:
                    theme.bottomSheetTheme.backgroundColor ?? scheme.surface,
                borderColor: scheme.outlineVariant,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TabPill(
                          label: s.verseExplanation,
                          icon: LucideIcons.lightbulb,
                          selected: _tabIndex == 0,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _tabIndex = 0);
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _TabPill(
                          label: _loading || _fathers.isEmpty
                              ? s.churchFathers
                              : '${s.churchFathers} (${_fathers.length})',
                          icon: LucideIcons.scrollText,
                          selected: _tabIndex == 1,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _tabIndex = 1);
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _TabPill(
                          label: _loading || _words.isEmpty
                              ? s.wordDictionary
                              : '${s.wordDictionary} (${_words.length})',
                          icon: LucideIcons.languages,
                          selected: _tabIndex == 2,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _tabIndex = 2);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (_needsStudyPack)
              ..._buildStudyPackNeededSlivers(context, s)
            else if (_tabIndex == 0)
              ..._buildExplanationSlivers(context, s)
            else if (_tabIndex == 1)
              ..._buildFathersSlivers(context, s)
            else
              ..._buildDictionarySlivers(context, s),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStudyPackNeededSlivers(
    BuildContext context,
    AppStrings s,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pack = StudyPackService.instance;
    return [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                LucideIcons.downloadCloud,
                size: 34,
                color: scheme.primary,
              ),
              const SizedBox(height: 14),
              Text(
                s.studyPackTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${s.studyPackNeeded}\n${pack.sizeLabel}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
              const SizedBox(height: 18),
              if (_downloadingPack)
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    value: _downloadProgress != null && _downloadProgress! > 0
                        ? _downloadProgress
                        : null,
                    strokeWidth: 2.2,
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: _downloadStudyPack,
                  icon: const Icon(LucideIcons.download, size: 16),
                  label: Text(s.studyPackDownload),
                ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildExplanationSlivers(BuildContext context, AppStrings s) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final exp = _explanation;

    if (exp == null || exp.text.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.bookOpen,
                    size: 32,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.noCommentaryIndexed,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    final book = exp.bookOverview;
    final hasBook = book != null && book.hasAny;
    final localVerseNote = exp.localizedFor(s.lang);
    final localBookSummary = book?.localizedSummary(s.lang);
    final cards = <Widget>[
      if (localVerseNote != null)
        _CommentaryCard(
          source: s.verseExplanation,
          body: localVerseNote,
          accent: true,
        ),
      if (localBookSummary != null)
        _DeepLocalizedBookCard(
          label: '${s.bookOverviewLabel} · ${widget.verse.bookName}',
          summary: localBookSummary,
          author: book?.author,
          date: book?.date,
          strings: s,
          accent: localVerseNote == null,
        ),
      _CommentaryCard(
        source: exp.source,
        body: exp.text,
        accent: localVerseNote == null && localBookSummary == null,
      ),
      if (exp.matthewHenryText != null && exp.matthewHenryText!.isNotEmpty)
        _CommentaryCard(
          source: 'Matthew Henry Whole Bible Commentary',
          body: exp.matthewHenryText!,
        ),
      if (exp.reformationText != null && exp.reformationText!.isNotEmpty)
        _CommentaryCard(
          source: exp.reformationSource ?? 'Reformation Commentary',
          body: exp.reformationText!,
        ),
      if (exp.classicText != null && exp.classicText!.isNotEmpty)
        _CommentaryCard(
          source: 'Jamieson-Fausset-Brown Commentary',
          body: exp.classicText!,
        ),
      if (exp.exegeticalText != null && exp.exegeticalText!.isNotEmpty)
        _CommentaryCard(
          source: exp.exegeticalSource ?? 'Exegetical & Language Notes',
          body: exp.exegeticalText!,
        ),
      if (exp.chapterIntro != null &&
          exp.chapterIntro!.isNotEmpty &&
          exp.chapterIntro != exp.text)
        _CommentaryCard(
          source: s.chapterOverviewLabel,
          body: exp.chapterIntro!,
        ),
      if (hasBook && localBookSummary == null)
        _BookOverviewCard(
          label: '${s.bookOverviewLabel} · ${widget.verse.bookName}',
          book: book,
          strings: s,
        ),
    ];

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        sliver: SliverList.separated(
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) => cards[i],
        ),
      ),
    ];
  }

  List<Widget> _buildFathersSlivers(BuildContext context, AppStrings s) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_fathers.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.scrollText,
                    size: 32,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.noFathersIndexed,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        sliver: SliverList.separated(
          itemCount: _fathers.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, index) => _FatherCard(
            quote: _fathers[index],
            strings: s,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildDictionarySlivers(BuildContext context, AppStrings s) {
    final theme = Theme.of(context);
    final searching = _query.isNotEmpty;

    final items = <Widget>[
      TextField(
        controller: _searchCtrl,
        onChanged: _onSearch,
        decoration: InputDecoration(
          hintText: s.searchStrongsHint,
          prefixIcon: const Icon(LucideIcons.search, size: 17),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(LucideIcons.x, size: 16),
                  onPressed: () {
                    _searchCtrl.clear();
                    _onSearch('');
                  },
                ),
        ),
      ),
      if (!searching && _words.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 28),
          child: Text(
            s.noCommentaryIndexed,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        )
      else if (!searching) ...[
        Text(s.verseWordsHeader, style: theme.textTheme.labelSmall),
        for (final item in _words)
          _LexiconCard(gloss: item.gloss, entry: item.entry),
      ] else if (_extraMatches.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 28),
          child: Text(
            '$_query · 0',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        )
      else
        for (final entry in _extraMatches)
          _LexiconCard(gloss: null, entry: entry),
    ];

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        sliver: SliverList.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => items[i],
        ),
      ),
    ];
  }
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Color backgroundColor;
  final Color borderColor;
  final Widget child;

  const _TabHeaderDelegate({
    required this.height,
    required this.backgroundColor,
    required this.borderColor,
    required this.child,
  });

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(color: borderColor, width: 0.7),
        ),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _TabHeaderDelegate oldDelegate) {
    return height != oldDelegate.height ||
        backgroundColor != oldDelegate.backgroundColor ||
        borderColor != oldDelegate.borderColor ||
        child != oldDelegate.child;
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 13,
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: selected ? scheme.onPrimary : scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeepLocalizedBookCard extends StatelessWidget {
  final String label;
  final String summary;
  final String? author;
  final String? date;
  final AppStrings strings;
  final bool accent;

  const _DeepLocalizedBookCard({
    required this.label,
    required this.summary,
    required this.author,
    required this.date,
    required this.strings,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent ? scheme.surface : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent
              ? scheme.primary.withValues(alpha: 0.35)
              : scheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: strings.copy,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                padding: EdgeInsets.zero,
                icon: Icon(
                  LucideIcons.copy,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
                onPressed: () async {
                  HapticFeedback.selectionClick();
                  final copied = strings.verseCopied;
                  await Clipboard.setData(
                    ClipboardData(text: '$label\n$summary'),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(copied)),
                  );
                },
              ),
            ],
          ),
          if (author != null && author!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _BookMetaLine(title: strings.authorLabel, value: author!),
          ],
          if (date != null && date!.isNotEmpty)
            _BookMetaLine(title: strings.dateLabel, value: date!),
          const SizedBox(height: 6),
          SelectableText(
            summary,
            style: AppTheme.serif(
              fontSize: 15.5,
              height: 1.56,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookOverviewCard extends StatelessWidget {
  final String label;
  final BookOverview book;
  final AppStrings strings;

  const _BookOverviewCard({
    required this.label,
    required this.book,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (book.purpose != null && book.purpose!.isNotEmpty)
            _BookMetaLine(title: strings.purposeLabel, value: book.purpose!),
          if (book.author != null && book.author!.isNotEmpty)
            _BookMetaLine(title: strings.authorLabel, value: book.author!),
          if (book.date != null && book.date!.isNotEmpty)
            _BookMetaLine(title: strings.dateLabel, value: book.date!),
          if (book.setting != null && book.setting!.isNotEmpty)
            _BookMetaLine(title: strings.settingLabel, value: book.setting!),
          if (book.overview != null && book.overview!.isNotEmpty) ...[
            const SizedBox(height: 6),
            SelectableText(
              book.overview!,
              style: AppTheme.serif(
                fontSize: 14.5,
                height: 1.52,
                color: scheme.onSurface,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookMetaLine extends StatelessWidget {
  final String title;
  final String value;

  const _BookMetaLine({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface,
            height: 1.4,
          ),
          children: [
            TextSpan(
              text: '$title: ',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _CommentaryCard extends StatelessWidget {
  final String source;
  final String body;
  final bool accent;

  const _CommentaryCard({
    required this.source,
    required this.body,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent ? scheme.surface : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent
              ? scheme.primary.withValues(alpha: 0.35)
              : scheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      source,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: AppStrings.of(context).copy,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                padding: EdgeInsets.zero,
                icon: Icon(
                  LucideIcons.copy,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
                onPressed: () async {
                  HapticFeedback.selectionClick();
                  final copied = AppStrings.read(context).verseCopied;
                  await Clipboard.setData(ClipboardData(text: '$source\n$body'));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(copied)),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          SelectableText(
            body,
            style: AppTheme.serif(
              fontSize: 15.5,
              height: 1.56,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _FatherCard extends StatelessWidget {
  final FatherQuote quote;
  final AppStrings strings;

  const _FatherCard({required this.quote, required this.strings});

  String _formatWork(String raw) {
    if (raw == raw.toUpperCase() && raw.length > 6) {
      return raw
          .split(' ')
          .map((w) => w.isEmpty
              ? w
              : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
          .join(' ');
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final workTitle = _formatWork(quote.work);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  quote.author,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  strings.yearEra(quote.year),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            quote.rangeLabel == null
                ? workTitle
                : '$workTitle · ${quote.rangeLabel}',
            style: theme.textTheme.labelSmall,
          ),
          const SizedBox(height: 10),
          SelectableText(
            '“${quote.quote}”',
            style: AppTheme.serif(
              fontSize: 15,
              height: 1.54,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _LexiconCard extends StatelessWidget {
  final String? gloss;
  final StrongsEntry entry;

  const _LexiconCard({
    required this.gloss,
    required this.entry,
  });

  static String _langName(bool isHebrew, String langCode) {
    switch (langCode) {
      case 'am':
        return isHebrew ? 'ዕብራይስጥ' : 'ግሪክ';
      case 'om':
        return isHebrew ? 'Ibraayisxii' : 'Girikii';
      case 'ti':
        return isHebrew ? 'እብራይስጢ' : 'ግሪኽ';
      case 'so':
        return isHebrew ? 'Cibraani' : 'Giriig';
      default:
        return isHebrew ? 'Hebrew' : 'Greek';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);
    final localMeaning =
        VerseStudyService.instance.localizedLexiconMeaning(entry.id, s.lang);
    final langLabel = _langName(entry.isHebrew, s.lang);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.id,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                langLabel,
                style: theme.textTheme.labelSmall,
              ),
              if (gloss != null && gloss!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Text(
                      '“$gloss”',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                entry.lemma,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (entry.translit.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '${entry.translit}${entry.pron.isNotEmpty ? ' (${entry.pron})' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (localMeaning != null) ...[
            const SizedBox(height: 6),
            Text(
              localMeaning,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 6),
          SelectableText(
            entry.definition,
            style: theme.textTheme.bodySmall?.copyWith(
              color:
                  localMeaning == null ? scheme.onSurface : scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          if (entry.derivation.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              entry.derivation,
              style: theme.textTheme.labelSmall,
            ),
          ],
          if (entry.kjvUsage.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'KJV: ${entry.kjvUsage}',
              style: theme.textTheme.labelSmall,
            ),
          ],
        ],
      ),
    );
  }
}
