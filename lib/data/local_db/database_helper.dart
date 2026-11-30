import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../core/services/data_protection_service.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  int _historyInsertsSincePrune = 0;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'bible_v6.db');
    final db = await openDatabase(
      path,
      version: 9,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        try {
          await db.rawQuery('PRAGMA journal_mode = WAL');
          await db.rawQuery('PRAGMA synchronous = NORMAL');
          await db.rawQuery('PRAGMA temp_store = MEMORY');
          await db.rawQuery('PRAGMA cache_size = -4000');
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_verses_ref ON verses (translation, book_id, chapter, verse)',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_verses_bookmarks ON verses (translation, is_bookmarked)',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_verses_highlights ON verses (translation, highlight_color)',
          );
        } catch (_) {}
      },
    );
    // Best-effort: keep notes/bookmarks/highlights out of iCloud / device backup.
    await DataProtectionService.protectDatabase(path);
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE translations (
        id TEXT PRIMARY KEY,
        language TEXT,
        language_name TEXT,
        dialect TEXT,
        name TEXT,
        short_name TEXT,
        publisher TEXT,
        year INTEGER,
        license_type TEXT,
        attribution TEXT,
        scope TEXT,
        book_count INTEGER,
        installed INTEGER DEFAULT 0,
        installed_at INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE books (
        translation TEXT NOT NULL,
        book_id TEXT NOT NULL,
        name TEXT NOT NULL,
        name_long TEXT,
        testament TEXT NOT NULL,
        chapter_count INTEGER NOT NULL,
        book_order INTEGER NOT NULL,
        PRIMARY KEY (translation, book_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE verses (
        db_id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_id TEXT NOT NULL,
        book_name TEXT NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        text TEXT NOT NULL,
        is_bookmarked INTEGER DEFAULT 0,
        translation TEXT NOT NULL,
        highlight_color TEXT
      )
    ''');

    await _createEngagementTables(db);

    await db.execute(
      'CREATE INDEX idx_verses_lookup ON verses (translation, book_id, chapter)',
    );
    await db.execute(
      'CREATE INDEX idx_verses_search ON verses (translation, text)',
    );
    await db.execute(
      'CREATE INDEX idx_books_translation ON books (translation, book_order)',
    );
  }

  Future<void> _createEngagementTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        translation TEXT NOT NULL,
        book_id TEXT NOT NULL,
        book_name TEXT NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        note TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        UNIQUE(translation, book_id, chapter, verse)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS reading_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        translation TEXT NOT NULL,
        book_id TEXT NOT NULL,
        book_name TEXT NOT NULL,
        chapter INTEGER NOT NULL,
        read_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS study_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_notes_lookup ON notes (translation, updated_at DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_history_lookup ON reading_history (read_at DESC)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_study_notes_lookup ON study_notes (updated_at DESC)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 6) {
      await db.execute('DROP TABLE IF EXISTS verses');
      await db.execute('DROP TABLE IF EXISTS books');
      await db.execute('DROP TABLE IF EXISTS translations');
      await _onCreate(db, newVersion);
      return;
    }
    if (oldVersion < 8) {
      await _createEngagementTables(db);
    }
    if (oldVersion < 9) {
      // Remove legacy auto-bundled defaults from prior dev builds so the
      // default trio (NASV, KJV, MacQul) appears cleanly unless user downloads more.
      for (final legacyId in ['gaz', 'engwebp', 'am']) {
        await db.delete('verses', where: 'translation = ?', whereArgs: [legacyId]);
        await db.delete('books', where: 'translation = ?', whereArgs: [legacyId]);
        await db.update(
          'translations',
          {'installed': 0},
          where: 'id = ?',
          whereArgs: [legacyId],
        );
      }
    }
  }

  Future<Set<String>> getInstalledTranslationIds() async {
    final db = await database;
    final rows = await db.query(
      'translations',
      columns: ['id'],
      where: 'installed = 1',
    );
    return rows.map((row) => row['id'] as String).toSet();
  }

  Future<bool> isTranslationInstalled(String translationId) async {
    final db = await database;
    final rows = await db.query(
      'translations',
      columns: ['id'],
      where: 'id = ? AND installed = 1',
      whereArgs: [translationId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<bool> hasTranslationContent(String translationId) async {
    final db = await database;
    final b = await db.query(
      'books',
      columns: ['book_id'],
      where: 'translation = ?',
      whereArgs: [translationId],
      limit: 1,
    );
    if (b.isEmpty) return false;
    final v = await db.query(
      'verses',
      columns: ['db_id'],
      where: 'translation = ?',
      whereArgs: [translationId],
      limit: 1,
    );
    return v.isNotEmpty;
  }

  Future<({int books, int verses})> translationContentCounts(
    String translationId,
  ) async {
    final db = await database;
    final books = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM books WHERE translation = ?',
      [translationId],
    );
    final verses = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM verses WHERE translation = ?',
      [translationId],
    );
    return (
      books: (books.first['c'] as int?) ?? 0,
      verses: (verses.first['c'] as int?) ?? 0,
    );
  }

  /// Sample verse used to detect a wrong-language pack install.
  Future<({String? bookName, String? text})> getSampleVerse(
    String translationId, {
    String bookId = 'GEN',
    int chapter = 1,
    int verse = 1,
  }) async {
    final db = await database;
    final bookRows = await db.query(
      'books',
      columns: ['name'],
      where: 'translation = ? AND book_id = ?',
      whereArgs: [translationId, bookId],
      limit: 1,
    );
    final verseRows = await db.query(
      'verses',
      columns: ['text', 'book_name'],
      where: 'translation = ? AND book_id = ? AND chapter = ? AND verse = ?',
      whereArgs: [translationId, bookId, chapter, verse],
      limit: 1,
    );
    final bookName = bookRows.isEmpty
        ? null
        : bookRows.first['name'] as String?;
    if (verseRows.isEmpty) {
      return (bookName: bookName, text: null);
    }
    return (
      bookName: bookName ?? verseRows.first['book_name'] as String?,
      text: verseRows.first['text'] as String?,
    );
  }

  Future<void> installTranslationPack(Map<String, dynamic> pack) async {
    final db = await database;
    final translationId = pack['id'] as String;
    final books = (pack['books'] as List).cast<Map<String, dynamic>>();

    await db.transaction((txn) async {
      // Preserve existing bookmarks and highlights before replacing verses.
      final existingMarks = await txn.query(
        'verses',
        columns: ['book_id', 'chapter', 'verse', 'is_bookmarked', 'highlight_color'],
        where: 'translation = ? AND (is_bookmarked = 1 OR highlight_color IS NOT NULL)',
        whereArgs: [translationId],
      );
      final savedMarks = <String, ({bool bookmarked, String? color})>{};
      for (final row in existingMarks) {
        final key = '${row['book_id']}.${row['chapter']}.${row['verse']}';
        savedMarks[key] = (
          bookmarked: row['is_bookmarked'] == 1,
          color: row['highlight_color'] as String?,
        );
      }

      await txn.delete('verses', where: 'translation = ?', whereArgs: [translationId]);
      await txn.delete('books', where: 'translation = ?', whereArgs: [translationId]);
      await txn.delete('translations', where: 'id = ?', whereArgs: [translationId]);

      final license = (pack['license'] as Map?)?.cast<String, dynamic>() ?? {};
      await txn.insert('translations', {
        'id': translationId,
        'language': pack['language'],
        'language_name': pack['languageName'],
        'dialect': pack['dialect'],
        'name': pack['name'],
        'short_name': pack['shortName'],
        'publisher': pack['publisher'],
        'year': pack['year'],
        'license_type': license['type'],
        'attribution': pack['attribution'],
        'scope': pack['scope'],
        'book_count': pack['bookCount'] ?? books.length,
        'installed': 1,
        'installed_at': DateTime.now().millisecondsSinceEpoch,
      });

      final verseBatch = txn.batch();
      final bookBatch = txn.batch();

      for (var i = 0; i < books.length; i++) {
        final book = books[i];
        final bookId = book['id'] as String;
        final bookName = book['name'] as String;
        final chapters = (book['chapters'] as List).cast<Map<String, dynamic>>();

        bookBatch.insert('books', {
          'translation': translationId,
          'book_id': bookId,
          'name': bookName,
          'name_long': book['nameLong'] ?? bookName,
          'testament': book['testament'] ?? 'old',
          'chapter_count': chapters.length,
          'book_order': i + 1,
        });

        for (final chapter in chapters) {
          final chapterNum = chapter['number'] as int;
          final verses = (chapter['verses'] as List).cast<Map<String, dynamic>>();
          for (final verse in verses) {
            final vNum = verse['number'] as int;
            final mark = savedMarks['$bookId.$chapterNum.$vNum'];
            verseBatch.insert('verses', {
              'book_id': bookId,
              'book_name': bookName,
              'chapter': chapterNum,
              'verse': vNum,
              'text': verse['text'] ?? '',
              'is_bookmarked': (mark?.bookmarked ?? false) ? 1 : 0,
              'translation': translationId,
              'highlight_color': mark?.color,
            });
          }
        }
      }

      await bookBatch.commit(noResult: true);
      await verseBatch.commit(noResult: true);
    });
  }

  Future<void> uninstallTranslation(String translationId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('verses', where: 'translation = ?', whereArgs: [translationId]);
      await txn.delete('books', where: 'translation = ?', whereArgs: [translationId]);
      await txn.update(
        'translations',
        {'installed': 0},
        where: 'id = ?',
        whereArgs: [translationId],
      );
    });
  }

  Future<List<Map<String, dynamic>>> getBooks(String translation) async {
    final db = await database;
    return db.query(
      'books',
      where: 'translation = ?',
      whereArgs: [translation],
      orderBy: 'book_order ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getVerses(
    String bookId,
    int chapter, {
    required String translation,
  }) async {
    final db = await database;
    return db.query(
      'verses',
      where: 'book_id = ? AND chapter = ? AND translation = ?',
      whereArgs: [bookId, chapter, translation],
      orderBy: 'verse ASC',
    );
  }

  Future<void> toggleBookmark(int dbId, bool isBookmarked) async {
    final db = await database;
    await db.update(
      'verses',
      {'is_bookmarked': isBookmarked ? 1 : 0},
      where: 'db_id = ?',
      whereArgs: [dbId],
    );
  }

  Future<void> updateHighlight(int dbId, String? color) async {
    final db = await database;
    await db.update(
      'verses',
      {'highlight_color': color},
      where: 'db_id = ?',
      whereArgs: [dbId],
    );
  }

  Future<List<Map<String, dynamic>>> getBookmarks({required String translation}) async {
    final db = await database;
    return db.query(
      'verses',
      where: 'is_bookmarked = 1 AND translation = ?',
      whereArgs: [translation],
      orderBy: 'db_id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getVersesRange({
    required String translation,
    required String bookId,
    required int startChapter,
    required int startVerse,
    required int endChapter,
    required int endVerse,
  }) async {
    final db = await database;
    if (startChapter == endChapter) {
      return db.query(
        'verses',
        where: 'translation = ? AND book_id = ? AND chapter = ? AND verse >= ? AND verse <= ?',
        whereArgs: [translation, bookId, startChapter, startVerse, endVerse],
        orderBy: 'verse ASC',
      );
    }
    return db.query(
      'verses',
      where:
          'translation = ? AND book_id = ? AND ((chapter = ? AND verse >= ?) OR (chapter > ? AND chapter < ?) OR (chapter = ? AND verse <= ?))',
      whereArgs: [
        translation,
        bookId,
        startChapter,
        startVerse,
        startChapter,
        endChapter,
        endChapter,
        endVerse,
      ],
      orderBy: 'chapter ASC, verse ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getStudyNotes({String? query}) async {
    final db = await database;
    if (query != null && query.trim().isNotEmpty) {
      final q = '%${query.trim()}%';
      return db.query(
        'study_notes',
        where: 'title LIKE ? OR body LIKE ?',
        whereArgs: [q, q],
        orderBy: 'updated_at DESC',
      );
    }
    return db.query('study_notes', orderBy: 'updated_at DESC');
  }

  Future<int> upsertStudyNote({
    int? id,
    required String title,
    required String body,
  }) async {
    final db = await database;
    final cleanTitle = title.trim().isEmpty ? 'Untitled Note' : title.trim();
    final cleanBody = body.trim();
    final now = DateTime.now().millisecondsSinceEpoch;
    if (id != null) {
      await db.update(
        'study_notes',
        {'title': cleanTitle, 'body': cleanBody, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [id],
      );
      return id;
    }
    return db.insert('study_notes', {
      'title': cleanTitle,
      'body': cleanBody,
      'updated_at': now,
    });
  }

  Future<void> deleteStudyNote(int id) async {
    final db = await database;
    await db.delete('study_notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> searchVerses(
    String query, {
    required String translation,
  }) async {
    final db = await database;
    return db.query(
      'verses',
      where: 'text LIKE ? AND translation = ?',
      whereArgs: ['%$query%', translation],
      limit: 50,
    );
  }

  Future<List<Map<String, dynamic>>> getHighlights({required String translation}) async {
    final db = await database;
    return db.query(
      'verses',
      where: 'highlight_color IS NOT NULL AND translation = ?',
      whereArgs: [translation],
      orderBy: 'book_id ASC, chapter ASC, verse ASC',
    );
  }

  Future<Map<String, dynamic>?> getVerseByRef({
    required String translation,
    required String bookId,
    required int chapter,
    required int verse,
  }) async {
    final db = await database;
    final rows = await db.query(
      'verses',
      where: 'translation = ? AND book_id = ? AND chapter = ? AND verse = ?',
      whereArgs: [translation, bookId, chapter, verse],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> upsertNote({
    required String translation,
    required String bookId,
    required String bookName,
    required int chapter,
    required int verse,
    required String note,
  }) async {
    final db = await database;
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      await db.delete(
        'notes',
        where: 'translation = ? AND book_id = ? AND chapter = ? AND verse = ?',
        whereArgs: [translation, bookId, chapter, verse],
      );
      return;
    }
    await db.insert(
      'notes',
      {
        'translation': translation,
        'book_id': bookId,
        'book_name': bookName,
        'chapter': chapter,
        'verse': verse,
        'note': trimmed,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getNote({
    required String translation,
    required String bookId,
    required int chapter,
    required int verse,
  }) async {
    final db = await database;
    final rows = await db.query(
      'notes',
      columns: ['note'],
      where: 'translation = ? AND book_id = ? AND chapter = ? AND verse = ?',
      whereArgs: [translation, bookId, chapter, verse],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['note'] as String?;
  }

  Future<List<Map<String, dynamic>>> getNotes({
    String? translation,
    String? query,
  }) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];
    if (translation != null) {
      where.add('translation = ?');
      args.add(translation);
    }
    if (query != null && query.trim().isNotEmpty) {
      where.add('(note LIKE ? OR book_name LIKE ?)');
      args.add('%${query.trim()}%');
      args.add('%${query.trim()}%');
    }
    return db.query(
      'notes',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'updated_at DESC',
    );
  }

  Future<void> addHistory({
    required String translation,
    required String bookId,
    required String bookName,
    required int chapter,
  }) async {
    final db = await database;
    await db.insert('reading_history', {
      'translation': translation,
      'book_id': bookId,
      'book_name': bookName,
      'chapter': chapter,
      'read_at': DateTime.now().millisecondsSinceEpoch,
    });
    _historyInsertsSincePrune++;
    if (_historyInsertsSincePrune >= 10) {
      _historyInsertsSincePrune = 0;
      await db.rawDelete('''
        DELETE FROM reading_history
        WHERE id NOT IN (
          SELECT id FROM reading_history ORDER BY read_at DESC LIMIT 100
        )
      ''');
    }
  }

  Future<List<Map<String, dynamic>>> getHistory({int limit = 30}) async {
    final db = await database;
    return db.query(
      'reading_history',
      orderBy: 'read_at DESC',
      limit: limit,
    );
  }
}
