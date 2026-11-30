import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data_protection_service.dart';
import 'play_asset_pack_service.dart';

class StudyPackNotInstalledException implements Exception {
  @override
  String toString() => 'Study content pack is not installed';
}

/// Study content loader.
///
/// **Bundled with the app:** cross-references only.
/// **Optional download:** explanations, Church Fathers, Strong's, church history.
class StudyPackService extends ChangeNotifier {
  StudyPackService._();
  static final StudyPackService instance = StudyPackService._();

  static const packName = 'pack_study';
  static const _prefsKey = 'study_pack_installed_v1';
  static const _assetPrefix = 'assets/study';
  static const _httpBase =
      'https://raw.githubusercontent.com/wadanegassa/bible/main/assets/study';

  /// Ships inside the base app install.
  static const bundledFiles = <String>[
    'cross_references.json.gz',
    'church_doctrine_history.json.gz',
  ];

  /// Downloaded once by the user, then offline.
  static const downloadableFiles = <String>[
    'verse_explanations.json.gz',
    'church_fathers.json.gz',
    'strongs_dictionary.json.gz',
    'verse_strongs.json.gz',
  ];

  static const files = <String>[
    ...bundledFiles,
    ...downloadableFiles,
  ];

  /// Approximate optional download size (~30 MB).
  static const approximateBytes = 30900000;

  bool _ready = false;
  bool _crossRefsReady = false;
  bool _churchHistoryReady = false;
  bool _installed = false;
  bool _installing = false;
  double? _progress;
  String? _error;

  bool get isReady => _ready;
  /// Cross-references available from the base app (no extra download).
  bool get hasCrossReferences => _crossRefsReady;
  /// Church history / doctrine available from the base app (no extra download).
  bool get hasChurchHistory => _churchHistoryReady;
  /// Optional study pack (explanations, fathers, Strong's).
  bool get isInstalled => _installed;
  bool get isInstalling => _installing;
  double? get progress => _progress;
  String? get error => _error;

  String get sizeLabel {
    final mb = approximateBytes / (1024 * 1024);
    return '~${mb.toStringAsFixed(0)} MB';
  }

  Future<void> init() async {
    _crossRefsReady = await _assetExists('cross_references.json.gz');
    _churchHistoryReady = await _assetExists('church_doctrine_history.json.gz');

    final prefs = await SharedPreferences.getInstance();
    final flagged = prefs.getBool(_prefsKey) ?? false;
    var complete = false;
    try {
      final dir = await _studyDir();
      complete = await _allDownloadablePresent(dir);
    } catch (e) {
      // Tests / hosts without path_provider — fall back to local assets below.
      debugPrint('StudyPackService.init study dir unavailable: $e');
      complete = false;
    }
    _installed = flagged && complete;
    if (flagged && !complete) {
      await prefs.setBool(_prefsKey, false);
      _installed = false;
    }

    // Debug/test: treat local repo assets as installed when running from source.
    if (!_installed && await _hasLocalDevDownloadables()) {
      _installed = true;
    }

    _ready = true;
    notifyListeners();
  }

  Future<Uint8List> loadBytes(String fileName) async {
    if (!files.contains(fileName)) {
      throw ArgumentError('Unknown study asset: $fileName');
    }

    final isBundled = bundledFiles.contains(fileName);

    // Bundled cross-refs: Flutter assets first.
    if (isBundled) {
      try {
        final data = await rootBundle.load('$_assetPrefix/$fileName');
        return data.buffer.asUint8List();
      } catch (_) {
        // Fall through to on-disk / Play / dev copies.
      }
    }

    // On-device copy (after optional download or Play pack extract).
    try {
      final dir = await _studyDir();
      final file = File(p.join(dir.path, fileName));
      if (await file.exists()) {
        return file.readAsBytes();
      }
    } catch (_) {
      // path_provider unavailable in some tests — fall through.
    }

    // Debug/test: raw repo folder.
    final local = File(p.join('assets/study', fileName));
    if (!kReleaseMode && await local.exists()) {
      return local.readAsBytes();
    }

    throw StudyPackNotInstalledException();
  }

  Future<bool> install({void Function(double progress)? onProgress}) async {
    if (_installing) return false;
    if (_installed) {
      onProgress?.call(1);
      return true;
    }

    _installing = true;
    _progress = 0;
    _error = null;
    notifyListeners();

    void report(double value) {
      _progress = value.clamp(0.0, 1.0);
      onProgress?.call(_progress!);
      notifyListeners();
    }

    try {
      final dir = await _studyDir();
      if (!await dir.exists()) await dir.create(recursive: true);

      var usedPlay = false;
      if (!kIsWeb && Platform.isAndroid) {
        try {
          for (var i = 0; i < downloadableFiles.length; i++) {
            final name = downloadableFiles[i];
            final bytes = await PlayAssetPackService.instance.loadAssetBytes(
              packName,
              'study/$name',
              onProgress: (p) => report(p * 0.7),
            );
            await File(p.join(dir.path, name)).writeAsBytes(bytes, flush: true);
            report(0.7 + ((i + 1) / downloadableFiles.length) * 0.3);
          }
          usedPlay = true;
        } on PackDownloadException {
          usedPlay = false;
        }
      }

      if (!usedPlay) {
        for (var i = 0; i < downloadableFiles.length; i++) {
          final name = downloadableFiles[i];
          final uri = Uri.parse('$_httpBase/$name');
          final res = await http.get(uri).timeout(const Duration(seconds: 90));
          if (res.statusCode != 200) {
            throw PackDownloadException(
              PackErrorKind.unknown,
              'Failed to download $name (${res.statusCode})',
            );
          }
          await File(p.join(dir.path, name))
              .writeAsBytes(res.bodyBytes, flush: true);
          report((i + 1) / downloadableFiles.length);
        }
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsKey, true);
      _installed = true;
      _progress = 1;
      _installing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _installing = false;
      _progress = null;
      notifyListeners();
      return false;
    }
  }

  Future<bool> installFromLocalAssetsFolder({String folder = 'assets/study'}) async {
    try {
      for (final name in downloadableFiles) {
        final src = File(p.join(folder, name));
        if (!await src.exists()) {
          throw StateError('Missing local study file: ${src.path}');
        }
      }

      // Prefer copying into app documents when the platform path plugin works.
      try {
        final dir = await _studyDir();
        if (!await dir.exists()) await dir.create(recursive: true);
        for (final name in downloadableFiles) {
          final src = File(p.join(folder, name));
          await File(p.join(dir.path, name))
              .writeAsBytes(await src.readAsBytes(), flush: true);
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_prefsKey, true);
      } catch (e) {
        // Widget tests: keep reading from the repo folder via loadBytes fallback.
        debugPrint('StudyPackService.installFromLocalAssetsFolder copy skipped: $e');
      }

      _installed = true;
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> uninstall() async {
    final dir = await _studyDir();
    if (await dir.exists()) {
      // Keep bundled cross-refs asset; only wipe downloaded files.
      for (final name in downloadableFiles) {
        final f = File(p.join(dir.path, name));
        if (await f.exists()) await f.delete();
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey, false);
    await PlayAssetPackService.instance.removePack(packName);
    _installed = false;
    _progress = null;
    _error = null;
    notifyListeners();
  }

  Future<Directory> _studyDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'study_pack'));
    if (!await dir.exists()) await dir.create(recursive: true);
    await DataProtectionService.excludePath(dir.path);
    return dir;
  }

  Future<bool> _allDownloadablePresent(Directory dir) async {
    if (!await dir.exists()) return false;
    for (final name in downloadableFiles) {
      final f = File(p.join(dir.path, name));
      if (!await f.exists()) return false;
      if (await f.length() < 64) return false;
    }
    return true;
  }

  Future<bool> _assetExists(String fileName) async {
    try {
      await rootBundle.load('$_assetPrefix/$fileName');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _hasLocalDevDownloadables() async {
    if (kReleaseMode) return false;
    for (final name in downloadableFiles) {
      final f = File(p.join('assets/study', name));
      if (!await f.exists()) return false;
    }
    return true;
  }
}
