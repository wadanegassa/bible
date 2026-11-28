import 'dart:io';

import 'package:flutter/services.dart';

/// Delegates app update prompts directly to the official Google Play Store
/// In-App Update UI (`AppUpdateManager`) on Android when connected to Play Store.
class PlayUpdateService {
  PlayUpdateService._();
  static final PlayUpdateService instance = PlayUpdateService._();

  static const MethodChannel _channel =
      MethodChannel('liq.holybible.app/play_update');
  bool _checkedThisSession = false;

  Future<void> checkForUpdateOnce() async {
    if (_checkedThisSession || !Platform.isAndroid) return;
    _checkedThisSession = true;
    try {
      await _channel.invokeMethod<bool>('checkAndTriggerUpdate');
    } catch (_) {
      // Safe no-op in widget tests, offline environments, or non-Play installs.
    }
  }
}
