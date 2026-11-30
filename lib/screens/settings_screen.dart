import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../providers/bible_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/app_surface.dart';
import 'library_screen.dart';
import 'privacy_policy_screen.dart';
import 'reminders_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _openLanguagePicker(BuildContext context) {
    final locale = context.read<LocaleProvider>();
    final s = AppStrings.read(context);
    var search = '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final theme = Theme.of(ctx);
          final scheme = theme.colorScheme;
          final q = search.trim().toLowerCase();
          final options = AppStrings.supportedOptions.where((o) {
            if (q.isEmpty) return true;
            return o.name.toLowerCase().contains(q) ||
                o.nativeName.toLowerCase().contains(q) ||
                o.code.toLowerCase().contains(q);
          }).toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            minChildSize: 0.45,
            maxChildSize: 0.92,
            builder: (_, controller) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.appLanguageLabel, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      TextField(
                        onChanged: (v) => setSheetState(() => search = v),
                        decoration: InputDecoration(
                          hintText: s.search,
                          prefixIcon: const Icon(LucideIcons.search, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: scheme.outlineVariant),
                Expanded(
                  child: ListView.separated(
                    controller: controller,
                    itemCount: options.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      indent: 16,
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                    itemBuilder: (_, i) {
                      final opt = options[i];
                      final selected = opt.code == locale.languageCode;
                      return ListTile(
                        leading: Icon(
                          selected ? LucideIcons.check : LucideIcons.globe,
                          size: 18,
                          color: selected
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                        title: Text(
                          opt.code == 'auto'
                              ? s.autoFollowBibleLabel
                              : opt.nativeName == opt.name
                                  ? opt.name
                                  : '${opt.nativeName} · ${opt.name}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? scheme.primary : null,
                          ),
                        ),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          locale.setLanguage(opt.code);
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openThemePicker(BuildContext context) {
    final s = AppStrings.read(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _ThemeStudioSheet(strings: s),
    );
  }

  void _openFontPicker(BuildContext context) {
    final s = AppStrings.read(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _FontStudioSheet(strings: s),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final bible = context.watch<BibleProvider>();
    final s = AppStrings.of(context);

    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final activePreset = themeProvider.effectivePreset(platformBrightness);
    final currentFont = themeProvider.fontOption;
    final installedExtras =
        bible.downloadedVersions.where((v) => !v.bundled).length;

    final currentLangOpt = AppStrings.supportedOptions.firstWhere(
      (o) => o.code == localeProvider.languageCode,
      orElse: () => AppStrings.supportedOptions.first,
    );

    return AppPage(
      title: s.settings,
      children: [
        AppSectionLabel(s.themesSection),
        AppGroup(
          children: [
            _SwitchRow(
              icon: LucideIcons.smartphone,
              title: s.matchSystemTheme,
              subtitle: themeProvider.followSystem
                  ? s.systemPresetSubtitle(activePreset.name)
                  : '${activePreset.name} · ${activePreset.isDark ? s.darkWord : s.lightWord}',
              value: themeProvider.followSystem,
              onChanged: themeProvider.setFollowSystem,
            ),
            AppRow(
              icon: LucideIcons.palette,
              title: activePreset.name,
              subtitle: activePreset.subtitle,
              trailing: _ThemeSwatchBadge(preset: activePreset),
              showChevron: true,
              onTap: () => _openThemePicker(context),
            ),
          ],
        ),
        const SizedBox(height: 22),
        AppSectionLabel(s.readingSection),
        AppGroup(
          children: [
            AppRow(
              icon: LucideIcons.type,
              title: s.fontFamily,
              subtitle: '${currentFont.name} · ${currentFont.subtitle}',
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppTheme.sampleGlyphForScript(
                    AppTheme.scriptureScriptFamily(
                      languageCode: bible.currentLanguageCode,
                      script: bible.currentVersion?.script,
                    ),
                  ),
                  style: AppTheme.reading(
                    currentFont.id,
                    fontSize: 14,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ),
              showChevron: true,
              onTap: () => _openFontPicker(context),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.slidersHorizontal,
                        size: 19,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          s.textSize,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Text(
                          '${themeProvider.fontSize.round()} pt',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'A',
                        style: AppTheme.reading(
                          currentFont.id,
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: Slider(
                          value: themeProvider.fontSize.clamp(13, 36),
                          min: 13,
                          max: 36,
                          divisions: 23,
                          onChanged: themeProvider.setFontSize,
                        ),
                      ),
                      Text(
                        'A',
                        style: AppTheme.reading(
                          currentFont.id,
                          fontSize: 21,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _SwitchRow(
              icon: LucideIcons.users,
              title: s.familyMode,
              subtitle: s.familyModeSub,
              value: bible.familyMode,
              onChanged: (value) {
                bible.setFamilyMode(value);
                if (value && themeProvider.fontSize < 22) {
                  themeProvider.setFontSize(22);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 22),
        AppSectionLabel(s.languageSection),
        AppGroup(
          children: [
            AppRow(
              icon: LucideIcons.globe,
              title: s.appLanguageLabel,
              subtitle: currentLangOpt.code == 'auto'
                  ? '${s.autoFollowBibleLabel} (${bible.currentVersion?.language ?? 'English'})'
                  : currentLangOpt.nativeName,
              showChevron: true,
              onTap: () => _openLanguagePicker(context),
            ),
          ],
        ),
        const SizedBox(height: 22),
        AppSectionLabel('${s.dailyReadingSection} · ${s.librarySection}'),
        AppGroup(
          children: [
            AppRow(
              icon: LucideIcons.bellRing,
              title: s.menuReminders,
              subtitle: bible.reminderEnabled
                  ? TimeOfDay(
                      hour: bible.reminderHour,
                      minute: bible.reminderMinute,
                    ).format(context)
                  : s.offWord,
              showChevron: true,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RemindersScreen()),
              ),
            ),
            AppRow(
              icon: LucideIcons.library,
              title: s.menuLibrary,
              subtitle: installedExtras == 0
                  ? s.libraryLanguagesHint
                  : s.extraBiblesDownloaded(installedExtras),
              showChevron: true,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LibraryScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        AppSectionLabel(s.aboutSection),
        AppSurface(
          emphasized: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.28),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      LucideIcons.bookOpen,
                      size: 22,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.appTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${s.byLiq} · v1.1',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                s.aboutAppBody,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _AboutChip(
                    icon: LucideIcons.wifiOff,
                    label: s.aboutChipOffline,
                  ),
                  _AboutChip(
                    icon: LucideIcons.languages,
                    label: s.aboutChipLanguages,
                  ),
                  _AboutChip(
                    icon: LucideIcons.shieldCheck,
                    label: s.aboutChipPrivate,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppGroup(
          children: [
            AppRow(
              icon: LucideIcons.shieldCheck,
              title: s.privacyPolicyTitle,
              subtitle: s.privacyPolicySubtitle,
              showChevron: true,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AboutChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _AboutChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSwatchBadge extends StatelessWidget {
  final AppThemePreset preset;

  const _ThemeSwatchBadge({required this.preset});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: preset.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: preset.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: preset.surface,
              shape: BoxShape.circle,
              border: Border.all(color: preset.outlineVariant),
            ),
          ),
          const SizedBox(width: 4),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: preset.primary,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeStudioSheet extends StatelessWidget {
  final AppStrings strings;

  const _ThemeStudioSheet({required this.strings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final themeProvider = context.watch<ThemeProvider>();
    final activePreset =
        themeProvider.effectivePreset(MediaQuery.platformBrightnessOf(context));
    final lightPresets = AppTheme.presets.where((p) => !p.isDark).toList();
    final darkPresets = AppTheme.presets.where((p) => p.isDark).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.74,
      minChildSize: 0.48,
      maxChildSize: 0.92,
      builder: (_, controller) => SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                children: [
                  Icon(LucideIcons.palette, size: 19, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      strings.themesSection,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                children: [
                  AppSurface(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.smartphone,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.matchSystemTheme,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Light: ${themeProvider.lightPreset.name} · Dark: ${themeProvider.darkPreset.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: themeProvider.followSystem,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            themeProvider.setFollowSystem(v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppSectionLabel(strings.lightThemesLabel),
                  _PresetGrid(
                    presets: lightPresets,
                    activeId: activePreset.id,
                    onPick: themeProvider.setThemePreset,
                  ),
                  const SizedBox(height: 18),
                  AppSectionLabel(strings.darkThemesLabel),
                  _PresetGrid(
                    presets: darkPresets,
                    activeId: activePreset.id,
                    onPick: themeProvider.setThemePreset,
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

class _PresetGrid extends StatelessWidget {
  final List<AppThemePreset> presets;
  final String activeId;
  final ValueChanged<AppThemePreset> onPick;

  const _PresetGrid({
    required this.presets,
    required this.activeId,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final tileExtent = (64.0 * textScale.clamp(1.0, 1.5)).ceilToDouble();
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth > 500 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: presets.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: tileExtent,
          ),
          itemBuilder: (_, index) {
            final preset = presets[index];
            final selected = preset.id == activeId;
            return Material(
              color: preset.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: selected ? preset.primary : preset.outlineVariant,
                  width: selected ? 2 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onPick(preset);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: preset.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: preset.onSurface.withValues(alpha: 0.2),
                          ),
                        ),
                        child: selected
                            ? Icon(
                                LucideIcons.check,
                                size: 14,
                                color: preset.onPrimary,
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              preset.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.sans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: preset.onSurface,
                              ),
                            ),
                            Text(
                              preset.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.sans(
                                fontSize: 10.5,
                                color: preset.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _FontStudioSheet extends StatefulWidget {
  final AppStrings strings;

  const _FontStudioSheet({required this.strings});

  @override
  State<_FontStudioSheet> createState() => _FontStudioSheetState();
}

class _FontStudioSheetState extends State<_FontStudioSheet> {
  late String _category;
  late final String _scriptFamily;
  late final String _samplePassage;
  late final String _sampleGlyph;
  late final String _bibleLanguageLabel;

  static const _categories = [
    'All',
    'Ethiopic',
    'Serif',
    'Sans',
    'Study',
    'Expressive',
  ];

  @override
  void initState() {
    super.initState();
    final bible = context.read<BibleProvider>();
    _scriptFamily = AppTheme.scriptureScriptFamily(
      languageCode: bible.currentLanguageCode,
      script: bible.currentVersion?.script,
    );
    _samplePassage = AppTheme.samplePassageForLanguage(
      bible.currentLanguageCode,
    );
    _sampleGlyph = AppTheme.sampleGlyphForScript(_scriptFamily);
    _bibleLanguageLabel = bible.currentVersion?.language ??
        bible.currentLanguageCode ??
        '';
    _category = _scriptFamily == 'ethiopic' ? 'Ethiopic' : 'All';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final themeProvider = context.watch<ThemeProvider>();
    final ordered = AppTheme.fontsForScript(_scriptFamily);
    final fonts = _category == 'All'
        ? ordered
        : ordered.where((f) => f.category == _category).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.50,
      maxChildSize: 0.94,
      builder: (_, controller) => SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(LucideIcons.type, size: 19, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.strings.fontFamily,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        widget.strings.stylesCountLabel(fonts.length),
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                  if (_bibleLanguageLabel.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      widget.strings.fontForBibleLanguage(_bibleLanguageLabel),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Text(
                      _samplePassage,
                      style: AppTheme.reading(
                        themeProvider.fontId,
                        fontSize: 16.5,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var idx = 0; idx < _categories.length; idx++) ...[
                          if (idx > 0) const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(
                              widget.strings.fontCategoryLabel(_categories[idx]),
                            ),
                            selected: _categories[idx] == _category,
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() => _category = _categories[idx]);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Expanded(
              child: ListView.separated(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                itemCount: fonts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final font = fonts[index];
                  final selected = font.id == themeProvider.fontId;
                  final recommended = _scriptFamily == 'ethiopic'
                      ? font.category == 'Ethiopic'
                      : AppTheme.fontMatchesScript(font, _scriptFamily) &&
                          font.category != 'Ethiopic';
                  return Material(
                    color: selected
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color:
                            selected ? scheme.primary : scheme.outlineVariant,
                        width: selected ? 1.8 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        themeProvider.setFontId(font.id);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selected
                                    ? scheme.primary
                                    : scheme.surface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected
                                      ? scheme.primary
                                      : scheme.outlineVariant,
                                ),
                              ),
                              child: Text(
                                _sampleGlyph,
                                style: AppTheme.reading(
                                  font.id,
                                  fontSize: _scriptFamily == 'ethiopic' ? 17 : 19,
                                  height: 1.0,
                                  color: selected
                                      ? scheme.onPrimary
                                      : scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    font.name,
                                    style: AppTheme.reading(
                                      font.id,
                                      fontSize: 15.5,
                                      height: 1.2,
                                      color: selected
                                          ? scheme.primary
                                          : scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    recommended
                                        ? widget.strings.fontRecommendedForBible
                                        : font.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: recommended
                                          ? scheme.primary
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _samplePassage,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.reading(
                                      font.id,
                                      fontSize: 13.5,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: scheme.outlineVariant,
                                ),
                              ),
                              child: Text(
                                widget.strings.fontCategoryLabel(font.category),
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                            if (selected) ...[
                              const SizedBox(width: 8),
                              Icon(
                                LucideIcons.checkCircle2,
                                size: 18,
                                color: scheme.primary,
                              ),
                            ],
                          ],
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

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppRow(
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: () => onChanged(!value),
      trailing: Switch(
        value: value,
        onChanged: (v) {
          HapticFeedback.selectionClick();
          onChanged(v);
        },
      ),
    );
  }
}
