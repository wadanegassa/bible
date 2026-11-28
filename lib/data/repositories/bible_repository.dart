import '../local_db/database_helper.dart';
import '../models/bible_models.dart';
import '../models/bible_version_models.dart';
import '../services/bible_pack_service.dart';

class BibleRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final BiblePackService _packService = BiblePackService();

  BibleCatalog? _catalog;
  final Map<String, List<Book>> _booksCache = {};

  Future<BibleCatalog> loadCatalog({bool forceReload = false}) async {
    if (_catalog != null && !forceReload) return _catalog!;
    _catalog = await _packService.loadCatalog();
    return _catalog!;
  }

  Future<({BibleCatalog catalog, List<String> remainingDefaultIds})> ensureReady({
    String? preferredId,
  }) async {
    final catalog = await loadCatalog(forceReload: true);
    final remaining = await _packService.ensurePrimaryInstalled(
      catalog,
      preferredId: preferredId,
    );
    _catalog = await loadCatalog(forceReload: true);
    return (catalog: _catalog!, remainingDefaultIds: remaining);
  }

  Future<BibleCatalog> ensureRemainingDefaults(List<String> ids) async {
    if (ids.isNotEmpty) {
      final catalog = await loadCatalog();
      await _packService.ensureDefaultsInstalled(catalog, ids);
      _catalog = await loadCatalog(forceReload: true);
    }
    return _catalog!;
  }

  Future<void> installVersion(
    BibleVersion version, {
    void Function(double progress)? onProgress,
  }) async {
    await _packService.installVersion(version, onProgress: onProgress);
    _booksCache.remove(version.id);
    _catalog = await loadCatalog(forceReload: true);
  }

  Future<void> uninstallVersion(
    BibleVersion version, {
    List<BibleVersion> remainingInstalled = const [],
  }) async {
    await _packService.uninstallVersion(
      version,
      remainingInstalled: remainingInstalled,
    );
    _booksCache.remove(version.id);
    _catalog = await loadCatalog(forceReload: true);
  }

  Future<List<Book>> getBooks(String translation) async {
    final cached = _booksCache[translation];
    if (cached != null) return cached;
    final rows = await _dbHelper.getBooks(translation);
    final list = rows
        .map(
          (row) => Book(
            id: row['book_id'] as String,
            name: row['name'] as String,
            chapterCount: row['chapter_count'] as int,
            testament: Book.testamentFromString(row['testament']?.toString()),
          ),
        )
        .toList(growable: false);
    if (list.isNotEmpty) {
      _booksCache[translation] = list;
    }
    return list;
  }

  Future<List<Verse>> getVerses(
    String bookId,
    int chapter, {
    required String translation,
  }) async {
    final rows = await _dbHelper.getVerses(
      bookId,
      chapter,
      translation: translation,
    );
    return rows.map(Verse.fromMap).toList();
  }

  Future<void> toggleBookmark(Verse verse) async {
    await _dbHelper.toggleBookmark(verse.dbId!, !verse.isBookmarked);
  }

  Future<void> updateHighlight(Verse verse, String? color) async {
    await _dbHelper.updateHighlight(verse.dbId!, color);
  }

  Future<List<Verse>> search(String query, {required String translation}) async {
    final data = await _dbHelper.searchVerses(query, translation: translation);
    return data.map(Verse.fromMap).toList();
  }

  Future<List<Verse>> getBookmarks({required String translation}) async {
    final data = await _dbHelper.getBookmarks(translation: translation);
    return data.map(Verse.fromMap).toList();
  }

  Future<List<Verse>> getHighlights({required String translation}) async {
    final data = await _dbHelper.getHighlights(translation: translation);
    return data.map(Verse.fromMap).toList();
  }

  Future<Verse?> getVerseByRef({
    required String translation,
    required String bookId,
    required int chapter,
    required int verse,
  }) async {
    final row = await _dbHelper.getVerseByRef(
      translation: translation,
      bookId: bookId,
      chapter: chapter,
      verse: verse,
    );
    return row == null ? null : Verse.fromMap(row);
  }

  Future<void> upsertNote({
    required String translation,
    required String bookId,
    required String bookName,
    required int chapter,
    required int verse,
    required String note,
  }) async {
    await _dbHelper.upsertNote(
      translation: translation,
      bookId: bookId,
      bookName: bookName,
      chapter: chapter,
      verse: verse,
      note: note,
    );
  }

  Future<String?> getNote({
    required String translation,
    required String bookId,
    required int chapter,
    required int verse,
  }) {
    return _dbHelper.getNote(
      translation: translation,
      bookId: bookId,
      chapter: chapter,
      verse: verse,
    );
  }

  Future<List<Map<String, dynamic>>> getNotes({
    String? translation,
    String? query,
  }) {
    return _dbHelper.getNotes(translation: translation, query: query);
  }

  Future<List<Verse>> getVersesRange({
    required String translation,
    required String bookId,
    required int startChapter,
    required int startVerse,
    required int endChapter,
    required int endVerse,
  }) async {
    final rows = await _dbHelper.getVersesRange(
      translation: translation,
      bookId: bookId,
      startChapter: startChapter,
      startVerse: startVerse,
      endChapter: endChapter,
      endVerse: endVerse,
    );
    return rows.map(Verse.fromMap).toList();
  }

  Future<List<Map<String, dynamic>>> getStudyNotes({String? query}) {
    return _dbHelper.getStudyNotes(query: query);
  }

  Future<int> upsertStudyNote({
    int? id,
    required String title,
    required String body,
  }) {
    return _dbHelper.upsertStudyNote(id: id, title: title, body: body);
  }

  Future<void> deleteStudyNote(int id) {
    return _dbHelper.deleteStudyNote(id);
  }

  Future<void> addHistory({
    required String translation,
    required String bookId,
    required String bookName,
    required int chapter,
  }) {
    return _dbHelper.addHistory(
      translation: translation,
      bookId: bookId,
      bookName: bookName,
      chapter: chapter,
    );
  }

  Future<List<Map<String, dynamic>>> getHistory({int limit = 30}) {
    return _dbHelper.getHistory(limit: limit);
  }
}
