import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'strongs_service.dart';

class VerseWordStudy {
  final String gloss;
  final StrongsEntry entry;

  const VerseWordStudy({
    required this.gloss,
    required this.entry,
  });
}

class BookOverview {
  final String? purpose;
  final String? author;
  final String? date;
  final String? setting;
  final String? overview;
  final Map<String, String> localizedThemes;

  const BookOverview({
    this.purpose,
    this.author,
    this.date,
    this.setting,
    this.overview,
    this.localizedThemes = const {},
  });

  String? localizedSummary(String langCode) {
    final lower = langCode.toLowerCase();
    for (final k in ['am', 'om', 'ti', 'so']) {
      if (lower == k || lower.startsWith(k)) {
        final v = localizedThemes[k];
        if (v != null && v.isNotEmpty) return v;
      }
    }
    return null;
  }

  bool get hasAny =>
      (purpose?.isNotEmpty ?? false) ||
      (author?.isNotEmpty ?? false) ||
      (date?.isNotEmpty ?? false) ||
      (setting?.isNotEmpty ?? false) ||
      (overview?.isNotEmpty ?? false) ||
      localizedThemes.isNotEmpty;
}

class VerseExplanation {
  final String text;
  final String source;
  final String? matthewHenryText;
  final String? classicText;
  final String? reformationText;
  final String? reformationSource;
  final String? exegeticalText;
  final String? exegeticalSource;
  final String? chapterIntro;
  final BookOverview? bookOverview;
  final Map<String, String> localizedNotes;

  const VerseExplanation({
    required this.text,
    required this.source,
    this.matthewHenryText,
    this.classicText,
    this.reformationText,
    this.reformationSource,
    this.exegeticalText,
    this.exegeticalSource,
    this.chapterIntro,
    this.bookOverview,
    this.localizedNotes = const {},
  });

  String? localizedFor(String langCode) {
    final lower = langCode.toLowerCase();
    for (final k in ['am', 'om', 'ti', 'so']) {
      if (lower == k || lower.startsWith(k)) {
        final v = localizedNotes[k];
        if (v != null && v.isNotEmpty) return v;
      }
    }
    return null;
  }
}

class FatherQuote {
  final String author;
  final int year;
  final String work;
  final String quote;
  final String? rangeLabel;

  const FatherQuote({
    required this.author,
    required this.year,
    required this.work,
    required this.quote,
    this.rangeLabel,
  });

  String get yearLabel => year < 0 ? '${-year} BC' : 'AD $year';
}

/// Loads compressed canonical verse explanations and Church Fathers quotes lazily
/// in a background isolate so app startup remains zero-jank.
class VerseStudyService {
  VerseStudyService._();
  static final VerseStudyService instance = VerseStudyService._();

  Map<String, BookOverview>? _bookIntros;
  Map<String, String>? _chapterIntros;
  Map<String, Map<String, String>>? _explanations;
  Map<String, Map<String, String>>? _keyNotes;
  Map<String, Map<String, String>>? _lexiconL10n;
  Map<String, List<FatherQuote>>? _fathers;
  Map<String, List<(String, String)>>? _verseStrongs;
  Future<String?>? _nasvCommentaryIdFuture;
  final Map<String, Map<int, String>> _nasvChapterCommentaryCache = {};
  Future<void>? _loadingExp;
  Future<void>? _loadingFathers;
  Future<void>? _loadingStrongs;

  Future<void> _ensureExplanationsLoaded() {
    if (_explanations != null) return Future.value();
    return _loadingExp ??= _loadExplanations().catchError((Object e, StackTrace st) {
      _loadingExp = null;
      Error.throwWithStackTrace(e, st);
    });
  }

  Future<void> _ensureFathersLoaded() {
    if (_fathers != null) return Future.value();
    return _loadingFathers ??= _loadFathers().catchError((Object e, StackTrace st) {
      _loadingFathers = null;
      Error.throwWithStackTrace(e, st);
    });
  }

  Future<void> _ensureStrongsLoaded() {
    if (_verseStrongs != null) return Future.value();
    return _loadingStrongs ??= _loadStrongsIndex().catchError((Object e, StackTrace st) {
      _loadingStrongs = null;
      Error.throwWithStackTrace(e, st);
    });
  }

  Future<void> _loadStrongsIndex() async {
    await StrongsService.instance.ensureLoaded();
    final data = await rootBundle.load('assets/study/verse_strongs.json.gz');
    final bytes = Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    _verseStrongs = await compute(_decodeStrongsIndex, bytes);
  }

  static Map<String, List<(String, String)>> _decodeStrongsIndex(
    Uint8List gzBytes,
  ) {
    final raw = utf8.decode(gzip.decode(gzBytes));
    final root = (jsonDecode(raw) as Map).cast<String, dynamic>();
    final out = <String, List<(String, String)>>{};
    root.forEach((key, value) {
      if (value is List) {
        final pairs = <(String, String)>[];
        for (final pair in value) {
          if (pair is List && pair.length >= 2) {
            pairs.add((pair[0].toString(), pair[1].toString()));
          }
        }
        if (pairs.isNotEmpty) {
          out[key] = pairs;
        }
      }
    });
    return out;
  }

  Future<void> _loadExplanations() async {
    final data = await rootBundle.load('assets/study/verse_explanations.json.gz');
    final bytes = Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final decoded = await compute(_decodeExplanations, bytes);
    _bookIntros = decoded.books;
    _chapterIntros = decoded.intros;
    _explanations = decoded.verses;
    _keyNotes = decoded.keyNotes;
    _lexiconL10n = decoded.lexiconL10n;
  }

  Future<void> _loadFathers() async {
    final data = await rootBundle.load('assets/study/church_fathers.json.gz');
    final bytes = Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    _fathers = await compute(_decodeFathers, bytes);
  }

  static ({
    Map<String, BookOverview> books,
    Map<String, String> intros,
    Map<String, Map<String, String>> verses,
    Map<String, Map<String, String>> keyNotes,
    Map<String, Map<String, String>> lexiconL10n,
  }) _decodeExplanations(Uint8List gzBytes) {
    final raw = utf8.decode(gzip.decode(gzBytes));
    final root = (jsonDecode(raw) as Map).cast<String, dynamic>();

    final books = <String, BookOverview>{};
    final rawB = (root['b'] as Map?) ?? const {};
    rawB.forEach((k, v) {
      if (v is Map) {
        final themes = <String, String>{};
        for (final lc in ['am', 'om', 'ti', 'so']) {
          final val = v[lc]?.toString();
          if (val != null && val.isNotEmpty) themes[lc] = val;
        }
        books[k.toString()] = BookOverview(
          purpose: v['p']?.toString(),
          author: v['a']?.toString(),
          date: v['d']?.toString(),
          setting: v['st']?.toString(),
          overview: v['o']?.toString(),
          localizedThemes: themes,
        );
      }
    });

    final intros = <String, String>{};
    final rawCh = (root['ch'] as Map?) ?? const {};
    rawCh.forEach((k, v) {
      intros[k.toString()] = v.toString();
    });

    Map<String, Map<String, String>> decodeNested(String key) {
      final out = <String, Map<String, String>>{};
      final rawMap = (root[key] as Map?) ?? const {};
      rawMap.forEach((k, v) {
        if (v is Map) {
          out[k.toString()] = v.map(
            (mk, mv) => MapEntry(mk.toString(), mv.toString()),
          );
        }
      });
      return out;
    }

    return (
      books: books,
      intros: intros,
      verses: decodeNested('v'),
      keyNotes: decodeNested('kv'),
      lexiconL10n: decodeNested('lx'),
    );
  }

  static Map<String, List<FatherQuote>> _decodeFathers(Uint8List gzBytes) {
    final raw = utf8.decode(gzip.decode(gzBytes));
    final root = (jsonDecode(raw) as Map).cast<String, dynamic>();
    final out = <String, List<FatherQuote>>{};

    root.forEach((key, value) {
      if (value is List) {
        final list = <FatherQuote>[];
        for (final entry in value) {
          if (entry is Map) {
            list.add(
              FatherQuote(
                author: (entry['a'] ?? 'Early Church Father').toString(),
                year: (entry['y'] as num?)?.toInt() ?? 400,
                work: (entry['w'] ?? 'Historical Commentary').toString(),
                quote: (entry['q'] ?? '').toString(),
                rangeLabel: entry['r']?.toString(),
              ),
            );
          }
        }
        if (list.isNotEmpty) {
          out[key] = list;
        }
      }
    });

    return out;
  }

  String? localizedLexiconMeaning(String strongsId, String langCode) {
    final entry = _lexiconL10n?[strongsId];
    if (entry == null) return null;
    final lower = langCode.toLowerCase();
    for (final k in ['am', 'om', 'ti', 'so']) {
      if (lower == k || lower.startsWith(k)) {
        final v = entry[k];
        if (v != null && v.isNotEmpty) return v;
      }
    }
    return null;
  }

  Future<VerseExplanation?> getExplanation(
    String bookId,
    int chapter,
    int verse,
    {String? translationId}
  ) async {
    await _ensureExplanationsLoaded();
    final chKey = '$bookId.$chapter';
    final vKey = '$bookId.$chapter.$verse';
    final bookOverview = _bookIntros?[bookId];
    final intro = _chapterIntros?[chKey];
    final entry = _explanations?[vKey];
    final kNotes = _keyNotes?[vKey] ?? const {};

    if (entry == null && intro == null && bookOverview == null && kNotes.isEmpty) {
      final online = await _getOnlineFallbackExplanation(
        bookId,
        chapter,
        verse,
        translationId: translationId,
      );
      return online;
    }
    if (entry == null) {
      return VerseExplanation(
        text: intro ?? bookOverview?.overview ?? bookOverview?.purpose ?? '',
        source: intro != null ? 'Chapter Overview' : 'Book Overview',
        chapterIntro: intro,
        bookOverview: bookOverview,
        localizedNotes: kNotes,
      );
    }

    return VerseExplanation(
      text: entry['t'] ?? '',
      source: entry['s'] ?? 'Study Commentary',
      matthewHenryText: entry['mh'],
      classicText: entry['j'],
      reformationText: entry['rf'],
      reformationSource: entry['rfs'],
      exegeticalText: entry['kd'],
      exegeticalSource: entry['kds'],
      chapterIntro: intro,
      bookOverview: bookOverview,
      localizedNotes: kNotes,
    );
  }

  Future<VerseExplanation?> _getOnlineFallbackExplanation(
    String bookId,
    int chapter,
    int verse, {
    String? translationId,
  }) async {
    if ((translationId ?? '').toLowerCase() != 'nasv') return null;
    try {
      final commentaryId = await _resolveNasvCommentaryId();
      if (commentaryId == null || commentaryId.isEmpty) return null;
      final byVerse = await _loadNasvCommentaryChapter(
        commentaryId: commentaryId,
        bookId: bookId,
        chapter: chapter,
      );
      final raw = byVerse[verse];
      if (raw == null || raw.trim().isEmpty) return null;
      final cleaned = _stripCommentaryHtml(raw);
      if (cleaned.isEmpty) return null;
      return VerseExplanation(
        text: cleaned,
        source: 'Online Commentary',
      );
    } catch (_) {
      return null;
    }
  }

  Future<String?> _resolveNasvCommentaryId() async {
    final inFlight = _nasvCommentaryIdFuture;
    if (inFlight != null) return inFlight;
    final future = _fetchPreferredCommentaryId();
    _nasvCommentaryIdFuture = future;
    return future;
  }

  Future<String?> _fetchPreferredCommentaryId() async {
    final uri = Uri.parse('https://bible.helloao.org/api/available_commentaries.json');
    final res = await http.get(uri).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return 'adam-clarke';
    final body = jsonDecode(res.body);
    if (body is! Map || body['commentaries'] is! List) return 'adam-clarke';
    final list = (body['commentaries'] as List).whereType<Map>();
    for (final item in list) {
      final lang = item['language']?.toString().toLowerCase() ?? '';
      final id = item['id']?.toString();
      if (id == null || id.isEmpty) continue;
      if (lang == 'eng') {
        if (id == 'adam-clarke') return id;
      }
    }
    for (final item in list) {
      final id = item['id']?.toString();
      if (id != null && id.isNotEmpty) return id;
    }
    return 'adam-clarke';
  }

  Future<Map<int, String>> _loadNasvCommentaryChapter({
    required String commentaryId,
    required String bookId,
    required int chapter,
  }) async {
    final cacheKey = '$commentaryId|$bookId|$chapter';
    final cached = _nasvChapterCommentaryCache[cacheKey];
    if (cached != null) return cached;

    final uri = Uri.parse(
      'https://bible.helloao.org/api/c/$commentaryId/$bookId/$chapter.simple.json',
    );
    final res = await http.get(uri).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return const {};
    final body = jsonDecode(res.body);
    if (body is! Map || body['chapter'] is! Map) return const {};
    final chapterObj = body['chapter'] as Map;
    final content = chapterObj['content'];
    if (content is! List) return const {};

    final parsed = <int, String>{};
    for (final row in content) {
      if (row is! Map) continue;
      final num = (row['number'] as num?)?.toInt();
      final text = row['text']?.toString();
      if (num == null || text == null || text.trim().isEmpty) continue;
      parsed[num] = text;
    }
    _nasvChapterCommentaryCache[cacheKey] = parsed;
    return parsed;
  }

  String _stripCommentaryHtml(String input) {
    final noTags = input
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return noTags;
  }

  Future<List<FatherQuote>> getChurchFathers(
    String bookId,
    int chapter,
    int verse,
  ) async {
    await _ensureFathersLoaded();
    return _fathers?['$bookId.$chapter.$verse'] ?? const [];
  }

  Future<List<VerseWordStudy>> getWordDictionary(
    String bookId,
    int chapter,
    int verse,
  ) async {
    await _ensureStrongsLoaded();
    final pairs = _verseStrongs?['$bookId.$chapter.$verse'] ?? const [];
    final out = <VerseWordStudy>[];
    for (final (gloss, sid) in pairs) {
      final entry = StrongsService.instance.byId(sid);
      if (entry != null) {
        out.add(VerseWordStudy(gloss: gloss, entry: entry));
      }
    }
    return out;
  }
}
