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

class VerseActionToolbar extends StatelessWidget {
  final Verse verse;
  final ValueChanged<String?> onHighlight;
  final VoidCallback onBookmark;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onNote;
  final VoidCallback onCompare;
  final VoidCallback onCrossRefs;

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

  static void show(BuildContext context, Verse verse, BibleProvider bible) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => VerseActionToolbar(
        verse: verse,
        onHighlight: (color) {
          bible.updateHighlight(verse, color);
          Navigator.pop(sheetContext);
        },
        onBookmark: () {
          bible.toggleBookmark(verse);
          Navigator.pop(sheetContext);
          messenger.showSnackBar(SnackBar(
            content: Text(verse.isBookmarked ? 'Removed from saved' : 'Saved'),
          ));
        },
        onCopy: () {
          Clipboard.setData(ClipboardData(text: bible.formatVerseCopy(verse)));
          Navigator.pop(sheetContext);
          messenger.showSnackBar(SnackBar(content: Text(AppStrings.read(context).verseCopied)));
        },
        onShare: () {
          Navigator.pop(sheetContext);
          VerseCardCreator.show(context, verse, shareText: bible.formatVerseCopy(verse));
        },
        onNote: () {
          Navigator.pop(sheetContext);
          _showNoteEditor(context, verse, bible);
        },
        onCompare: () {
          Navigator.pop(sheetContext);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CompareScreen(verse: verse)),
          );
        },
        onCrossRefs: () {
          Navigator.pop(sheetContext);
          bible.toggleCrossRef(verse);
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
    final controller = TextEditingController(text: existing ?? '');
    final messenger = ScaffoldMessenger.of(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final bottom = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 20 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(verse.reference, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                cleanVerseText(verse.text),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                minLines: 4,
                maxLines: 8,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: bible.familyMode ? 18 : 15,
                  height: 1.5,
                ),
                decoration: const InputDecoration(hintText: 'What stands out to you?'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (existing != null && existing.isNotEmpty)
                    TextButton(
                      onPressed: () async {
                        await bible.saveNote(verse, '');
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        messenger.showSnackBar(const SnackBar(content: Text('Note deleted')));
                      },
                      child: const Text('Delete'),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      await bible.saveNote(verse, controller.text);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      messenger.showSnackBar(SnackBar(
                        content: Text(
                          controller.text.trim().isEmpty ? 'Note removed' : 'Note saved',
                        ),
                      ));
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    verse.reference,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _Swatch(
                  label: 'Clear highlight',
                  selected: false,
                  enabled: verse.highlightColor != null,
                  onTap: () => onHighlight(null),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 44,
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
            const SizedBox(height: 16),
            Divider(color: scheme.outlineVariant),
            const SizedBox(height: 6),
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
                  iconBuilder: (c) => AppCrossIcon(size: 20, color: c),
                  label: s.refs,
                  onTap: onCrossRefs,
                ),
                _Action(icon: LucideIcons.gitCompare, label: s.compare, onTap: onCompare),
                _Action(icon: LucideIcons.copy, label: s.copy, onTap: onCopy),
                _Action(icon: LucideIcons.share2, label: s.share, onTap: onShare),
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
            width: 38,
            height: 38,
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
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              if (iconBuilder != null)
                iconBuilder!(color)
              else
                Icon(icon, size: 20, color: color),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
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
