import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider with ChangeNotifier {
  static const _keyLanguage = 'app_ui_language';

  String _languageCode = 'auto';

  String get languageCode => _languageCode;
  bool get isAuto => _languageCode == 'auto';

  LocaleProvider({SharedPreferences? initialPrefs}) {
    if (initialPrefs != null) {
      _languageCode = initialPrefs.getString(_keyLanguage) ?? 'auto';
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _languageCode = prefs.getString(_keyLanguage) ?? 'auto';
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (_languageCode == code) return;
    _languageCode = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, code);
  }

  String resolve(String? bibleLanguageCode) {
    if (_languageCode == 'auto') {
      return bibleLanguageCode ?? 'en';
    }
    return _languageCode;
  }
}
