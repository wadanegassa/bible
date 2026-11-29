import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/l10n/app_strings.dart';

class LocaleProvider with ChangeNotifier {
  static const _keyLanguage = 'app_ui_language';

  String _languageCode = 'auto';

  String get languageCode => _languageCode;
  bool get isAuto => _languageCode == 'auto';

  LocaleProvider({SharedPreferences? initialPrefs}) {
    if (initialPrefs != null) {
      _languageCode =
          AppStrings.normalizeUiCode(initialPrefs.getString(_keyLanguage));
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _languageCode = AppStrings.normalizeUiCode(prefs.getString(_keyLanguage));
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    final next = AppStrings.normalizeUiCode(code);
    if (_languageCode == next) return;
    _languageCode = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, next);
  }

  String resolve(String? bibleLanguageCode) {
    if (_languageCode == 'auto') {
      return bibleLanguageCode ?? 'en';
    }
    return _languageCode;
  }
}
