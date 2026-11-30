import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme/app_theme.dart';

class ThemeProvider with ChangeNotifier {
  static const _keyThemeId = 'theme_preset_id';
  static const _keyLastLight = 'last_light_theme_id';
  static const _keyLastDark = 'last_dark_theme_id';
  static const _keyFollowSystem = 'follow_system_theme';
  static const _keyFontId = 'font_family_id';
  static const _keyScriptFamily = 'font_script_family';

  bool _followSystem = true;
  String _themeId = 'paper';
  String _lastLightId = 'paper';
  String _lastDarkId = 'amoled';
  String _fontId = 'classic';
  String _scriptFamily = 'latin';
  double _fontSize = 18.0;

  bool _themeMutated = false;
  bool _fontMutated = false;
  bool _sizeMutated = false;

  bool get followSystem => _followSystem;
  AppThemePreset get preset => AppTheme.presetById(_themeId);
  AppThemePreset get lightPreset => AppTheme.presetById(_lastLightId);
  AppThemePreset get darkPreset => AppTheme.presetById(_lastDarkId);
  String get themeId => _themeId;
  AppFontOption get fontOption => AppTheme.fontById(_fontId);
  String get fontId => _fontId;
  String get scriptureScriptFamily => _scriptFamily;
  bool get isDarkMode => preset.isDark;
  double get fontSize => _fontSize;

  ThemeMode get themeMode => _followSystem
      ? ThemeMode.system
      : (preset.isDark ? ThemeMode.dark : ThemeMode.light);

  AppThemePreset effectivePreset(Brightness platformBrightness) {
    if (!_followSystem) return preset;
    return platformBrightness == Brightness.dark ? darkPreset : lightPreset;
  }

  ThemeProvider({SharedPreferences? initialPrefs}) {
    if (initialPrefs != null) {
      _applyPrefs(initialPrefs);
    } else {
      _loadSettings();
    }
  }

  String _scriptFontKey(String scriptFamily) =>
      'font_family_id_$scriptFamily';

  void _applyPrefs(SharedPreferences prefs) {
    if (!_themeMutated) {
      final savedThemeId = prefs.getString(_keyThemeId);
      final legacyDark = prefs.getBool('isDarkMode') ?? false;
      _lastLightId = prefs.getString(_keyLastLight) ?? 'paper';
      _lastDarkId = prefs.getString(_keyLastDark) ?? 'amoled';
      _followSystem = prefs.getBool(_keyFollowSystem) ?? true;
      _themeId = savedThemeId ?? (legacyDark ? _lastDarkId : _lastLightId);
    }
    if (!_fontMutated) {
      _scriptFamily = prefs.getString(_keyScriptFamily) ?? 'latin';
      final scriptSaved = prefs.getString(_scriptFontKey(_scriptFamily));
      _fontId = scriptSaved ??
          prefs.getString(_keyFontId) ??
          AppTheme.defaultFontIdForScript(_scriptFamily);
    }
    if (!_sizeMutated) {
      _fontSize = (prefs.getDouble('fontSize') ?? 18.0).clamp(13.0, 36.0);
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _applyPrefs(prefs);
    notifyListeners();
  }

  Future<void> setFollowSystem(bool follow) async {
    _themeMutated = true;
    if (_followSystem == follow) return;
    _followSystem = follow;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFollowSystem, follow);
  }

  Future<void> setFontId(String id) async {
    _fontMutated = true;
    final resolved = AppTheme.fontById(id).id;
    if (_fontId == resolved) return;
    _fontId = resolved;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFontId, _fontId);
    await prefs.setString(_scriptFontKey(_scriptFamily), _fontId);
  }

  /// Switch to the remembered (or default) font for this Bible language/script.
  Future<void> syncForBible({
    String? languageCode,
    String? script,
  }) async {
    final family = AppTheme.scriptureScriptFamily(
      languageCode: languageCode,
      script: script,
    );

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_scriptFontKey(family));
    var next = saved ?? AppTheme.defaultFontIdForScript(family);

    // Amharic/Tigrigna/Ge’ez should use a dedicated Ethiopic face.
    if (family == 'ethiopic' &&
        AppTheme.fontById(next).category != 'Ethiopic') {
      next = AppTheme.defaultFontIdForScript('ethiopic');
    }

    if (family == _scriptFamily && _fontId == next) return;

    // Remember the font used on the previous script before switching.
    if (family != _scriptFamily) {
      await prefs.setString(_scriptFontKey(_scriptFamily), _fontId);
    }

    _scriptFamily = family;
    _fontId = next;
    _fontMutated = true;
    await prefs.setString(_keyScriptFamily, _scriptFamily);
    await prefs.setString(_keyFontId, _fontId);
    await prefs.setString(_scriptFontKey(_scriptFamily), _fontId);
    notifyListeners();
  }

  Future<void> setThemePreset(AppThemePreset newPreset) async {
    _themeMutated = true;
    _followSystem = false;
    _themeId = newPreset.id;
    if (newPreset.isDark) {
      _lastDarkId = newPreset.id;
    } else {
      _lastLightId = newPreset.id;
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFollowSystem, false);
    await prefs.setString(_keyThemeId, _themeId);
    await prefs.setString(_keyLastLight, _lastLightId);
    await prefs.setString(_keyLastDark, _lastDarkId);
    await prefs.setBool('isDarkMode', newPreset.isDark);
  }

  Future<void> toggleTheme({Brightness? platformBrightness}) async {
    final currentlyDark = platformBrightness == null
        ? isDarkMode
        : effectivePreset(platformBrightness).isDark;
    final targetId = currentlyDark ? _lastLightId : _lastDarkId;
    await setThemePreset(AppTheme.presetById(targetId));
  }

  Future<void> setFontSize(double size) async {
    _sizeMutated = true;
    final clamped = double.parse(size.clamp(13.0, 36.0).toStringAsFixed(1));
    if ((_fontSize - clamped).abs() < 0.05) return;
    _fontSize = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', _fontSize);
  }

  ThemeData buildTheme({bool familyMode = false}) {
    final effectiveSize = _fontSize + (familyMode ? 2.0 : 0.0);
    final active = _followSystem ? lightPreset : preset;
    return AppTheme.fromPreset(active, effectiveSize, fontId: _fontId);
  }

  ThemeData buildDarkTheme({bool familyMode = false}) {
    final effectiveSize = _fontSize + (familyMode ? 2.0 : 0.0);
    final active = _followSystem ? darkPreset : preset;
    return AppTheme.fromPreset(active, effectiveSize, fontId: _fontId);
  }
}
