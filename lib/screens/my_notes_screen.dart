import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../providers/bible_provider.dart';
import '../widgets/app_surface.dart';
import '../widgets/verse_action_toolbar.dart';

class MyNotesScreen extends StatefulWidget {
  final VoidCallback? onOpenReader;

  const MyNotesScreen({super.key, this.onOpenReader});

  @override
  State<MyNotesScreen> createState() => _MyNotesScreenState();
}

class _MyNotesScreenState extends State<MyNotesScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bible = context.read<BibleProvider>();
      bible.loadAllNotes();
      bible.loadStudyNotes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    setState(() => _query = q);
    final bible = context.read<BibleProvider>();
    bible.loadAllNotes(query: q);
    bible.loadStudyNotes(query: q);
  }

  Future<void> _openStudyNoteEditor({
    int? id,
    String initialTitle = '',
    String initialBody = '',
  }) async {
    final bible = context.read<BibleProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final str = AppStrings.read(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _StudyNoteEditorSheet(
        id: id,
        initialTitle: initialTitle,
        initialBody: initialBody,
        strings: str,
        onSave: (title, body) async {
          await bible.saveStudyNote(id: id, title: title, body: body);
          messenger.showSnackBar(SnackBar(content: Text(str.noteSaved)));
        },
        onDelete: id == null
            ? null
            : () async {
                await bible.deleteStudyNote(id);
                messenger.showSnackBar(SnackBar(content: Text(str.noteDeleted)));
              },
      ),
    );
  }

  Future<void> _editVerseNote(Map<String, dynamic> note) async {
    final bible = context.read<BibleProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final str = AppStrings.read(context);
    final translation = note['translation'] as String? ?? bible.currentTranslation;
    final bookId = note['book_id'] as String? ?? '';
    final bookName = note['book_name'] as String? ?? '';
    final chapter = note['chapter'] as int? ?? 1;
    final verse = note['verse'] as int? ?? 1;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => VerseNoteEditorSheet(
        reference: '$bookName $chapter:$verse',
        initialText: note['note'] as String? ?? '',
        hintText: str.noteHintText,
        canDelete: true,
        onSave: (text) async {
          await bible.saveNoteRaw(
            translation: translation,
            bookId: bookId,
            bookName: bookName,
            chapter: chapter,
            verse: verse,
            note: text,
          );
          messenger.showSnackBar(
            SnackBar(
              content: Text(text.trim().isEmpty ? str.noteDeleted : str.noteSaved),
            ),
          );
        },
        onDelete: () async {
          await bible.saveNoteRaw(
            translation: translation,
            bookId: bookId,
            bookName: bookName,
            chapter: chapter,
            verse: verse,
            note: '',
          );
          messenger.showSnackBar(SnackBar(content: Text(str.noteDeleted)));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = AppStrings.of(context);
    final bible = context.watch<BibleProvider>();
    final verseNotes = bible.allNotes;
    final studyNotes = bible.studyNotes;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.menuMyNotes),
          bottom: TabBar(
            tabs: [
              Tab(
                text: verseNotes.isEmpty
                    ? s.verseNotes
                    : '${s.verseNotes}  ${verseNotes.length}',
              ),
              Tab(
                text: studyNotes.isEmpty
                    ? s.studyNotes
                    : '${s.studyNotes}  ${studyNotes.length}',
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            HapticFeedback.selectionClick();
            _openStudyNoteEditor();
          },
          icon: const Icon(LucideIcons.plus, size: 18),
          label: Text(s.newNote),
        ),
        body: AppColumn(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: s.searchNotesHint,
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: s.clearAction,
                            icon: const Icon(LucideIcons.x, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              _onSearch('');
                            },
                          ),
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    // Verse Notes
                    verseNotes.isEmpty
                        ? AppEmptyState(
                            icon: LucideIcons.fileEdit,
                            title: _query.isNotEmpty
                                ? 'No matching verse notes'
                                : 'No verse notes yet',
                            subtitle: _query.isNotEmpty
                                ? 'Try a different keyword.'
                                : 'Tap any verse while reading and choose Note.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(18, 10, 18, 96),
                            itemCount: verseNotes.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final note = verseNotes[i];
                              final book = note['book_name'] as String? ?? '';
                              final chapter = note['chapter'] as int? ?? 0;
                              final verse = note['verse'] as int? ?? 0;
                              final tr = note['translation'] as String? ?? '';
                              return AppSurface(
                                onTap: () async {
                                  if (tr.isNotEmpty &&
                                      tr != bible.currentTranslation &&
                                      bible.downloadedVersions
                                          .any((v) => v.id == tr)) {
                                    await bible.setTranslation(tr);
                                  }
                                  await bible.loadChapter(
                                    note['book_id'] as String? ?? '',
                                    chapter,
                                  );
                                  widget.onOpenReader?.call();
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '$book $chapter:$verse · ${bible.getVersionName(tr)}',
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(color: scheme.primary),
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: s.editNoteAction,
                                          visualDensity: VisualDensity.compact,
                                          icon: Icon(
                                            LucideIcons.pencil,
                                            size: 16,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                          onPressed: () => _editVerseNote(note),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      note['note'] as String? ?? '',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(height: 1.5),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                    // Study Notes
                    studyNotes.isEmpty
                        ? AppEmptyState(
                            icon: LucideIcons.fileText,
                            title: _query.isNotEmpty
                                ? s.noMatchingNotesLabel
                                : s.noStudyNotesYetLabel,
                            subtitle: s.noStudyNotesSubtitleLabel,
                            actionLabel: s.writeNoteAction,
                            onAction: () => _openStudyNoteEditor(),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(18, 10, 18, 96),
                            itemCount: studyNotes.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final note = studyNotes[i];
                              return AppSurface(
                                onTap: () => _openStudyNoteEditor(
                                  id: note['id'] as int?,
                                  initialTitle: note['title'] as String? ?? '',
                                  initialBody: note['body'] as String? ?? '',
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            (note['title'] as String? ?? '').isEmpty
                                                ? s.untitledLabel
                                                : note['title'] as String,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(color: scheme.primary),
                                          ),
                                        ),
                                        Icon(
                                          LucideIcons.pencil,
                                          size: 15,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                    if ((note['body'] as String? ?? '').isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        note['body'] as String? ?? '',
                                        maxLines: 5,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(height: 1.5),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudyNoteEditorSheet extends StatefulWidget {
  final int? id;
  final String initialTitle;
  final String initialBody;
  final AppStrings strings;
  final Future<void> Function(String title, String body) onSave;
  final Future<void> Function()? onDelete;

  const _StudyNoteEditorSheet({
    required this.id,
    required this.initialTitle,
    required this.initialBody,
    required this.strings,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<_StudyNoteEditorSheet> createState() => _StudyNoteEditorSheetState();
}

class _StudyNoteEditorSheetState extends State<_StudyNoteEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle);
    _bodyCtrl = TextEditingController(text: widget.initialBody);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final str = widget.strings;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.id == null ? str.newNote : str.studyNotes,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleCtrl,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: str.studyNoteTitleHint),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bodyCtrl,
            minLines: 5,
            maxLines: 10,
            autofocus: widget.id == null,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: str.studyNoteBodyHint),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (widget.onDelete != null)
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
                      if (_titleCtrl.text.trim().isEmpty &&
                          _bodyCtrl.text.trim().isEmpty) {
                        Navigator.pop(context);
                        return;
                      }
                      await widget.onSave(_titleCtrl.text, _bodyCtrl.text);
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
