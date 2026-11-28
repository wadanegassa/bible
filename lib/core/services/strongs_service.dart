import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class StrongsEntry {
  final String id;
  final String lang; // 'hebrew' or 'greek'
  final String lemma;
  final String translit;
  final String pron;
  final String derivation;
  final String definition;
  final String kjvUsage;

  const StrongsEntry({
    required this.id,
    required this.lang,
    required this.lemma,
    required this.translit,
    required this.pron,
    required this.derivation,
    required this.definition,
    required this.kjvUsage,
  });

  bool get isHebrew => lang == 'hebrew';

  factory StrongsEntry.fromJson(Map<String, dynamic> json) {
    return StrongsEntry(
      id: json['id'] as String? ?? '',
      lang: json['lang'] as String? ?? 'hebrew',
      lemma: json['lemma'] as String? ?? '',
      translit: json['translit'] as String? ?? '',
      pron: json['pron'] as String? ?? '',
      derivation: json['derivation'] as String? ?? '',
      definition: json['def'] as String? ?? '',
      kjvUsage: json['kjv'] as String? ?? '',
    );
  }
}

class StrongsService {
  StrongsService._();
  static final StrongsService instance = StrongsService._();

  List<StrongsEntry>? _entries;
  Map<String, StrongsEntry>? _byId;
  Future<void>? _loading;

  Future<void> ensureLoaded() {
    if (_entries != null) return Future.value();
    return _loading ??= _loadInternal().catchError((Object e, StackTrace st) {
      _loading = null;
      Error.throwWithStackTrace(e, st);
    });
  }

  Future<void> _loadInternal() async {
    final data = await rootBundle.load('assets/study/strongs_dictionary.json.gz');
    final bytes = Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final entries = await compute(_decodeEntries, bytes);
    _entries = entries;
    _byId = {for (final e in entries) e.id.toUpperCase(): e};
  }

  static List<StrongsEntry> _decodeEntries(Uint8List gzBytes) {
    final raw = utf8.decode(gzip.decode(gzBytes));
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map>()
        .map((m) => StrongsEntry.fromJson(m.cast<String, dynamic>()))
        .toList();
  }

  StrongsEntry? byId(String id) => _byId?[id.toUpperCase()];

  Future<List<StrongsEntry>> search({
    String query = '',
    String? languageFilter, // null = all, 'hebrew', 'greek'
    int limit = 120,
  }) async {
    await ensureLoaded();
    final all = _entries!;
    final q = query.trim().toLowerCase();

    final out = <StrongsEntry>[];
    for (final entry in all) {
      if (languageFilter != null && entry.lang != languageFilter) continue;
      if (q.isEmpty) {
        out.add(entry);
      } else {
        final idMatch = entry.id.toLowerCase() == q ||
            entry.id.toLowerCase().contains(q);
        final textMatch = entry.translit.toLowerCase().contains(q) ||
            entry.lemma.toLowerCase().contains(q) ||
            entry.definition.toLowerCase().contains(q) ||
            entry.kjvUsage.toLowerCase().contains(q);
        if (idMatch || textMatch) {
          out.add(entry);
        }
      }
      if (out.length >= limit) break;
    }

    if (q.isNotEmpty) {
      out.sort((a, b) {
        final aExact = a.id.toLowerCase() == q || a.translit.toLowerCase() == q;
        final bExact = b.id.toLowerCase() == q || b.translit.toLowerCase() == q;
        if (aExact != bExact) return aExact ? -1 : 1;
        return 0;
      });
    }
    return out;
  }
}
