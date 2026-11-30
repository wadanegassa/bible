import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/l10n/app_strings.dart';
import '../core/services/church_history_service.dart';
import '../core/services/study_pack_service.dart';
import '../core/theme/app_theme.dart';
import '../widgets/app_surface.dart';

class ChurchHistoryScreen extends StatefulWidget {
  const ChurchHistoryScreen({super.key});

  @override
  State<ChurchHistoryScreen> createState() => _ChurchHistoryScreenState();
}

class _ChurchHistoryScreenState extends State<ChurchHistoryScreen> {
  ChurchDoctrineData? _data;
  bool _loading = true;
  bool _needsStudyPack = false;
  bool _downloadingPack = false;
  double? _downloadProgress;
  bool _initialized = false;
  String _lang = 'en';
  int _section = 0; // 0 = Protestant, 1 = Creeds & Glossary, 2 = Educational, 3 = Matrix

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _lang = ChurchHistoryService.normalizeLanguage(AppStrings.of(context).lang);
    _load(_lang);
  }

  Future<void> _load(String lang) async {
    setState(() {
      _lang = lang;
      _loading = true;
      _needsStudyPack = false;
    });
    if (!StudyPackService.instance.hasChurchHistory &&
        !StudyPackService.instance.isInstalled) {
      if (!mounted) return;
      setState(() {
        _needsStudyPack = true;
        _data = null;
        _loading = false;
      });
      return;
    }
    try {
      final data = await ChurchHistoryService.instance.loadForLanguage(lang);
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } on StudyPackNotInstalledException {
      if (!mounted) return;
      setState(() {
        _needsStudyPack = true;
        _data = null;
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
    if (ok) await _load(_lang);
  }

  void _openTradition(ChurchTradition t) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _TraditionDetailSheet(
        tradition: t,
        labels: _HistoryLabels.forLang(_lang),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);
    final labels = _HistoryLabels.forLang(_lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.menuChurchHistory),
      ),
      body: AppColumn(
        maxWidth: 760,
        child: _loading
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
            : _needsStudyPack
                ? _StudyPackGate(
                    downloading: _downloadingPack,
                    progress: _downloadProgress,
                    onDownload: _downloadStudyPack,
                  )
            : _data == null
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
            : ListView(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 36),
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: _LanguageSwitch(
                      selected: _lang,
                      onSelect: (code) {
                        if (code == _lang) return;
                        HapticFeedback.selectionClick();
                        _load(code);
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppSurface(
                    emphasized: true,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              LucideIcons.landmark,
                              size: 18,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _data!.perspective,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _data!.summary,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurface,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _SegmentButton(
                          label: labels.tabProtestant,
                          selected: _section == 0,
                          onTap: () => setState(() => _section = 0),
                        ),
                        const SizedBox(width: 8),
                        _SegmentButton(
                          label: labels.tabCreedsGlossary,
                          selected: _section == 1,
                          onTap: () => setState(() => _section = 1),
                        ),
                        const SizedBox(width: 8),
                        _SegmentButton(
                          label: labels.tabEducational,
                          selected: _section == 2,
                          onTap: () => setState(() => _section = 2),
                        ),
                        const SizedBox(width: 8),
                        _SegmentButton(
                          label: labels.tabCompare,
                          selected: _section == 3,
                          onTap: () => setState(() => _section = 3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_section == 0)
                    ..._buildTraditions(_data!.protestantTraditions, false, labels)
                  else if (_section == 1)
                    _CreedsAndGlossaryView(
                      creeds: _data!.creedsAndPillars,
                      glossary: _data!.glossary,
                      labels: labels,
                    )
                  else if (_section == 2)
                    ..._buildTraditions(_data!.educationalTraditions, true, labels)
                  else
                    _ComparisonMatrixView(rows: _data!.matrix, labels: labels),
                  const SizedBox(height: 20),
                  AppSectionLabel(labels.sourcesHeading),
                  AppSurface(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final src in _data!.sources)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '• $src',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  List<Widget> _buildTraditions(
    List<ChurchTradition> items,
    bool isEducational,
    _HistoryLabels labels,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return [
      if (isEducational)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            labels.educationalNote,
            style: theme.textTheme.bodySmall,
          ),
        ),
      for (final t in items) ...[
        AppSurface(
          onTap: () => _openTradition(t),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: t.isProtestant
                              ? scheme.primaryContainer
                              : scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          t.badge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: t.isProtestant
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    t.canon.split('(').first.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 16,
                    color: scheme.outline,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                t.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (t.ethiopianName.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  t.ethiopianName,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Text(
                t.overview,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${labels.foundedLabel}: ${t.founded}',
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    ];
  }
}

class _StudyPackGate extends StatelessWidget {
  final bool downloading;
  final double? progress;
  final VoidCallback onDownload;

  const _StudyPackGate({
    required this.downloading,
    required this.progress,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);
    final pack = StudyPackService.instance;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.downloadCloud, size: 34, color: scheme.primary),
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
            if (downloading)
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  value: progress != null && progress! > 0 ? progress : null,
                  strokeWidth: 2.2,
                ),
              )
            else
              FilledButton.icon(
                onPressed: onDownload,
                icon: const Icon(LucideIcons.download, size: 16),
                label: Text(s.studyPackDownload),
              ),
          ],
        ),
      ),
    );
  }
}

class _CreedsAndGlossaryView extends StatelessWidget {
  final List<CreedOrPillar> creeds;
  final List<DoctrineGlossaryTerm> glossary;
  final _HistoryLabels labels;

  const _CreedsAndGlossaryView({
    required this.creeds,
    required this.glossary,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionLabel(labels.creedsHeading),
        for (final c in creeds) ...[
          AppSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                    c.category,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  c.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (c.scriptureRefs.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    c.scriptureRefs,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                SelectableText(
                  c.body,
                  style: AppTheme.serif(
                    fontSize: 15,
                    height: 1.54,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),
        AppSectionLabel(labels.glossaryHeading),
        for (final g in glossary) ...[
          AppSurface(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        g.term,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (g.refs.isNotEmpty)
                      Text(
                        g.refs,
                        style: theme.textTheme.labelSmall,
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  g.definition,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurface,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ),
    );
  }
}

class _ComparisonMatrixView extends StatelessWidget {
  final List<DoctrineComparisonRow> rows;
  final _HistoryLabels labels;

  const _ComparisonMatrixView({required this.rows, required this.labels});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows) ...[
          AppSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.topic,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _MatrixLine(
                  label: labels.colProtestant,
                  value: row.protestant,
                  highlight: true,
                ),
                _MatrixLine(label: labels.colEotc, value: row.eotc),
                _MatrixLine(label: labels.colCatholic, value: row.catholic),
                _MatrixLine(label: labels.colSda, value: row.sda),
                _MatrixLine(label: labels.colOneness, value: row.oneness),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _MatrixLine extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _MatrixLine({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: highlight ? scheme.primaryContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: highlight ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TraditionDetailSheet extends StatelessWidget {
  final ChurchTradition tradition;
  final _HistoryLabels labels;

  const _TraditionDetailSheet({
    required this.tradition,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => SafeArea(
        top: false,
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: tradition.isProtestant
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tradition.badge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: tradition.isProtestant
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              tradition.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (tradition.ethiopianName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                tradition.ethiopianName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 14),
            _DetailFact(label: labels.foundedLabel, value: tradition.founded),
            _DetailFact(label: labels.canonLabel, value: tradition.canon),
            if (tradition.keyFigures.isNotEmpty)
              _DetailFact(
                label: labels.figuresLabel,
                value: tradition.keyFigures.join(', '),
              ),
            _DetailFact(
              label: labels.ethiopianHistoryLabel,
              value: tradition.ethiopianHistory,
            ),
            if (tradition.trinityChristology.isNotEmpty)
              _DetailFact(
                label: labels.trinityLabel,
                value: tradition.trinityChristology,
              ),
            if (tradition.salvationDoctrine.isNotEmpty)
              _DetailFact(
                label: labels.salvationLabel,
                value: tradition.salvationDoctrine,
              ),
            const SizedBox(height: 6),
            Text(
              labels.coreTeachingsLabel,
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final item in tradition.coreDoctrines)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: TextStyle(color: scheme.primary)),
                    Expanded(
                      child: Text(
                        item,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                          height: 1.42,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (tradition.scriptureAnchors.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                labels.scriptureAnchorsLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              for (final ref in tradition.scriptureAnchors)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• $ref',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 8),
            _DetailFact(
              label: labels.ordinancesLabel,
              value: tradition.ordinances,
            ),
            if (tradition.worshipAndPractice.isNotEmpty)
              _DetailFact(
                label: labels.worshipLabel,
                value: tradition.worshipAndPractice,
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    labels.comparisonHeading,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tradition.protestantComparison,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurface,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailFact extends StatelessWidget {
  final String label;
  final String value;

  const _DetailFact({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface,
              height: 1.42,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageSwitch extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _LanguageSwitch({
    required this.selected,
    required this.onSelect,
  });

  static const _options = [
    ('en', 'EN'),
    ('am', 'አማ'),
    ('om', 'OM'),
    ('ti', 'ትግ'),
    ('so', 'SO'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (code, label) in _options)
            GestureDetector(
              onTap: () => onSelect(code),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: selected == code
                      ? scheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected == code
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryLabels {
  final String tabProtestant;
  final String tabCreedsGlossary;
  final String tabEducational;
  final String tabCompare;
  final String creedsHeading;
  final String glossaryHeading;
  final String sourcesHeading;
  final String educationalNote;
  final String colProtestant;
  final String colEotc;
  final String colCatholic;
  final String colSda;
  final String colOneness;
  final String foundedLabel;
  final String canonLabel;
  final String figuresLabel;
  final String ethiopianHistoryLabel;
  final String trinityLabel;
  final String salvationLabel;
  final String coreTeachingsLabel;
  final String scriptureAnchorsLabel;
  final String ordinancesLabel;
  final String worshipLabel;
  final String comparisonHeading;

  const _HistoryLabels({
    required this.tabProtestant,
    required this.tabCreedsGlossary,
    required this.tabEducational,
    required this.tabCompare,
    required this.creedsHeading,
    required this.glossaryHeading,
    required this.sourcesHeading,
    required this.educationalNote,
    required this.colProtestant,
    required this.colEotc,
    required this.colCatholic,
    required this.colSda,
    required this.colOneness,
    required this.foundedLabel,
    required this.canonLabel,
    required this.figuresLabel,
    required this.ethiopianHistoryLabel,
    required this.trinityLabel,
    required this.salvationLabel,
    required this.coreTeachingsLabel,
    required this.scriptureAnchorsLabel,
    required this.ordinancesLabel,
    required this.worshipLabel,
    required this.comparisonHeading,
  });

  static const _en = _HistoryLabels(
    tabProtestant: 'Protestant & Ethiopian',
    tabCreedsGlossary: 'Creeds & Pillars',
    tabEducational: 'Other Traditions (Educational)',
    tabCompare: 'Doctrine Comparison',
    creedsHeading: 'Historic Creeds & Systematic Theology Pillars',
    glossaryHeading: 'Core Biblical & Theological Glossary',
    sourcesHeading: 'Historical Sources & Confessions',
    educationalNote:
        'Included strictly for accurate historical and doctrinal education from an evangelical Protestant study perspective.',
    colProtestant: 'Protestant (Evangelical)',
    colEotc: 'Orthodox (EOTC)',
    colCatholic: 'Catholic',
    colSda: 'Seventh-day Adventist',
    colOneness: "Oneness ('Jesus Only')",
    foundedLabel: 'Founded / Roots',
    canonLabel: 'Bible Canon',
    figuresLabel: 'Key Historical Figures',
    ethiopianHistoryLabel: 'Ethiopian History',
    trinityLabel: 'Trinity & Christology',
    salvationLabel: 'Doctrine of Salvation',
    coreTeachingsLabel: 'Core Teachings & Beliefs',
    scriptureAnchorsLabel: 'Key Scripture Passages',
    ordinancesLabel: 'Baptism & Communion / Sacraments',
    worshipLabel: 'Worship & Practice',
    comparisonHeading: 'Protestant Perspective Comparison',
  );

  static const _am = _HistoryLabels(
    tabProtestant: 'ፕሮቴስታንት እና ኢትዮጵያዊ',
    tabCreedsGlossary: 'የእምነት መግለጫዎችና መዝገብ',
    tabEducational: 'ሌሎች ትውፊቶች (ለትምህርት)',
    tabCompare: 'የትምህርተ እምነት ንጽጽር',
    creedsHeading: 'ታሪካዊ የሃይማኖት መግለጫዎች እና የእምነት ምሰሶዎች',
    glossaryHeading: 'ዋና የሥነ መለኮት መዝገበ ቃላት',
    sourcesHeading: 'ታሪካዊ ምንጮች እና የእምነት መግለጫዎች',
    educationalNote:
        'ከወንጌላዊ ፕሮቴስታንት የመጽሐፍ ቅዱስ ጥናት አንጻር ለትክክለኛ ታሪካዊና ሥነ መለኮታዊ ትምህርት ብቻ የተካተተ።',
    colProtestant: 'ፕሮቴስታንት (ወንጌላዊ)',
    colEotc: 'ኦርቶዶክስ ተዋሕዶ (EOTC)',
    colCatholic: 'ካቶሊክ',
    colSda: 'ሰባተኛ ቀን አድቬንቲስት',
    colOneness: "ዋነስ ('ኢየሱስ ብቻ')",
    foundedLabel: 'መነሻ / መሠረት',
    canonLabel: 'የመጽሐፍ ቅዱስ ቀኖና',
    figuresLabel: 'ዋና ታሪካዊ ሰዎች',
    ethiopianHistoryLabel: 'የኢትዮጵያ ታሪክ',
    trinityLabel: 'ሥላሴ እና ክርስቶሎጂ',
    salvationLabel: 'የድነት ትምህርት',
    coreTeachingsLabel: 'ዋና ዋና ትምህርቶች እና እምነቶች',
    scriptureAnchorsLabel: 'ዋና የመጽሐፍ ቅዱስ ጥቅሶች',
    ordinancesLabel: 'ጥምቀት እና ቅዱስ ቁርባን / ምሥጢራት',
    worshipLabel: 'አምልኮ እና ልምምድ',
    comparisonHeading: 'ከፕሮቴስታንት ትምህርት ጋር ንጽጽር',
  );

  static const _om = _HistoryLabels(
    tabProtestant: 'Pirootestaantii & Itoophiyaa',
    tabCreedsGlossary: 'Labsii Amantii & Kuusaa',
    tabEducational: 'Aadaalee Biroo (Barumsaaf)',
    tabCompare: 'Walbira Qabinsa Barnootaa',
    creedsHeading: 'Labsiiwwan Amantii Seenaawaa & Utubaawwan Barnootaa',
    glossaryHeading: 'Kuusaa Jechoota Barnoota Hafuuraa',
    sourcesHeading: 'Maddoota Seenaa fi Labsii Amantii',
    educationalNote:
        'Ilaalcha qo\'annoo Macaafa Qulqulluu Pirootestaantii Wangeelaa irraa barumsa seenaa fi barnoota sirriitiif qofa kan hammatame.',
    colProtestant: 'Pirootestaantii (Wangeelaa)',
    colEotc: 'Ortodoksii (EOTC)',
    colCatholic: 'Kaatolikii',
    colSda: 'Adveentistii Guyyaa 7ffaa',
    colOneness: "Tokkummaa ('Yesuus Qofa')",
    foundedLabel: 'Hundeeffama / Bu\'uura',
    canonLabel: 'Qanoonaa Macaafa Qulqulluu',
    figuresLabel: 'Namoota Seenaa Ijoo',
    ethiopianHistoryLabel: 'Seenaa Itoophiyaa',
    trinityLabel: 'Sillaasee fi Kiristooloojii',
    salvationLabel: 'Barnoota Fayyinaa',
    coreTeachingsLabel: 'Barnootaa fi Amantii Ijoo',
    scriptureAnchorsLabel: 'Caqasoota Bu\'uuraa',
    ordinancesLabel: 'Cuuphaa fi Irbaata Gooftaa / Mistiraata',
    worshipLabel: 'Waaqeffannaa fi Shaakala',
    comparisonHeading: 'Walbira Qabinsa Ilaalcha Pirootestaantii',
  );

  static const _ti = _HistoryLabels(
    tabProtestant: 'ፕሮቴስታንትን ኢትዮጵያ/ኤርትራን',
    tabCreedsGlossary: 'መግለጺ እምነትን መዝገበ ቃላትን',
    tabEducational: 'ካልኦት ትውፊታት (ንትምህርቲ)',
    tabCompare: 'ምንጽጻር ትምህርተ እምነት',
    creedsHeading: 'ታሪኻውያን መግለጺታት እምነትን ዓምድታትን',
    glossaryHeading: 'መዝገበ ቃላት ሥነ መለኮት',
    sourcesHeading: 'ታሪኻውያን ምንጭታት',
    educationalNote: 'ካብ ወንጌላዊ ፕሮቴስታንት መጽናዕቲ መጽሓፍ ቅዱስ ብትኽክለኛ መረጃ ንትምህርቲ ጥራይ ዝተኻተተ።',
    colProtestant: 'ፕሮቴስታንት (ወንጌላዊ)',
    colEotc: 'ኦርቶዶክስ (EOTC)',
    colCatholic: 'ካቶሊክ',
    colSda: 'ኣድቬንቲስት',
    colOneness: "ዋነስ ('ኢየሱስ ጥራይ')",
    foundedLabel: 'መበገሲ / መሠረት',
    canonLabel: 'ቀኖና መጽሓፍ ቅዱስ',
    figuresLabel: 'ቀንዲ ታሪኻውያን ሰባት',
    ethiopianHistoryLabel: 'ታሪኽ ኢትዮጵያን ኤርትራን',
    trinityLabel: 'ሥላሴን ክርስቶሎጅን',
    salvationLabel: 'ትምህርቲ ድሕነት',
    coreTeachingsLabel: 'ቀንዲ ትምህርታትን እምነትን',
    scriptureAnchorsLabel: 'ቀንዲ ጥቕስታት መጽሓፍ ቅዱስ',
    ordinancesLabel: 'ጥምቀትን ቅዱስ ቁርባንን',
    worshipLabel: 'ኣምልኾን ተግባርን',
    comparisonHeading: 'ምንጽጻር ምስ ትምህርቲ ፕሮቴስታንት',
  );

  static const _so = _HistoryLabels(
    tabProtestant: 'Protestant & Itoobiya',
    tabCreedsGlossary: 'Caqiidooyin & Eray-bixin',
    tabEducational: 'Dhaqammo Kale (Barasho)',
    tabCompare: 'Isbarbar-dhigga Caqiidada',
    creedsHeading: 'Caqiidooyinka Taariikhiga ah & Tiirarka Diinta',
    glossaryHeading: 'Eray-bixinta Muhiimka ah',
    sourcesHeading: 'Ilaha Taariikhiga ah',
    educationalNote: 'Waxaa loo daray waxbarasho taariikhi iyo caqiido ah oo sax ah.',
    colProtestant: 'Protestant (Wangeel)',
    colEotc: 'Orthodox (EOTC)',
    colCatholic: 'Catholic',
    colSda: 'Seventh-day Adventist',
    colOneness: "Oneness ('Ciise Keliya')",
    foundedLabel: 'Aasaaska / Xididdada',
    canonLabel: 'Kutubta Kitaabka',
    figuresLabel: 'Hoggaamiyeyaasha Taariikhiga ah',
    ethiopianHistoryLabel: 'Taariikhda Geeska Afrika',
    trinityLabel: 'Saddexmidnimada & Masiixa',
    salvationLabel: 'Caqiidada Badbaadada',
    coreTeachingsLabel: 'Waxbarista Ugu Muhiimsan',
    scriptureAnchorsLabel: 'Aayadaha Muhiimka ah',
    ordinancesLabel: 'Baabtiis & Cashada Sayidka',
    worshipLabel: 'Cibaadada & Dhaqanka',
    comparisonHeading: 'Isbarbar-dhigga Aragtida Protestant-ka',
  );

  static _HistoryLabels forLang(String lang) {
    switch (lang) {
      case 'am':
        return _am;
      case 'om':
        return _om;
      case 'ti':
        return _ti;
      case 'so':
        return _so;
      default:
        return _en;
    }
  }
}
