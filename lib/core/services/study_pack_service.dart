import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'play_asset_pack_service.dart';

class StudyPackNotInstalledException implements Exception {
  @override
  String toString() => 'Study content pack is not installed';
}

/// Optional offline study content (explanations, fathers, Strong's, cross-refs).
/// Kept out of the base APK so first install stays small; user downloads on demand.
class StudyPackService extends ChangeNotifier {
  StudyPackService._();
  static final StudyPackService instance = StudyPackService._();

  static const packName = 'pack_study';
  static const _prefsKey = 'study_pack_installed_v1';
  static const _httpBase =
      'https://raw.githubusercontent.com/wadanegassa/bible/main/assets/study';

  static const files = <String>[
    'verse_explanations.json.gz',
    'church_fathers.json.gz',
    'cross_references.json.gz',
    'strongs_dictionary.json.gz',
    'verse_strongs.json.gz',
    'church_doctrine_history.json.gz',
  ];

  /// Approximate download size shown in UI (~31 MB).
  static const approximateBytes = 32300000;

  bool _ready = false;
  bool _installed = false;
  bool _installing = false;
  double? _progress;
  String? _error;

  bool get isReady => _ready;
  bool get isInstalled => _installed;
  bool get isInstalling => _installing;
  double? get progress => _progress;
  String? get error => _error;

  String get sizeLabel {
    final mb = approximateBytes / (1024 * 1024);
    return '~${mb.toStringAsFixed(0)} MB';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final flagged = prefs.getBool(_prefsKey) ?? false;
    final dir = await _studyDir();
    final complete = await _allFilesPresent(dir);
    _installed = flagged && complete;
    if (flagged && !complete) {
      await prefs.setBool(_prefsKey, false);
      _installed = false;
    }
    // Local flutter test / repo debug: use on-disk assets/study without packaging.
    if (!_installed && await _hasLocalDevAssets()) {
      _installed = true;
    }
    _ready = true;
    notifyListeners();
  }

  Future<Uint8List> loadBytes(String fileName) async {
    if (!files.contains(fileName)) {
      throw ArgumentError('Unknown study asset: $fileName');
    }
    final dir = await _studyDir();
    final file = File(p.join(dir.path, fileName));
    if (await file.exists()) {
      return file.readAsBytes();
    }
    final local = File(p.join('assets/study', fileName));
    if (!kReleaseMode && await local.exists()) {
      return local.readAsBytes();
    }
    throw StudyPackNotInstalledException();
  }

  Future<bool> install({void Function(double progress)? onProgress}) async {
    if (_installing) return false;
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
          // First file triggers the on-demand pack fetch; remaining resolve locally.
          for (var i = 0; i < files.length; i++) {
            final name = files[i];
            final bytes = await PlayAssetPackService.instance.loadAssetBytes(
              packName,
              'study/$name',
              onProgress: (p) {
                // Map pack download progress into the first ~70% of the bar.
                report(p * 0.7);
              },
            );
            await File(p.join(dir.path, name)).writeAsBytes(bytes, flush: true);
            report(0.7 + ((i + 1) / files.length) * 0.3);
          }
          usedPlay = true;
        } on PackDownloadException {
          // Fall through to HTTP mirror for debug / non-Play builds.
          usedPlay = false;
        }
      }

      if (!usedPlay) {
        for (var i = 0; i < files.length; i++) {
          final name = files[i];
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
          report((i + 1) / files.length);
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

  /// Test/debug helper: copy study files from the local repo `assets/study/`.
  Future<bool> installFromLocalAssetsFolder({String folder = 'assets/study'}) async {
    try {
      final dir = await _studyDir();
      if (!await dir.exists()) await dir.create(recursive: true);
      for (final name in files) {
        final src = File(p.join(folder, name));
        if (!await src.exists()) {
          throw StateError('Missing local study file: ${src.path}');
        }
        await File(p.join(dir.path, name))
            .writeAsBytes(await src.readAsBytes(), flush: true);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsKey, true);
      _installed = true;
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
      await dir.delete(recursive: true);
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
    return Directory(p.join(docs.path, 'study_pack'));
  }

  Future<bool> _allFilesPresent(Directory dir) async {
    if (!await dir.exists()) return false;
    for (final name in files) {
      final f = File(p.join(dir.path, name));
      if (!await f.exists()) return false;
      if (await f.length() < 64) return false;
    }
    return true;
  }

  Future<bool> _hasLocalDevAssets() async {
    if (kReleaseMode) return false;
    for (final name in files) {
      final f = File(p.join('assets/study', name));
      if (!await f.exists()) return false;
    }
    return true;
  }
}
