import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

/// Marks sensitive local files so OS backups (iCloud / legacy adb) skip them.
class DataProtectionService {
  DataProtectionService._();

  static const _channel = MethodChannel('liq.holybible.app/data_protection');
  static bool _didProtectDb = false;

  /// Exclude the Bible SQLite file (and WAL/SHM siblings) from device backup.
  static Future<void> protectDatabase(String dbPath) async {
    if (_didProtectDb) return;
    _didProtectDb = true;
    try {
      await excludePath(dbPath);
      await excludePath('$dbPath-wal');
      await excludePath('$dbPath-shm');
      await excludePath('$dbPath-journal');
      // Also protect the directory when possible (iOS).
      await excludePath(p.dirname(dbPath));
    } catch (e) {
      debugPrint('DataProtectionService.protectDatabase: $e');
    }
  }

  static Future<void> excludePath(String path) async {
    if (kIsWeb) return;
    if (!(Platform.isIOS || Platform.isAndroid)) return;
    final file = File(path);
    final dir = Directory(path);
    if (!await file.exists() && !await dir.exists()) return;
    try {
      await _channel.invokeMethod<bool>('excludeFromBackup', {'path': path});
    } on MissingPluginException {
      // Platform not wired (tests / desktop) — ignore.
    } catch (e) {
      debugPrint('DataProtectionService.excludePath($path): $e');
    }
  }
}
