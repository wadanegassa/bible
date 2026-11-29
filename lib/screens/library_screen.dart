import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/services/play_asset_pack_service.dart';
import '../core/services/study_pack_service.dart';
import '../data/models/bible_version_models.dart';
import '../providers/bible_provider.dart';
import '../widgets/app_surface.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _query = '';

  bool _matches(BibleVersion v) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return v.fullname.toLowerCase().contains(q) ||
        v.shortName.toLowerCase().contains(q) ||
        v.language.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    final bible = context.watch<BibleProvider>();
    final study = context.watch<StudyPackService>();

    final defaults = bible.defaultVersions;
    final defaultIds = defaults.map((v) => v.id).toSet();
    final byLanguage = <String, List<BibleVersion>>{};
    for (final v in bible.availableVersions) {
      if (defaultIds.contains(v.id) || !_matches(v)) continue;
      byLanguage.putIfAbsent(v.language, () => []).add(v);
    }
    final shownDefaults = defaults.where(_matches).toList();

    return AppPage(
      title: s.menuLibrary,
      subtitle: s.librarySubtitle,
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v.trim()),
          decoration: InputDecoration(
            hintText: s.filterVersionsHint,
            prefixIcon: const Icon(LucideIcons.search, size: 18),
          ),
        ),
        const SizedBox(height: 14),
        AppSurface(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                LucideIcons.wifi,
                size: 17,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.offlineLibraryBanner,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        AppSectionLabel(s.studyPackSection),
        AppGroup(
          children: [
            _StudyPackRow(study: study),
          ],
        ),
        const SizedBox(height: 28),
        if (shownDefaults.isNotEmpty) ...[
          AppSectionLabel(s.alwaysAvailable),
          AppGroup(
            children: [
              for (final v in shownDefaults) _VersionRow(version: v, bible: bible),
            ],
          ),
          const SizedBox(height: 28),
        ],
        for (final entry in byLanguage.entries) ...[
          AppSectionLabel(entry.key),
          AppGroup(
            children: [
              for (final v in entry.value) _VersionRow(version: v, bible: bible),
            ],
          ),
          const SizedBox(height: 28),
        ],
        if (shownDefaults.isEmpty && byLanguage.isEmpty)
          AppEmptyState(
            icon: LucideIcons.searchX,
            title: s.noBooksMatch,
            subtitle: s.filterVersionsHint,
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            s.libraryLicenseNote,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _VersionRow extends StatelessWidget {
  final BibleVersion version;
  final BibleProvider bible;

  const _VersionRow({required this.version, required this.bible});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final installing = bible.installingId == version.id;
    final isCurrent = bible.currentTranslation == version.id;
    final busy = bible.installingId != null;

    final details = [
      version.shortName,
      version.scopeLabel,
      if (!version.isDownloaded && version.sizeLabel.isNotEmpty) version.sizeLabel,
    ].join(' · ');

    Widget trailing;
    if (installing) {
      final p = bible.installProgress;
      trailing = SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          value: p != null && p > 0 ? p : null,
          strokeWidth: 2.2,
        ),
      );
    } else if (!version.isDownloaded) {
      trailing = OutlinedButton(
        onPressed: busy
            ? null
            : () => _attemptInstall(context, bible, version),
        style: OutlinedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: Text(AppStrings.of(context).installAction),
      );
    } else if (isCurrent) {
      trailing = Text(
        AppStrings.of(context).readingNowBadge,
        style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
      );
    } else {
      trailing = PopupMenuButton<String>(
        tooltip: AppStrings.of(context).settings,
        icon: Icon(LucideIcons.moreHorizontal, color: scheme.onSurfaceVariant),
        onSelected: (action) async {
          if (action == 'open') {
            await bible.setTranslation(version.id);
            if (context.mounted) Navigator.pop(context);
          } else if (action == 'remove') {
            await _confirmRemove(context);
          }
        },
        itemBuilder: (_) {
          final s = AppStrings.read(context);
          return [
            PopupMenuItem(value: 'open', child: Text(s.readThisVersion)),
            if (!version.bundled)
              PopupMenuItem(value: 'remove', child: Text(s.removeDownload)),
          ];
        },
      );
    }

    return AppRow(
      title: version.fullname,
      subtitle: details,
      trailing: trailing,
      onTap: version.isDownloaded && !isCurrent
          ? () async {
              await bible.setTranslation(version.id);
              if (context.mounted) Navigator.pop(context);
            }
          : null,
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final s = AppStrings.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.removeDownload),
        content: Text('${version.fullname} will be removed from this device. '
            'You can install it again later.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) await bible.uninstallVersion(version);
  }

  Future<void> _attemptInstall(
    BuildContext context,
    BibleProvider bible,
    BibleVersion version,
  ) async {
    HapticFeedback.selectionClick();
    final s = AppStrings.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await bible.installVersion(version);
    if (!ok && bible.installErrorKind != PackErrorKind.canceled && context.mounted) {
      final msg = bible.localizedInstallError(s);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(msg),
            duration: const Duration(seconds: 5),
            action: bible.installErrorKind == PackErrorKind.offline ||
                    bible.installErrorKind == PackErrorKind.timeout
                ? SnackBarAction(
                    label: s.retryAction,
                    onPressed: () {
                      if (context.mounted) _attemptInstall(context, bible, version);
                    },
                  )
                : null,
          ),
        );
    }
  }
}

class _StudyPackRow extends StatelessWidget {
  final StudyPackService study;

  const _StudyPackRow({required this.study});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);

    Widget trailing;
    if (study.isInstalling) {
      final p = study.progress;
      trailing = SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          value: p != null && p > 0 ? p : null,
          strokeWidth: 2.2,
        ),
      );
    } else if (study.isInstalled) {
      trailing = PopupMenuButton<String>(
        tooltip: s.settings,
        icon: Icon(LucideIcons.moreHorizontal, color: scheme.onSurfaceVariant),
        onSelected: (action) async {
          if (action == 'remove') {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(s.removeDownload),
                content: Text(s.studyPackTitle),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(s.cancel),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(s.delete),
                  ),
                ],
              ),
            );
            if (confirmed == true) await study.uninstall();
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'remove', child: Text(s.removeDownload)),
        ],
      );
    } else {
      trailing = OutlinedButton(
        onPressed: () => _download(context),
        style: OutlinedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: Text(s.installAction),
      );
    }

    return AppRow(
      title: s.studyPackTitle,
      subtitle: study.isInstalled
          ? s.studyPackInstalled
          : '${s.studyPackSubtitle} · ${study.sizeLabel}',
      trailing: trailing,
      onTap: study.isInstalled || study.isInstalling
          ? null
          : () => _download(context),
    );
  }

  Future<void> _download(BuildContext context) async {
    HapticFeedback.selectionClick();
    final s = AppStrings.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await study.install();
    if (!ok && context.mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(study.error ?? s.downloadErrorOffline),
            action: SnackBarAction(
              label: s.retryAction,
              onPressed: () {
                if (context.mounted) _download(context);
              },
            ),
          ),
        );
    }
  }
}
