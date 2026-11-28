import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class CrossRefTarget {
  final String raw;
  final String bookId;
  final int startChapter;
  final int startVerse;
  final int endChapter;
  final int endVerse;

  const CrossRefTarget({
    required this.raw,
    required this.bookId,
    required this.startChapter,
    required this.startVerse,
    required this.endChapter,
    required this.endVerse,
  });

  bool get isRange =>
      startChapter != endChapter || startVerse != endVerse;

  String formatted(String bookName) {
    if (startChapter == endChapter && startVerse == endVerse) {
      return '$bookName $startChapter:$startVerse';
    }
    if (startChapter == endChapter) {
      return '$bookName $startChapter:$startVerse-$endVerse';
    }
    return '$bookName $startChapter:$startVerse-$endChapter:$endVerse';
  }

  static CrossRefTarget? parse(String raw) {
    if (raw.isEmpty) return null;
    if (!raw.contains('-')) {
      final parts = raw.split('.');
      if (parts.length != 3) return null;
      final c = int.tryParse(parts[1]);
      final v = int.tryParse(parts[2]);
      if (c == null || v == null) return null;
      return CrossRefTarget(
        raw: raw,
        bookId: parts[0],
        startChapter: c,
        startVerse: v,
        endChapter: c,
        endVerse: v,
      );
    }

    final halves = raw.split('-');
    final startParts = halves[0].split('.');
    if (startParts.length != 3) return null;
    final bookId = startParts[0];
    final sc = int.tryParse(startParts[1]);
    final sv = int.tryParse(startParts[2]);
    if (sc == null || sv == null) return null;

    final endParts = halves[1].split('.');
    int ec = sc;
    int ev = sv;
    if (endParts.length == 1) {
      ev = int.tryParse(endParts[0]) ?? sv;
    } else if (endParts.length == 2) {
      ec = int.tryParse(endParts[0]) ?? sc;
      ev = int.tryParse(endParts[1]) ?? sv;
    } else if (endParts.length == 3) {
      ec = int.tryParse(endParts[1]) ?? sc;
      ev = int.tryParse(endParts[2]) ?? sv;
    }

    return CrossRefTarget(
      raw: raw,
      bookId: bookId,
      startChapter: sc,
      startVerse: sv,
      endChapter: ec,
      endVerse: ev,
    );
  }
}

class CrossRefResult {
  final List<CrossRefTarget> targets;
  final bool isChapterContext;

  const CrossRefResult({
    required this.targets,
    required this.isChapterContext,
  });
}

class CrossReferenceService {
  CrossReferenceService._();
  static final CrossReferenceService instance = CrossReferenceService._();

  Map<String, List<String>>? _cache;
  Future<void>? _loading;

  Future<void> ensureLoaded() {
    if (_cache != null) return Future.value();
    return _loading ??= _loadInternal().catchError((Object e, StackTrace st) {
      _loading = null;
      Error.throwWithStackTrace(e, st);
    });
  }

  Future<void> _loadInternal() async {
    final data = await rootBundle.load('assets/study/cross_references.json.gz');
    final bytes = Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    _cache = await compute(_decodeMap, bytes);
  }

  static Map<String, List<String>> _decodeMap(Uint8List gzBytes) {
    final raw = utf8.decode(gzip.decode(gzBytes));
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (k, v) => MapEntry(k, (v as List).map((e) => e.toString()).toList()),
    );
  }

  bool hasDirectRefs(String bookId, int chapter, int verse) {
    final map = _cache;
    if (map == null) return false;
    return map.containsKey('$bookId.$chapter.$verse');
  }

  Future<CrossRefResult> getForVerse(
    String bookId,
    int chapter,
    int verse,
  ) async {
    await ensureLoaded();
    final map = _cache!;
    final key = '$bookId.$chapter.$verse';
    final direct = map[key];
    if (direct != null && direct.isNotEmpty) {
      return CrossRefResult(
        targets: direct.map(CrossRefTarget.parse).whereType<CrossRefTarget>().toList(),
        isChapterContext: false,
      );
    }

    // Fallback for ~3.5% of verses without direct TSK edges: verified references
    // from the nearest verses in the same chapter so no verse is left without context.
    final prefix = '$bookId.$chapter.';
    final chapterMatches = <(int distance, String ref)>[];
    for (final entry in map.entries) {
      if (!entry.key.startsWith(prefix)) continue;
      final vNum = int.tryParse(entry.key.substring(prefix.length)) ?? 0;
      final dist = (vNum - verse).abs();
      for (final ref in entry.value.take(3)) {
        chapterMatches.add((dist, ref));
      }
    }
    chapterMatches.sort((a, b) => a.$1.compareTo(b.$1));
    final seen = <String>{};
    final fallbackTargets = <CrossRefTarget>[];
    for (final item in chapterMatches) {
      if (seen.add(item.$2)) {
        final parsed = CrossRefTarget.parse(item.$2);
        if (parsed != null) fallbackTargets.add(parsed);
        if (fallbackTargets.length >= 10) break;
      }
    }

    return CrossRefResult(
      targets: fallbackTargets,
      isChapterContext: true,
    );
  }
}
