import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'core/l10n/app_strings.dart';
import 'core/services/study_pack_service.dart';
import 'core/utils/verse_text.dart';
import 'providers/bible_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  clearVerseTextCache();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final prefs = await SharedPreferences.getInstance();
  final themeProvider = ThemeProvider(initialPrefs: prefs);
  final localeProvider = LocaleProvider(initialPrefs: prefs);
  final bibleProvider = BibleProvider(initialPrefs: prefs);
  final studyPack = StudyPackService.instance;
  await studyPack.init();
  bibleProvider.init(isStartup: true);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: bibleProvider),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider.value(value: studyPack),
      ],
      child: const AmharicBibleApp(),
    ),
  );
}

class AmharicBibleApp extends StatelessWidget {
  const AmharicBibleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<ThemeProvider, BibleProvider, LocaleProvider>(
      builder: (context, themeProvider, bible, locale, child) {
        final platformBrightness = MediaQuery.platformBrightnessOf(context);
        final preset = themeProvider.effectivePreset(platformBrightness);
        final iconBrightness =
            preset.isDark ? Brightness.light : Brightness.dark;
        final appTitle =
            AppStrings.forCode(locale.resolve(bible.currentLanguageCode)).appTitle;
        final overlayStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: iconBrightness,
          statusBarBrightness: preset.brightness,
          systemNavigationBarColor: preset.background,
          systemNavigationBarIconBrightness: iconBrightness,
          systemNavigationBarDividerColor: Colors.transparent,
        );
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: MaterialApp(
            title: appTitle,
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: themeProvider.buildTheme(familyMode: bible.familyMode),
            darkTheme: themeProvider.buildDarkTheme(familyMode: bible.familyMode),
            home: const SplashScreen(),
          ),
        );
      },
    );
  }
}
