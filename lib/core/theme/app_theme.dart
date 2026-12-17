import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppThemePreset {
  final String id;
  final String name;
  final String subtitle;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceContainerLow;
  final Color surfaceContainerHigh;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color outline;
  final Color outlineVariant;
  final Color error;

  const AppThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceContainerLow,
    required this.surfaceContainerHigh,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.outline,
    required this.outlineVariant,
    required this.error,
  });

  bool get isDark => brightness == Brightness.dark;
}

class AppFontOption {
  final String id;
  final String name;
  final String subtitle;
  final String category;
  final String? fontFamily;
  final FontWeight weightOffset;
  final double letterSpacing;
  final double lineHeight;
  final bool preferEthiopicSerif;

  const AppFontOption({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
    required this.fontFamily,
    this.weightOffset = FontWeight.w400,
    this.letterSpacing = 0.0,
    this.lineHeight = 1.44,
    this.preferEthiopicSerif = true,
  });
}

class AppTheme {
  AppTheme._();

  static const double radius = 14;

  static const List<AppThemePreset> presets = [
    AppThemePreset(
      id: 'paper',
      name: 'Warm Parchment',
      subtitle: 'Soft paper & ink blue',
      brightness: Brightness.light,
      background: Color(0xFFFAF7F2),
      surface: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF1ECE4),
      surfaceContainerHigh: Color(0xFFEAE4DA),
      onSurface: Color(0xFF1E1C19),
      onSurfaceVariant: Color(0xFF6F685F),
      primary: Color(0xFF2D5877),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE4ECF2),
      outline: Color(0xFFCFC6B8),
      outlineVariant: Color(0xFFE6DFD4),
      error: Color(0xFFA23B2A),
    ),
    AppThemePreset(
      id: 'sepia',
      name: 'Classic Scroll',
      subtitle: 'Aged parchment & bronze',
      brightness: Brightness.light,
      background: Color(0xFFF4EAD5),
      surface: Color(0xFFFBF4E6),
      surfaceContainerLow: Color(0xFFEBDEC3),
      surfaceContainerHigh: Color(0xFFE2D2B2),
      onSurface: Color(0xFF2C2118),
      onSurfaceVariant: Color(0xFF705D4B),
      primary: Color(0xFF8B5628),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFEDD9C0),
      outline: Color(0xFFC9B698),
      outlineVariant: Color(0xFFE1D2B7),
      error: Color(0xFFA23B2A),
    ),
    AppThemePreset(
      id: 'sage',
      name: 'Olive Sanctuary',
      subtitle: 'Calm sage & forest ink',
      brightness: Brightness.light,
      background: Color(0xFFF3F6F1),
      surface: Color(0xFFFCFDFB),
      surfaceContainerLow: Color(0xFFE7EDE4),
      surfaceContainerHigh: Color(0xFFDCE5D8),
      onSurface: Color(0xFF1A251D),
      onSurfaceVariant: Color(0xFF5D6C61),
      primary: Color(0xFF2E6648),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDCECE2),
      outline: Color(0xFFB8C7BC),
      outlineVariant: Color(0xFFD8E1DA),
      error: Color(0xFFA23B2A),
    ),
    AppThemePreset(
      id: 'aksum',
      name: 'Royal Aksum',
      subtitle: 'Ivory & Ethiopian crimson',
      brightness: Brightness.light,
      background: Color(0xFFFBF6F1),
      surface: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF2E9E1),
      surfaceContainerHigh: Color(0xFFE9DDD3),
      onSurface: Color(0xFF22191C),
      onSurfaceVariant: Color(0xFF6E5C61),
      primary: Color(0xFF8C2D38),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFF4DFE2),
      outline: Color(0xFFD1BFC3),
      outlineVariant: Color(0xFFE8DCE0),
      error: Color(0xFFB3261E),
    ),
    AppThemePreset(
      id: 'abyssal',
      name: 'Abyssal Gold',
      subtitle: 'Deep navy & warm gold',
      brightness: Brightness.dark,
      background: Color(0xFF060818),
      surface: Color(0xFF0E122B),
      surfaceContainerLow: Color(0xFF151A38),
      surfaceContainerHigh: Color(0xFF1E2448),
      onSurface: Color(0xFFF3ECDC),
      onSurfaceVariant: Color(0xFFA5AAC4),
      primary: Color(0xFFE4C476),
      onPrimary: Color(0xFF060818),
      primaryContainer: Color(0xFF28263C),
      outline: Color(0xFF363D63),
      outlineVariant: Color(0xFF232948),
      error: Color(0xFFE58D82),
    ),
    AppThemePreset(
      id: 'midnight',
      name: 'Midnight Ink',
      subtitle: 'Warm charcoal & sky blue',
      brightness: Brightness.dark,
      background: Color(0xFF121110),
      surface: Color(0xFF1B1A18),
      surfaceContainerLow: Color(0xFF242220),
      surfaceContainerHigh: Color(0xFF2C2A27),
      onSurface: Color(0xFFECE7DF),
      onSurfaceVariant: Color(0xFF9D968C),
      primary: Color(0xFF93B6D2),
      onPrimary: Color(0xFF121110),
      primaryContainer: Color(0xFF1F2B35),
      outline: Color(0xFF4A4640),
      outlineVariant: Color(0xFF2F2C28),
      error: Color(0xFFE08A7A),
    ),
    AppThemePreset(
      id: 'amoled',
      name: 'AMOLED Obsidian',
      subtitle: 'Pure black for OLED',
      brightness: Brightness.dark,
      background: Color(0xFF000000),
      surface: Color(0xFF101114),
      surfaceContainerLow: Color(0xFF181A1F),
      surfaceContainerHigh: Color(0xFF22252C),
      onSurface: Color(0xFFF2EFE9),
      onSurfaceVariant: Color(0xFF9CA1AE),
      primary: Color(0xFF83B8E0),
      onPrimary: Color(0xFF000000),
      primaryContainer: Color(0xFF192634),
      outline: Color(0xFF393D47),
      outlineVariant: Color(0xFF24272F),
      error: Color(0xFFE08A7A),
    ),
    AppThemePreset(
      id: 'cedar',
      name: 'Evening Cedar',
      subtitle: 'Deep pine & emerald',
      brightness: Brightness.dark,
      background: Color(0xFF0D1511),
      surface: Color(0xFF14201A),
      surfaceContainerLow: Color(0xFF1B2B23),
      surfaceContainerHigh: Color(0xFF23362C),
      onSurface: Color(0xFFE5EDE7),
      onSurfaceVariant: Color(0xFF93A89B),
      primary: Color(0xFF7BC49B),
      onPrimary: Color(0xFF0D1511),
      primaryContainer: Color(0xFF1C3527),
      outline: Color(0xFF374E41),
      outlineVariant: Color(0xFF25372D),
      error: Color(0xFFE58D82),
    ),
  ];

  static AppThemePreset presetById(String? id) {
    for (final p in presets) {
      if (p.id == id) return p;
    }
    return presets.first;
  }

  static const List<AppFontOption> fonts = [
    AppFontOption(
      id: 'classic',
      name: 'Classic Book',
      subtitle: 'Traditional Bible serif',
      category: 'Serif',
      fontFamily: 'NotoSerif',
      letterSpacing: 0.05,
      lineHeight: 1.44,
    ),
    AppFontOption(
      id: 'literata',
      name: 'Literary Serif',
      subtitle: 'Soft literary cadence',
      category: 'Serif',
      fontFamily: 'NotoSerif',
      letterSpacing: 0.15,
      lineHeight: 1.48,
    ),
    AppFontOption(
      id: 'cathedral',
      name: 'Cathedral Print',
      subtitle: 'Solemn weighty parchment type',
      category: 'Serif',
      fontFamily: 'NotoSerif',
      weightOffset: FontWeight.w700,
      letterSpacing: -0.05,
      lineHeight: 1.42,
    ),
    AppFontOption(
      id: 'ethiopic_heritage',
      name: 'Ethiopic Heritage',
      subtitle: 'Tuned for Ge’ez & Amharic print',
      category: 'Ethiopic',
      fontFamily: 'NotoSerifEthiopic',
      letterSpacing: 0.2,
      lineHeight: 1.48,
    ),
    AppFontOption(
      id: 'ethiopic_bold',
      name: 'Ethiopic Cathedral',
      subtitle: 'Rich weight for Amharic & Ge’ez',
      category: 'Ethiopic',
      fontFamily: 'NotoSerifEthiopic',
      weightOffset: FontWeight.w700,
      letterSpacing: 0.15,
      lineHeight: 1.48,
    ),
    AppFontOption(
      id: 'ethiopic_abyssinica',
      name: 'Abyssinica SIL',
      subtitle: 'Classic Amharic book face',
      category: 'Ethiopic',
      fontFamily: 'AbyssinicaSIL',
      letterSpacing: 0.12,
      lineHeight: 1.52,
    ),
    AppFontOption(
      id: 'ethiopic_abyssinica_wide',
      name: 'Abyssinica Wide',
      subtitle: 'Roomy Amharic reading rhythm',
      category: 'Ethiopic',
      fontFamily: 'AbyssinicaSIL',
      letterSpacing: 0.28,
      lineHeight: 1.58,
    ),
    AppFontOption(
      id: 'ethiopic_modern',
      name: 'Ethiopic Clean',
      subtitle: 'Modern sans for Amharic & Tigrigna',
      category: 'Ethiopic',
      fontFamily: 'NotoSansEthiopic',
      letterSpacing: 0.1,
      lineHeight: 1.45,
      preferEthiopicSerif: false,
    ),
    AppFontOption(
      id: 'ethiopic_study',
      name: 'Ethiopic Bold',
      subtitle: 'High contrast Ge’ez study print',
      category: 'Ethiopic',
      fontFamily: 'NotoSansEthiopic',
      weightOffset: FontWeight.w700,
      letterSpacing: 0.1,
      lineHeight: 1.44,
      preferEthiopicSerif: false,
    ),
    AppFontOption(
      id: 'ethiopic_comfort',
      name: 'Ethiopic Comfort',
      subtitle: 'Soft Amharic serif, easier long reading',
      category: 'Ethiopic',
      fontFamily: 'NotoSerifEthiopic',
      letterSpacing: 0.35,
      lineHeight: 1.58,
    ),
    AppFontOption(
      id: 'modern',
      name: 'Modern Clean',
      subtitle: 'Crisp everyday clarity',
      category: 'Sans',
      fontFamily: 'NotoSans',
      lineHeight: 1.42,
      preferEthiopicSerif: false,
    ),
    AppFontOption(
      id: 'light',
      name: 'Gentle Paper',
      subtitle: 'Airy slim strokes',
      category: 'Sans',
      fontFamily: 'sans-serif-light',
      weightOffset: FontWeight.w300,
      letterSpacing: 0.15,
      lineHeight: 1.44,
      preferEthiopicSerif: false,
    ),
    AppFontOption(
      id: 'silk',
      name: 'Silk Whisper',
      subtitle: 'Ultra-clean minimal hairline',
      category: 'Sans',
      fontFamily: 'sans-serif-thin',
      weightOffset: FontWeight.w300,
      letterSpacing: 0.25,
      lineHeight: 1.46,
      preferEthiopicSerif: false,
    ),
    AppFontOption(
      id: 'editorial',
      name: 'Strong Print',
      subtitle: 'Bold high-contrast ink',
      category: 'Sans',
      fontFamily: 'sans-serif-medium',
      weightOffset: FontWeight.w500,
      lineHeight: 1.42,
      preferEthiopicSerif: false,
    ),
    AppFontOption(
      id: 'condensed',
      name: 'Compact Study',
      subtitle: 'Fits more words per line',
      category: 'Study',
      fontFamily: 'sans-serif-condensed',
      letterSpacing: -0.1,
      lineHeight: 1.38,
      preferEthiopicSerif: false,
    ),
    AppFontOption(
      id: 'condensed_light',
      name: 'Scholar Slim',
      subtitle: 'Narrow airy columns',
      category: 'Study',
      fontFamily: 'sans-serif-condensed-light',
      weightOffset: FontWeight.w300,
      letterSpacing: 0.05,
      lineHeight: 1.40,
      preferEthiopicSerif: false,
    ),
    AppFontOption(
      id: 'condensed_bold',
      name: 'Pulpit Sharp',
      subtitle: 'Crisp parallel-pane focus',
      category: 'Study',
      fontFamily: 'sans-serif-condensed-medium',
      weightOffset: FontWeight.w500,
      lineHeight: 1.38,
      preferEthiopicSerif: false,
    ),
    AppFontOption(
      id: 'mono',
      name: 'Verse Concordance',
      subtitle: 'Aligned manuscript grid',
      category: 'Study',
      fontFamily: 'monospace',
      letterSpacing: -0.25,
      lineHeight: 1.42,
    ),
    AppFontOption(
      id: 'casual',
      name: 'Warm Journal',
      subtitle: 'Friendly handwritten warmth',
      category: 'Expressive',
      fontFamily: 'casual',
      lineHeight: 1.45,
    ),
    AppFontOption(
      id: 'cursive',
      name: 'Devotional Script',
      subtitle: 'Flowing poetic calligraphy',
      category: 'Expressive',
      fontFamily: 'cursive',
      letterSpacing: 0.2,
      lineHeight: 1.48,
    ),
  ];

  static AppFontOption fontById(String? id) {
    for (final f in fonts) {
      if (f.id == id) return f;
    }
    return fonts.first;
  }

  /// Script family used to pick a reading font for the active Bible.
  /// Values: `ethiopic`, `latin`, `greek`, `hebrew`.
  static String scriptureScriptFamily({
    String? languageCode,
    String? script,
  }) {
    final lang = (languageCode ?? '').toLowerCase().trim();
    final scr = (script ?? '').toLowerCase().trim();

    if (lang == 'grc' || lang == 'el' || scr.contains('greek')) {
      return 'greek';
    }
    if (lang == 'hbo' || lang == 'he' || scr.contains('hebrew')) {
      return 'hebrew';
    }

    // Amharic / Tigrigna / Ge’ez always prefer Ethiopic faces.
    if (const {'am', 'amh', 'ti', 'tir', 'gez'}.contains(lang)) {
      return 'ethiopic';
    }
    if (scr == 'ethiopic' || scr.startsWith('ethiopic')) {
      return 'ethiopic';
    }
    // Dual Latin/Ethiopic editions (some Oromo/Sidaama packs): body is usually Latin.
    return 'latin';
  }

  static String defaultFontIdForScript(String scriptFamily) {
    return switch (scriptFamily) {
      'ethiopic' => 'ethiopic_heritage',
      'greek' => 'literata',
      'hebrew' => 'classic',
      _ => 'classic',
    };
  }

  static bool fontMatchesScript(AppFontOption font, String scriptFamily) {
    if (scriptFamily == 'ethiopic') {
      return font.category == 'Ethiopic' || font.preferEthiopicSerif;
    }
    if (scriptFamily == 'greek' || scriptFamily == 'hebrew') {
      return font.category == 'Serif' || font.category == 'Sans';
    }
    // Latin and general: non-Ethiopic-primary faces first.
    return font.category != 'Ethiopic';
  }

  /// Fonts ordered for the active Bible script (recommended first).
  static List<AppFontOption> fontsForScript(String scriptFamily) {
    if (scriptFamily == 'ethiopic') {
      final eth = fonts.where((f) => f.category == 'Ethiopic').toList();
      final other = fonts.where((f) => f.category != 'Ethiopic').toList();
      return [...eth, ...other];
    }
    final matched = <AppFontOption>[];
    final rest = <AppFontOption>[];
    for (final f in fonts) {
      (fontMatchesScript(f, scriptFamily) ? matched : rest).add(f);
    }
    return [...matched, ...rest];
  }

  static String sampleGlyphForScript(String scriptFamily) {
    return switch (scriptFamily) {
      'ethiopic' => 'ሀአ',
      'greek' => 'Αα',
      'hebrew' => 'אב',
      _ => 'Aa',
    };
  }

  static String samplePassageForLanguage(String? languageCode) {
    switch ((languageCode ?? '').toLowerCase()) {
      case 'am':
      case 'amh':
        return 'በመጀመሪያ ቃል ነበረ፤ ቃልም በእግዚአብሔር ዘንድ ነበረ።';
      case 'ti':
      case 'tir':
        return 'ብመጀመርታ ቃል ነበረ፤ እቲ ቃል ድማ ኣብ ኣምላኽ ነበረ።';
      case 'om':
        return 'Sagalichi jalqaba waan hundumaa dura ture; sagalichi Waaqayyo bira ture.';
      case 'so':
        return 'Bilowgii waxaa jiray Erayga, Erayguna wuxuu la jiray Ilaah.';
      case 'grc':
      case 'el':
        return 'Ἐν ἀρχῇ ἦν ὁ λόγος, καὶ ὁ λόγος ἦν πρὸς τὸν θεόν.';
      case 'hbo':
      case 'he':
        return 'בְּרֵאשִׁית בָּרָא אֱלֹהִים אֵת הַשָּׁמַיִם וְאֵת הָאָרֶץ.';
      case 'la':
        return 'In principio erat Verbum, et Verbum erat apud Deum.';
      default:
        return 'In the beginning was the Word, and the Word was with God.';
    }
  }

  static const String _latinSerifFamily = 'NotoSerif';
  static const String _latinSansFamily = 'NotoSans';
  static const String _ethiopicSerifFamily = 'NotoSerifEthiopic';
  static const String _ethiopicSansFamily = 'NotoSansEthiopic';
  static const String _abyssinicaFamily = 'AbyssinicaSIL';

  static const List<String> _serifFallback = [
    _ethiopicSerifFamily,
    _abyssinicaFamily,
    _latinSerifFamily,
    'serif',
  ];

  static const List<String> _sansFallback = [
    _ethiopicSansFamily,
    _ethiopicSerifFamily,
    _abyssinicaFamily,
    _latinSansFamily,
    'sans-serif',
  ];

  static const List<String> _ethiopicSerifFallback = [
    _abyssinicaFamily,
    _latinSerifFamily,
    'serif',
  ];

  static const List<String> _ethiopicSansFallback = [
    _ethiopicSerifFamily,
    _abyssinicaFamily,
    _latinSansFamily,
    'sans-serif',
  ];

  static const List<String> _abyssinicaFallback = [
    _ethiopicSerifFamily,
    _latinSerifFamily,
    'serif',
  ];

  /// User-selectable Scripture reading typography working offline for all scripts.
  static TextStyle reading(
    String fontId, {
    double? fontSize,
    Color? color,
    double? height,
    FontWeight? fontWeight,
  }) {
    final opt = fontById(fontId);
    final family = switch (opt.id) {
      'classic' || 'literata' || 'cathedral' => _latinSerifFamily,
      'modern' => _latinSansFamily,
      'ethiopic_heritage' || 'ethiopic_bold' || 'ethiopic_comfort' =>
        _ethiopicSerifFamily,
      'ethiopic_abyssinica' || 'ethiopic_abyssinica_wide' => _abyssinicaFamily,
      'ethiopic_modern' || 'ethiopic_study' => _ethiopicSansFamily,
      _ => opt.fontFamily,
    };
    final List<String> fallback;
    if (family == _ethiopicSerifFamily) {
      fallback = _ethiopicSerifFallback;
    } else if (family == _ethiopicSansFamily) {
      fallback = _ethiopicSansFallback;
    } else if (family == _abyssinicaFamily) {
      fallback = _abyssinicaFallback;
    } else {
      fallback = opt.preferEthiopicSerif ? _serifFallback : _sansFallback;
    }
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: fontSize,
      fontWeight: fontWeight ?? opt.weightOffset,
      height: height ?? opt.lineHeight,
      letterSpacing: opt.letterSpacing,
      color: color,
    );
  }

  /// Reading serif used for Scripture, chapter headings and page titles.
  static TextStyle serif({
    double? fontSize,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    Color? color,
    FontStyle? fontStyle,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: _latinSerifFamily,
      fontFamilyFallback: _serifFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      color: color,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle sans({
    double? fontSize,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    Color? color,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: _latinSansFamily,
      fontFamilyFallback: _sansFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData fromPreset(
    AppThemePreset preset,
    double fontSize, {
    String fontId = 'classic',
  }) {
    final scheme = ColorScheme(
      brightness: preset.brightness,
      primary: preset.primary,
      onPrimary: preset.onPrimary,
      primaryContainer: preset.primaryContainer,
      onPrimaryContainer: preset.primary,
      secondary: preset.onSurface,
      onSecondary: preset.background,
      surface: preset.surface,
      onSurface: preset.onSurface,
      onSurfaceVariant: preset.onSurfaceVariant,
      surfaceContainerLowest: preset.isDark ? preset.background : preset.surface,
      surfaceContainerLow: preset.surfaceContainerLow,
      surfaceContainer: preset.surfaceContainerLow,
      surfaceContainerHigh: preset.surfaceContainerHigh,
      outline: preset.outline,
      outlineVariant: preset.outlineVariant,
      error: preset.error,
      onError: preset.isDark ? preset.background : Colors.white,
    );

    return _build(
      brightness: preset.brightness,
      fontSize: fontSize,
      fontId: fontId,
      scheme: scheme,
      background: preset.background,
    );
  }

  static ThemeData lightTheme(double fontSize) =>
      fromPreset(presetById('paper'), fontSize);

  static ThemeData darkTheme(double fontSize) =>
      fromPreset(presetById('amoled'), fontSize);

  static ThemeData _build({
    required Brightness brightness,
    required double fontSize,
    required String fontId,
    required ColorScheme scheme,
    required Color background,
  }) {
    final ink = scheme.onSurface;
    final muted = scheme.onSurfaceVariant;

    final textTheme = TextTheme(
      displaySmall: serif(fontSize: 28, fontWeight: FontWeight.w500, height: 1.15, color: ink, letterSpacing: -0.4),
      headlineMedium: serif(fontSize: 24, fontWeight: FontWeight.w500, height: 1.2, color: ink, letterSpacing: -0.3),
      headlineSmall: serif(fontSize: 20, fontWeight: FontWeight.w500, height: 1.25, color: ink),
      titleLarge: sans(fontSize: 17, fontWeight: FontWeight.w600, color: ink, letterSpacing: -0.2),
      titleMedium: sans(fontSize: 15.5, fontWeight: FontWeight.w600, color: ink, letterSpacing: -0.1),
      titleSmall: sans(fontSize: 14, fontWeight: FontWeight.w600, color: ink),
      bodyLarge: reading(fontId, fontSize: fontSize, height: 1.7, color: ink),
      bodyMedium: sans(fontSize: 15, height: 1.45, color: ink),
      bodySmall: sans(fontSize: 13, height: 1.4, color: muted),
      labelLarge: sans(fontSize: 14, fontWeight: FontWeight.w600, color: ink),
      labelMedium: sans(fontSize: 12, fontWeight: FontWeight.w600, color: muted),
      labelSmall: sans(fontSize: 11, fontWeight: FontWeight.w500, color: muted, letterSpacing: 0.2),
    );

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: ink, size: 20),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 4,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: ink, size: 20),
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surface,
        showDragHandle: true,
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: muted),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: sans(fontSize: 14, fontWeight: FontWeight.w500, color: background),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: muted.withValues(alpha: 0.85),
          fontSize: 14.5,
        ),
        prefixIconColor: muted,
        suffixIconColor: muted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          foregroundColor: ink,
          backgroundColor: scheme.surface,
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          textStyle: textTheme.labelLarge,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: ink),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: textTheme.labelLarge,
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(color: scheme.primary),
        checkmarkColor: scheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? scheme.primary : scheme.surfaceContainerHigh,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.outlineVariant,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.08),
        trackHeight: 3,
        showValueIndicator: ShowValueIndicator.never,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.outlineVariant,
        circularTrackColor: Colors.transparent,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: muted,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minVerticalPadding: 12,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: ink,
        unselectedLabelColor: muted,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
        indicatorColor: scheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: scheme.outlineVariant,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
