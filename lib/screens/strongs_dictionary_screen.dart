import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/l10n/app_strings.dart';
import '../core/services/strongs_service.dart';
import '../core/services/study_pack_service.dart';
import '../core/theme/app_theme.dart';
import '../widgets/app_surface.dart';

class StrongsDictionaryScreen extends StatefulWidget {
  const StrongsDictionaryScreen({super.key});

  @override
  State<StrongsDictionaryScreen> createState() =>
      _StrongsDictionaryScreenState();
}

class _StrongsDictionaryScreenState extends State<StrongsDictionaryScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String? _langFilter; // null = all, 'hebrew', 'greek'
  bool _loading = true;
  bool _needsStudyPack = false;
  bool _downloadingPack = false;
  double? _downloadProgress;
  List<StrongsEntry> _results = const [];

  @override
  void initState() {
    super.initState();
    _runSearch();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    setState(() {
      _loading = true;
      _needsStudyPack = false;
    });
    if (!StudyPackService.instance.isInstalled) {
      if (!mounted) return;
      setState(() {
        _needsStudyPack = true;
        _results = const [];
        _loading = false;
      });
      return;
    }
    try {
      final entries = await StrongsService.instance.search(
        query: _query,
        languageFilter: _langFilter,
        limit: 120,
      );
      if (!mounted) return;
      setState(() {
        _results = entries;
        _loading = false;
      });
    } on StudyPackNotInstalledException {
      if (!mounted) return;
      setState(() {
        _needsStudyPack = true;
        _results = const [];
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
    if (ok) await _runSearch();
  }

  void _showEntrySheet(StrongsEntry entry) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final messenger = ScaffoldMessenger.of(context);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        entry.id,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      entry.isHebrew ? 'Hebrew (OT)' : 'Greek (NT)',
                      style: theme.textTheme.bodySmall,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: AppStrings.read(ctx).copy,
                      icon: const Icon(LucideIcons.copy, size: 18),
                      onPressed: () async {
                        final copiedLabel = AppStrings.read(ctx).entryCopied;
                        final text =
                            '${entry.id} · ${entry.lemma} (${entry.translit})\n${entry.definition}';
                        await Clipboard.setData(ClipboardData(text: text));
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        messenger.showSnackBar(
                          SnackBar(content: Text(copiedLabel)),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      entry.lemma,
                      style: AppTheme.serif(
                        fontSize: 30,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        [
                          if (entry.translit.isNotEmpty) entry.translit,
                          if (entry.pron.isNotEmpty) '(${entry.pron})',
                        ].join(' '),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (entry.definition.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    AppStrings.read(ctx).strongsDefLabel,
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    entry.definition,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
                  ),
                ],
                if (entry.derivation.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    AppStrings.read(ctx).strongsDerivLabel,
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.derivation,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                  ),
                ],
                if (entry.kjvUsage.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    AppStrings.read(ctx).strongsUsageLabel,
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.kjvUsage,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);

    if (_needsStudyPack) {
      final pack = StudyPackService.instance;
      return Scaffold(
        appBar: AppBar(title: Text(s.menuStrongs)),
        body: Center(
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
                if (_downloadingPack)
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      value: _downloadProgress != null &&
                              _downloadProgress! > 0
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
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.menuStrongs)),
      body: AppColumn(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
              child: TextField(
                controller: _controller,
                onChanged: (v) {
                  _query = v;
                  _runSearch();
                },
                decoration: InputDecoration(
                  hintText: s.searchStrongsHint,
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(LucideIcons.x, size: 16),
                          onPressed: () {
                            _controller.clear();
                            _query = '';
                            _runSearch();
                          },
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: Row(
                children: [
                  AppPill(
                    label: 'All',
                    selected: _langFilter == null,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _langFilter = null);
                      _runSearch();
                    },
                  ),
                  const SizedBox(width: 8),
                  AppPill(
                    label: 'Hebrew (H)',
                    selected: _langFilter == 'hebrew',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _langFilter = 'hebrew');
                      _runSearch();
                    },
                  ),
                  const SizedBox(width: 8),
                  AppPill(
                    label: 'Greek (G)',
                    selected: _langFilter == 'greek',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _langFilter = 'greek');
                      _runSearch();
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : _results.isEmpty
                      ? const AppEmptyState(
                          icon: LucideIcons.languages,
                          title: 'No entries found',
                          subtitle:
                              'Try a Strong number like H430 or G26, or an English word.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 32),
                          itemCount: _results.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final e = _results[index];
                            return AppSurface(
                              padding: const EdgeInsets.all(14),
                              onTap: () => _showEntrySheet(e),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 58,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      e.id,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: scheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              e.lemma,
                                              style: AppTheme.serif(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w500,
                                                color: scheme.onSurface,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                e.translit,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: scheme.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (e.definition.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            e.definition,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(height: 1.4),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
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
