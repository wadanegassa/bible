import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/l10n/app_strings.dart';
import '../core/utils/verse_text.dart';
import '../data/models/bible_models.dart';
import '../providers/bible_provider.dart';
import '../screens/compare_screen.dart';
import 'cross_reference_sheet.dart';
import 'verse_card_creator.dart';
import 'verse_study_sheet.dart';

class VerseActionToolbar extends StatelessWidget {
  final Verse verse;
  final ValueChanged<String?> onHighlight;
  final VoidCallback onBookmark;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onNote;
  final VoidCallback onCompare;
  final VoidCallback onCrossRefs;
  final VoidCallback onStudy;
  final VoidCallback? onSelectMore;

  const VerseActionToolbar({
    super.key,
    required this.verse,
    required this.onHighlight,
    required this.onBookmark,
    required this.onCopy,
    required this.onShare,
    required this.onNote,
    required this.onCompare,
    required this.onCrossRefs,
    required this.onStudy,
    this.onSelectMore,
  });

  static const highlightColors = <String, Color>{
    'Gold': Color(0xFFF3C95D),
    'Amber': Color(0xFFF29E5B),
    'Coral': Color(0xFFEE7B72),
    'Rose': Color(0xFFE892A9),
    'Lavender': Color(0xFFB59EE0),
    'Indigo': Color(0xFF8AA8E6),
    'Sky': Color(0xFF78BCE0),
    'Teal': Color(0xFF6EC6B8),
    'Sage': Color(0xFF8FC496),
    'Lime': Color(0xFFBBD275),
  };

  static String hexOf(Color color) =>
      '#${color.toARGB32().toRadixString(16).padLeft(8, '0')}';

  static void show(
    BuildContext context,
    Verse verse,
    BibleProvider bible, {
    VoidCallback? onSelectMore,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final s = AppStrings.read(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => VerseActionToolbar(
        verse: verse,
        onSelectMore: onSelectMore == null
            ? null
            : () {
                Navigator.pop(sheetContext);
                onSelectMore();
              },
        onHighlight: (color) {
          bible.updateHighlight(verse, color);
          Navigator.pop(sheetContext);
        },
        onBookmark: () {
          bible.toggleBookmark(verse);
          Navigator.pop(sheetContext);
          messenger.showSnackBar(SnackBar(
            content:
                Text(verse.isBookmarked ? s.removedFromSaved : s.savedLabel),
          ));
        },
        onCopy: () {
          Clipboard.setData(ClipboardData(text: bible.formatVerseCopy(verse)));
          Navigator.pop(sheetContext);
          messenger.showSnackBar(SnackBar(content: Text(s.verseCopied)));
        },
        onShare: () {
          Navigator.pop(sheetContext);
          if (!context.mounted) return;
          VerseCardCreator.show(
            context,
            verse,
            shareText: bible.formatVerseCopy(verse),
          );
        },
        onNote: () {
          Navigator.pop(sheetContext);
          if (!context.mounted) return;
          _showNoteEditor(context, verse, bible);
        },
        onCompare: () {
          Navigator.pop(sheetContext);
          navigator.push(
            MaterialPageRoute(builder: (_) => CompareScreen(verse: verse)),
          );
        },
        onCrossRefs: () {
          Navigator.pop(sheetContext);
          bible.toggleCrossRef(verse);
        },
        onStudy: () {
          Navigator.pop(sheetContext);
          if (!context.mounted) return;
          VerseStudySheet.show(
            context,
            verse: verse,
            translationShort: bible.currentVersion?.shortName ??
                bible.currentTranslation.toUpperCase(),
            translationId: bible.currentTranslation,
          );
        },
      ),
    );
  }

  static Future<void> _showNoteEditor(
    BuildContext context,
    Verse verse,
    BibleProvider bible,
  ) async {
    final existing = await bible.getNoteForVerse(verse);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final s = AppStrings.read(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => VerseNoteEditorSheet(
        reference: verse.reference,
        subtitle: cleanVerseText(verse.text),
        initialText: existing ?? '',
        hintText: s.noteHint,
        fontSize: bible.familyMode ? 18 : 15,
        canDelete: existing != null && existing.isNotEmpty,
        onSave: (text) async {
          await bible.saveNote(verse, text);
          messenger.showSnackBar(
            SnackBar(
              content: Text(text.trim().isEmpty ? s.noteDeleted : s.noteSaved),
            ),
          );
        },
        onDelete: () async {
          await bible.saveNote(verse, '');
          messenger.showSnackBar(SnackBar(content: Text(s.noteDeleted)));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    verse.reference,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _Swatch(
                  label: s.clearHighlight,
                  selected: false,
                  enabled: verse.highlightColor != null,
                  onTap: () => onHighlight(null),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: highlightColors.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final entry = highlightColors.entries.elementAt(index);
                  return _Swatch(
                    color: entry.value,
                    label: entry.key,
                    selected:
                        verse.highlightColor?.toLowerCase() == hexOf(entry.value),
                    onTap: () => onHighlight(hexOf(entry.value)),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Material(
              color: scheme.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: scheme.primary.withValues(alpha: 0.28)),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onStudy();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.bookOpenCheck,
                        size: 18,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.studyAndFathers,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 16,
                        color: scheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Divider(height: 1, color: scheme.outlineVariant),
            const SizedBox(height: 2),
            Row(
              children: [
                _Action(
                  icon: LucideIcons.bookmark,
                  label: verse.isBookmarked ? s.savedLabel : s.save,
                  active: verse.isBookmarked,
                  onTap: onBookmark,
                ),
                _Action(icon: LucideIcons.fileEdit, label: s.note, onTap: onNote),
                _Action(
                  iconBuilder: (c) => AppCrossIcon(size: 18, color: c),
                  label: s.refs,
                  onTap: onCrossRefs,
                ),
                _Action(icon: LucideIcons.gitCompare, label: s.compare, onTap: onCompare),
                _Action(icon: LucideIcons.copy, label: s.copy, onTap: onCopy),
                _Action(icon: LucideIcons.share2, label: s.share, onTap: onShare),
                if (onSelectMore != null)
                  _Action(
                    icon: LucideIcons.checkSquare,
                    label: s.selectMore,
                    onTap: onSelectMore!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final Color? color;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _Swatch({
    this.color,
    required this.label,
    required this.selected,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      selected: selected,
      child: Tooltip(
        message: label,
        child: InkResponse(
          radius: 26,
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onTap();
                }
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color ?? Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? scheme.onSurface
                    : color == null
                        ? scheme.outlineVariant
                        : Colors.transparent,
                width: selected ? 2 : 1,
              ),
            ),
            child: color == null
                ? Icon(
                    LucideIcons.ban,
                    size: 16,
                    color: enabled ? scheme.onSurfaceVariant : scheme.outlineVariant,
                  )
                : selected
                    ? const Icon(LucideIcons.check, size: 16, color: Color(0xFF1E1C19))
                    : null,
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData? icon;
  final Widget Function(Color color)? iconBuilder;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const _Action({
    this.icon,
    this.iconBuilder,
    required this.label,
    required this.onTap,
    this.active = false,
  }) : assert(icon != null || iconBuilder != null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = active ? scheme.primary : scheme.onSurface;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              if (iconBuilder != null)
                iconBuilder!(color)
              else
                Icon(icon, size: 18, color: color),
              const SizedBox(height: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: active ? scheme.primary : scheme.onSurfaceVariant,
                    ),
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

/// Reusable modal sheet for creating/editing a verse note.
/// Owns its [TextEditingController] so disposal only runs after the route exits.
class VerseNoteEditorSheet extends StatefulWidget {
  final String reference;
  final String? subtitle;
  final String initialText;
  final String hintText;
  final double fontSize;
  final bool canDelete;
  final Future<void> Function(String text) onSave;
  final Future<void> Function()? onDelete;

  const VerseNoteEditorSheet({
    super.key,
    required this.reference,
    this.subtitle,
    required this.initialText,
    required this.hintText,
    this.fontSize = 15,
    this.canDelete = false,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<VerseNoteEditorSheet> createState() => _VerseNoteEditorSheetState();
}

class _VerseNoteEditorSheetState extends State<VerseNoteEditorSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final str = AppStrings.of(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.reference, style: theme.textTheme.titleMedium),
          if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              widget.subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            minLines: 4,
            maxLines: 8,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: widget.fontSize,
              height: 1.5,
            ),
            decoration: InputDecoration(hintText: widget.hintText),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (widget.canDelete && widget.onDelete != null)
                TextButton(
                  onPressed: () async {
                    await widget.onDelete!();
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                  child: Text(str.delete),
                )
              else
                const SizedBox.shrink(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(str.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      await widget.onSave(_controller.text);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                    child: Text(str.save),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
