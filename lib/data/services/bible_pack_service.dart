import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/data_protection_service.dart';
import '../../core/services/play_asset_pack_service.dart';
import '../local_db/database_helper.dart';
import '../models/bible_version_models.dart';

class BiblePackService {
  final DatabaseHelper _db = DatabaseHelper();
  static const String _verifiedPrefix = 'pack_verified_v9_';

  Future<BibleCatalog> loadCatalog() async {
    final installed = await _db.getInstalledTranslationIds();
    final raw = await rootBundle.loadString('assets/bible/catalog.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return BibleCatalog.fromJson(json, installedIds: installed);
  }

  /// Ensures the active startup default pack is ready immediately, returning
  /// remaining default IDs so they can be verified after the first frame.
  Future<List<String>> ensurePrimaryInstalled(
    BibleCatalog catalog, {
    String? preferredId,
  }) async {
    final ids = List<String>.from(catalog.defaultTranslationIds);
    if (ids.isEmpty) return const [];

    if (preferredId != null && ids.contains(preferredId)) {
      ids.remove(preferredId);
      ids.insert(0, preferredId);
    }

    await _ensureInstalled(catalog, ids.first);
    return ids.skip(1).toList(growable: false);
  }

  Future<void> ensureDefaultsInstalled(
    BibleCatalog catalog,
    List<String> ids,
  ) async {
    for (final id in ids) {
      await _ensureInstalled(catalog, id);
    }
  }

  Future<void> _ensureInstalled(BibleCatalog catalog, String id) async {
    final version = catalog.translations.firstWhere(
      (t) => t.id == id,
      orElse: () => throw StateError('Missing translation $id'),
    );

    final hasMeta = await _db.isTranslationInstalled(id);
    final hasContent = hasMeta && await _db.hasTranslationContent(id);
    if (hasContent && !await _needsRepair(version)) return;

    await installVersion(version);
  }

  /// Detect stale / wrong-language installs once, caching verification per DB version.
  Future<bool> _needsRepair(BibleVersion version) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_verifiedPrefix${version.id}_${version.verseCount}';
    if (prefs.getBool(key) == true) return false;

    final counts = await _db.translationContentCounts(version.id);
    if (version.bookCount > 0 && counts.books != version.bookCount) {
      return true;
    }
    if (version.verseCount > 0 && counts.verses != version.verseCount) {
      return true;
    }

    final isOromo = version.id == 'macqul' ||
        version.languageCode == 'om' ||
        version.language.toLowerCase().contains('orom');
    if (isOromo) {
      final sample = await _db.getSampleVerse(version.id);
      final haystack = '${sample.bookName ?? ''} ${sample.text ?? ''}';
      if (haystack.trim().isEmpty) return true;
      // Ethiopic script means Amharic (or Ge'ez) was installed under an Oromo id.
      if (RegExp(r'[\u1200-\u137F]').hasMatch(haystack)) return true;
    }

    await prefs.setBool(key, true);
    return false;
  }

  Future<void> installVersion(
    BibleVersion version, {
    void Function(double progress)? onProgress,
  }) async {
    final pack = await _loadPack(version, onProgress: onProgress);
    await _db.installTranslationPack(pack);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_verifiedPrefix${version.id}_${version.verseCount}', true);
  }

  Future<void> uninstallVersion(
    BibleVersion version, {
    List<BibleVersion> remainingInstalled = const [],
  }) async {
    if (version.bundled) {
      throw StateError('Bundled default translations cannot be removed');
    }
    await _db.uninstallTranslation(version.id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_verifiedPrefix${version.id}_${version.verseCount}');
    final dir = await _packsDirectory();
    final file = File(p.join(dir.path, '${version.id}.json'));
    if (await file.exists()) await file.delete();

    final packName = version.assetPack;
    if (packName != null && packName.isNotEmpty) {
      final stillNeeded = remainingInstalled.any(
        (v) => v.id != version.id && v.assetPack == packName && v.isDownloaded,
      );
      if (!stillNeeded) {
        await PlayAssetPackService.instance.removePack(packName);
      }
    }
  }

  Future<Map<String, dynamic>> _loadPack(
    BibleVersion version, {
    void Function(double progress)? onProgress,
  }) async {
    Uint8List data;
    final assetPath = 'assets/bible/${version.asset}';
    try {
      final bytes = await rootBundle.load(assetPath);
      data = Uint8List.fromList(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
    } catch (_) {
      final packName = version.assetPack;
      if (packName == null || packName.isEmpty) {
        rethrow;
      }
      data = await PlayAssetPackService.instance.loadAssetBytes(
        packName,
        'bible/${version.asset}',
        onProgress: onProgress,
      );
    }

    final isGzip = version.asset.endsWith('.gz');
    return compute(
      _decodePack,
      _DecodeArgs(data: data, gzipped: isGzip),
    );
  }

  static Map<String, dynamic> _decodePack(_DecodeArgs args) {
    final raw = args.gzipped ? gzip.decode(args.data) : args.data;
    final json = jsonDecode(utf8.decode(raw));
    return (json as Map).cast<String, dynamic>();
  }

  Future<Directory> _packsDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'bible_packs'));
    if (!await dir.exists()) await dir.create(recursive: true);
    await DataProtectionService.excludePath(dir.path);
    return dir;
  }
}

class _DecodeArgs {
  final Uint8List data;
  final bool gzipped;
  const _DecodeArgs({required this.data, required this.gzipped});
}
