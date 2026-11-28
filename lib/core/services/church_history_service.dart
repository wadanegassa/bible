import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class ChurchTradition {
  final String id;
  final String group; // 'protestant' | 'educational'
  final String badge;
  final String name;
  final String ethiopianName;
  final String founded;
  final List<String> keyFigures;
  final String canon;
  final String overview;
  final String ethiopianHistory;
  final List<String> scriptureAnchors;
  final String salvationDoctrine;
  final String trinityChristology;
  final List<String> coreDoctrines;
  final String ordinances;
  final String worshipAndPractice;
  final String protestantComparison;

  const ChurchTradition({
    required this.id,
    required this.group,
    required this.badge,
    required this.name,
    required this.ethiopianName,
    required this.founded,
    required this.keyFigures,
    required this.canon,
    required this.overview,
    required this.ethiopianHistory,
    required this.scriptureAnchors,
    required this.salvationDoctrine,
    required this.trinityChristology,
    required this.coreDoctrines,
    required this.ordinances,
    required this.worshipAndPractice,
    required this.protestantComparison,
  });

  bool get isProtestant => group == 'protestant';

  factory ChurchTradition.fromJson(Map<String, dynamic> json) {
    return ChurchTradition(
      id: (json['id'] ?? '').toString(),
      group: (json['group'] ?? 'educational').toString(),
      badge: (json['badge'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      ethiopianName: (json['ethiopianName'] ?? '').toString(),
      founded: (json['founded'] ?? '').toString(),
      keyFigures: ((json['keyFigures'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      canon: (json['canon'] ?? '').toString(),
      overview: (json['overview'] ?? '').toString(),
      ethiopianHistory: (json['ethiopianHistory'] ?? '').toString(),
      scriptureAnchors: ((json['scriptureAnchors'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      salvationDoctrine: (json['salvationDoctrine'] ?? '').toString(),
      trinityChristology: (json['trinityChristology'] ?? '').toString(),
      coreDoctrines: ((json['coreDoctrines'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      ordinances: (json['ordinances'] ?? '').toString(),
      worshipAndPractice: (json['worshipAndPractice'] ?? '').toString(),
      protestantComparison: (json['protestantComparison'] ?? '').toString(),
    );
  }
}

class CreedOrPillar {
  final String id;
  final String category;
  final String title;
  final String scriptureRefs;
  final String body;

  const CreedOrPillar({
    required this.id,
    required this.category,
    required this.title,
    required this.scriptureRefs,
    required this.body,
  });

  factory CreedOrPillar.fromJson(Map<String, dynamic> json) {
    return CreedOrPillar(
      id: (json['id'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      scriptureRefs: (json['scriptureRefs'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
    );
  }
}

class DoctrineGlossaryTerm {
  final String term;
  final String refs;
  final String definition;

  const DoctrineGlossaryTerm({
    required this.term,
    required this.refs,
    required this.definition,
  });

  factory DoctrineGlossaryTerm.fromJson(Map<String, dynamic> json) {
    return DoctrineGlossaryTerm(
      term: (json['term'] ?? '').toString(),
      refs: (json['refs'] ?? '').toString(),
      definition: (json['definition'] ?? '').toString(),
    );
  }
}

class DoctrineComparisonRow {
  final String topic;
  final String protestant;
  final String eotc;
  final String catholic;
  final String sda;
  final String oneness;

  const DoctrineComparisonRow({
    required this.topic,
    required this.protestant,
    required this.eotc,
    required this.catholic,
    required this.sda,
    required this.oneness,
  });

  factory DoctrineComparisonRow.fromJson(Map<String, dynamic> json) {
    return DoctrineComparisonRow(
      topic: (json['topic'] ?? '').toString(),
      protestant: (json['protestant'] ?? '').toString(),
      eotc: (json['eotc'] ?? '').toString(),
      catholic: (json['catholic'] ?? '').toString(),
      sda: (json['sda'] ?? '').toString(),
      oneness: (json['oneness'] ?? '').toString(),
    );
  }
}

class ChurchDoctrineData {
  final String perspective;
  final String summary;
  final List<String> sources;
  final List<ChurchTradition> traditions;
  final List<CreedOrPillar> creedsAndPillars;
  final List<DoctrineGlossaryTerm> glossary;
  final List<DoctrineComparisonRow> matrix;

  const ChurchDoctrineData({
    required this.perspective,
    required this.summary,
    required this.sources,
    required this.traditions,
    required this.creedsAndPillars,
    required this.glossary,
    required this.matrix,
  });

  List<ChurchTradition> get protestantTraditions =>
      traditions.where((t) => t.isProtestant).toList();

  List<ChurchTradition> get educationalTraditions =>
      traditions.where((t) => !t.isProtestant).toList();
}

class ChurchHistoryService {
  ChurchHistoryService._();
  static final ChurchHistoryService instance = ChurchHistoryService._();

  Map<String, ChurchDoctrineData>? _byLocale;
  Future<Map<String, ChurchDoctrineData>>? _loading;

  /// Supported localized Church History editions (`en`, `am`, `om`, `ti`, `so`).
  static String normalizeLanguage(String langCode) {
    final lower = langCode.toLowerCase().trim();
    if (lower == 'am' || lower.startsWith('am')) return 'am';
    if (lower == 'om' || lower.startsWith('om')) return 'om';
    if (lower == 'ti' || lower.startsWith('ti')) return 'ti';
    if (lower == 'so' || lower.startsWith('so')) return 'so';
    return 'en';
  }

  Future<ChurchDoctrineData> load() => loadForLanguage('en');

  Future<ChurchDoctrineData> loadForLanguage(String langCode) async {
    final map = await _loadAll();
    final key = normalizeLanguage(langCode);
    return map[key] ?? map['en']!;
  }

  Future<Map<String, ChurchDoctrineData>> _loadAll() {
    if (_byLocale != null) return Future.value(_byLocale!);
    return _loading ??= _loadInternal().catchError((Object e, StackTrace st) {
      _loading = null;
      Error.throwWithStackTrace(e, st);
    });
  }

  Future<Map<String, ChurchDoctrineData>> _loadInternal() async {
    final data =
        await rootBundle.load('assets/study/church_doctrine_history.json.gz');
    final bytes = Uint8List.fromList(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    _byLocale = await compute(_decodeAll, bytes);
    return _byLocale!;
  }

  static Map<String, ChurchDoctrineData> _decodeAll(Uint8List gzBytes) {
    final raw = utf8.decode(gzip.decode(gzBytes));
    final root = (jsonDecode(raw) as Map).cast<String, dynamic>();
    final locales = (root['locales'] as Map?)?.cast<String, dynamic>();
    if (locales != null && locales.isNotEmpty) {
      return {
        for (final entry in locales.entries)
          entry.key: _decodeLocale((entry.value as Map).cast<String, dynamic>()),
      };
    }
    return {'en': _decodeLocale(root)};
  }

  static ChurchDoctrineData _decodeLocale(Map<String, dynamic> body) {
    final meta = ((body['meta'] as Map?) ?? const {}).cast<String, dynamic>();
    final traditions = ((body['traditions'] as List?) ?? const [])
        .map((e) => ChurchTradition.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    final creeds = ((body['creedsAndPillars'] as List?) ?? const [])
        .map((e) => CreedOrPillar.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    final glossary = ((body['glossary'] as List?) ?? const [])
        .map((e) =>
            DoctrineGlossaryTerm.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    final matrix = ((body['comparisonMatrix'] as List?) ?? const [])
        .map((e) =>
            DoctrineComparisonRow.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    final sources = ((meta['sources'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();

    return ChurchDoctrineData(
      perspective: (meta['perspective'] ?? 'Evangelical Protestant Study Guide')
          .toString(),
      summary: (meta['summary'] ?? '').toString(),
      sources: sources,
      traditions: traditions,
      creedsAndPillars: creeds,
      glossary: glossary,
      matrix: matrix,
    );
  }
}
