import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'providers/bible_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final bibleProvider = BibleProvider();
  bibleProvider.init(isStartup: true);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => bibleProvider),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: const AmharicBibleApp(),
    ),
  );
}

class AmharicBibleApp extends StatelessWidget {
  const AmharicBibleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, BibleProvider>(
      builder: (context, themeProvider, bible, child) {
        final platformBrightness = MediaQuery.platformBrightnessOf(context);
        final preset = themeProvider.effectivePreset(platformBrightness);
        final iconBrightness =
            preset.isDark ? Brightness.light : Brightness.dark;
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
            title: 'Holy Bible',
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
