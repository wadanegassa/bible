import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../providers/bible_provider.dart';
import '../widgets/app_surface.dart';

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
    final titleCtrl = TextEditingController(text: initialTitle);
    final bodyCtrl = TextEditingController(text: initialBody);
    final bible = context.read<BibleProvider>();
    final messenger = ScaffoldMessenger.of(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final bottom = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                id == null ? 'New Study Note' : 'Edit Study Note',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Title (e.g. Sunday Sermon, Faith Study)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bodyCtrl,
                minLines: 5,
                maxLines: 10,
                autofocus: id == null,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Write your reflections, prayers, or outline…',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (id != null)
                    TextButton(
                      onPressed: () async {
                        await bible.deleteStudyNote(id);
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Note deleted')),
                        );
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
                      if (titleCtrl.text.trim().isEmpty &&
                          bodyCtrl.text.trim().isEmpty) {
                        Navigator.pop(ctx);
                        return;
                      }
                      await bible.saveStudyNote(
                        id: id,
                        title: titleCtrl.text,
                        body: bodyCtrl.text,
                      );
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Study note saved')),
                      );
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

    titleCtrl.dispose();
    bodyCtrl.dispose();
  }

  Future<void> _editVerseNote(Map<String, dynamic> note) async {
    final ctrl = TextEditingController(text: note['note'] as String? ?? '');
    final bible = context.read<BibleProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final translation = note['translation'] as String? ?? bible.currentTranslation;
    final bookId = note['book_id'] as String? ?? '';
    final bookName = note['book_name'] as String? ?? '';
    final chapter = note['chapter'] as int? ?? 1;
    final verse = note['verse'] as int? ?? 1;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final bottom = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('$bookName $chapter:$verse', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                minLines: 4,
                maxLines: 8,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Your note…'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  TextButton(
                    onPressed: () async {
                      await bible.saveNoteRaw(
                        translation: translation,
                        bookId: bookId,
                        bookName: bookName,
                        chapter: chapter,
                        verse: verse,
                        note: '',
                      );
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Note deleted')),
                      );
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
                      await bible.saveNoteRaw(
                        translation: translation,
                        bookId: bookId,
                        bookName: bookName,
                        chapter: chapter,
                        verse: verse,
                        note: ctrl.text,
                      );
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Note updated')),
                      );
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

    ctrl.dispose();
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
                    hintText: 'Search all notes…',
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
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
                                          tooltip: 'Edit note',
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
                                ? 'No matching study notes'
                                : 'No study notes yet',
                            subtitle: 'Tap New Note to write a sermon or study note.',
                            actionLabel: 'Write note',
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
                                            note['title'] as String? ?? 'Untitled',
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
