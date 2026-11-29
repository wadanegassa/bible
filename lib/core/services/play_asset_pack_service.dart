import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum PackErrorKind {
  offline,
  lowStorage,
  playStoreRequired,
  canceled,
  busy,
  timeout,
  unknown,
}

class PackDownloadException implements Exception {
  final PackErrorKind kind;
  final String message;

  const PackDownloadException(this.kind, this.message);

  @override
  String toString() => message;
}

/// Fetches on-demand Google Play Asset Delivery packs containing optional Bible
/// translations. Works without needing INTERNET permission in AndroidManifest.
class PlayAssetPackService {
  PlayAssetPackService._() {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  static final PlayAssetPackService instance = PlayAssetPackService._();
  static const MethodChannel _channel = MethodChannel('liq.holybible.app/asset_packs');

  void Function(double progress)? _progressCallback;
  String? _activePackName;

  Future<void> _handleNativeCall(MethodCall call) async {
    if (call.method == 'onProgress') {
      final args = (call.arguments as Map?)?.cast<Object?, Object?>();
      final pack = args?['packName']?.toString();
      final progress = (args?['progress'] as num?)?.toDouble();
      if (pack != null && pack == _activePackName && progress != null) {
        _progressCallback?.call(progress.clamp(0.0, 1.0));
      }
    }
  }

  /// Requests [packName] from Play Store on demand (or reads cached pack path
  /// offline if already downloaded), returning raw file bytes for [assetRelativePath].
  Future<Uint8List> loadAssetBytes(
    String packName,
    String assetRelativePath, {
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb || !Platform.isAndroid) {
      throw const PackDownloadException(
        PackErrorKind.playStoreRequired,
        'On-demand Bible downloads are only available on Android via Google Play.',
      );
    }

    _activePackName = packName;
    _progressCallback = onProgress;
    try {
      final path = await _channel
          .invokeMethod<String>('fetchPack', {
            'packName': packName,
            // Full path inside the asset pack (e.g. bible/optional/am.json.gz).
            'assetPath': assetRelativePath,
          })
          .timeout(
            const Duration(seconds: 90),
            onTimeout: () => throw const PackDownloadException(
              PackErrorKind.timeout,
              'Download timed out. Please check your internet connection.',
            ),
          );
      if (path == null || path.isEmpty) {
        throw const PackDownloadException(
          PackErrorKind.unknown,
          'Asset pack did not return a local file path.',
        );
      }
      final file = File(path);
      if (!await file.exists()) {
        throw const PackDownloadException(
          PackErrorKind.unknown,
          'Downloaded file could not be read on device.',
        );
      }
      return await file.readAsBytes();
    } on PackDownloadException {
      rethrow;
    } on PlatformException catch (e) {
      throw PackDownloadException(_classifyCode(e.code), e.message ?? e.code);
    } on MissingPluginException {
      throw const PackDownloadException(
        PackErrorKind.playStoreRequired,
        'Play Asset Delivery is unavailable on this build.',
      );
    } finally {
      _activePackName = null;
      _progressCallback = null;
    }
  }

  PackErrorKind _classifyCode(String code) {
    switch (code) {
      case 'OFFLINE':
        return PackErrorKind.offline;
      case 'LOW_STORAGE':
        return PackErrorKind.lowStorage;
      case 'PLAY_STORE_REQUIRED':
      case 'ACCESS_DENIED':
        return PackErrorKind.playStoreRequired;
      case 'PACK_CANCELED':
        return PackErrorKind.canceled;
      case 'BUSY':
        return PackErrorKind.busy;
      default:
        return PackErrorKind.unknown;
    }
  }

  /// Deletes a downloaded Play asset pack to free storage when no Bible from it remains.
  Future<void> removePack(String packName) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('removePack', {'packName': packName});
    } on MissingPluginException {
      // Ignored in tests or non-Android environments.
    } catch (_) {
      // Non-fatal cleanup.
    }
  }
}
