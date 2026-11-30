import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:amharicbible/core/l10n/app_strings.dart';
import 'package:amharicbible/core/services/church_history_service.dart';
import 'package:amharicbible/core/services/cross_reference_service.dart';
import 'package:amharicbible/core/services/strongs_service.dart';
import 'package:amharicbible/core/theme/app_theme.dart';
import 'package:amharicbible/data/models/bible_models.dart';
import 'package:amharicbible/data/plans/reading_plans.dart';
import 'package:amharicbible/providers/bible_provider.dart';
import 'package:amharicbible/providers/locale_provider.dart';
import 'package:amharicbible/providers/theme_provider.dart';
import 'package:amharicbible/screens/my_notes_screen.dart';
import 'package:amharicbible/screens/settings_screen.dart';
import 'package:amharicbible/widgets/verse_action_toolbar.dart';
import 'package:amharicbible/widgets/verse_card_creator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  test('CrossRefTarget parses single verses and ranges accurately', () {
    final single = CrossRefTarget.parse('JHN.3.16');
    expect(single, isNotNull);
    expect(single!.bookId, 'JHN');
    expect(single.startChapter, 3);
    expect(single.startVerse, 16);
    expect(single.endChapter, 3);
    expect(single.endVerse, 16);
    expect(single.formatted('John'), 'John 3:16');

    final sameChRange = CrossRefTarget.parse('ROM.1.19-20');
    expect(sameChRange, isNotNull);
    expect(sameChRange!.bookId, 'ROM');
    expect(sameChRange.startChapter, 1);
    expect(sameChRange.startVerse, 19);
    expect(sameChRange.endChapter, 1);
    expect(sameChRange.endVerse, 20);
    expect(sameChRange.formatted('Romans'), 'Romans 1:19-20');

    final crossChRange = CrossRefTarget.parse('ISA.40.31-41.1');
    expect(crossChRange, isNotNull);
    expect(crossChRange!.formatted('Isaiah'), 'Isaiah 40:31-41:1');
  });

  test('Cross-reference and Strongs gzip assets exist and decode cleanly', () {
    final xrefFile = File('assets/study/cross_references.json.gz');
    expect(xrefFile.existsSync(), isTrue);
    final xrefMap = jsonDecode(
      utf8.decode(gzip.decode(xrefFile.readAsBytesSync())),
    ) as Map<String, dynamic>;
    expect(xrefMap.length, greaterThan(29000));
    expect((xrefMap['GEN.1.1'] as List).isNotEmpty, isTrue);
    expect((xrefMap['JHN.3.16'] as List).isNotEmpty, isTrue);

    final strongsFile = File('assets/study/strongs_dictionary.json.gz');
    expect(strongsFile.existsSync(), isTrue);
    final strongsList = jsonDecode(
      utf8.decode(gzip.decode(strongsFile.readAsBytesSync())),
    ) as List<dynamic>;
    expect(strongsList.length, greaterThan(14000));
    final first = StrongsEntry.fromJson(
      (strongsList.first as Map).cast<String, dynamic>(),
    );
    expect(first.id, 'H1');
    expect(first.lemma.isNotEmpty, isTrue);

    final expFile = File('assets/study/verse_explanations.json.gz');
    expect(expFile.existsSync(), isTrue);
    final expMap = jsonDecode(
      utf8.decode(gzip.decode(expFile.readAsBytesSync())),
    ) as Map<String, dynamic>;
    final expVerses = (expMap['v'] as Map).cast<String, dynamic>();
    final expBooks = (expMap['b'] as Map).cast<String, dynamic>();
    expect(expBooks.length, 66);
    final genBook = (expBooks['GEN'] as Map).cast<String, dynamic>();
    for (final lc in ['am', 'om', 'ti', 'so']) {
      expect((genBook[lc] ?? '').toString().isNotEmpty, isTrue, reason: lc);
    }
    final kv = (expMap['kv'] as Map).cast<String, dynamic>();
    expect(kv.length, greaterThanOrEqualTo(30));
    expect((kv['GEN.2.4'] as Map)['am'], isNotEmpty);
    expect((kv['JHN.3.16'] as Map)['om'], isNotEmpty);
    final lx = (expMap['lx'] as Map).cast<String, dynamic>();
    expect(lx.length, greaterThanOrEqualTo(50));
    expect((lx['H430'] as Map)['am'], isNotEmpty);
    expect((lx['G2316'] as Map)['om'], isNotEmpty);
    expect(expVerses.length, greaterThan(30000));
    expect(expVerses.containsKey('GEN.1.1'), isTrue);
    expect(expVerses.containsKey('JHN.3.16'), isTrue);
    final gen11 = (expVerses['GEN.1.1'] as Map).cast<String, dynamic>();
    expect(gen11['t'], isNotEmpty);
    expect(gen11['mh'], isNotEmpty);
    expect(gen11['rf'], isNotEmpty);
    final jhn316 = (expVerses['JHN.3.16'] as Map).cast<String, dynamic>();
    expect(jhn316['t'], isNotEmpty);
    expect(jhn316['j'], isNotEmpty);
    expect(jhn316['rf'], isNotEmpty);
    expect(jhn316['kd'], isNotEmpty);

    final fathersFile = File('assets/study/church_fathers.json.gz');
    expect(fathersFile.existsSync(), isTrue);
    final fathersMap = jsonDecode(
      utf8.decode(gzip.decode(fathersFile.readAsBytesSync())),
    ) as Map<String, dynamic>;
    expect(fathersMap.length, greaterThan(18000));
    expect((fathersMap['JHN.1.1'] as List).isNotEmpty, isTrue);

    final doctrineFile = File('assets/study/church_doctrine_history.json.gz');
    expect(doctrineFile.existsSync(), isTrue);
    final doctrineMap = jsonDecode(
      utf8.decode(gzip.decode(doctrineFile.readAsBytesSync())),
    ) as Map<String, dynamic>;
    final locales = (doctrineMap['locales'] as Map).cast<String, dynamic>();
    expect(locales.keys.toSet(), containsAll({'en', 'am', 'om', 'ti', 'so'}));
    for (final lang in ['en', 'am', 'om', 'ti', 'so']) {
      final entry = (locales[lang] as Map).cast<String, dynamic>();
      final traditions = entry['traditions'] as List;
      expect(traditions.length, 12, reason: 'locale=$lang');
      final ids = traditions.map((e) => (e as Map)['id']).toSet();
      expect(
        ids.containsAll({
          'reformation_solas',
          'eecmy_lutheran',
          'baptist_kale_heywet',
          'pentecostal_mulu_wongel',
          'anabaptist_mkc',
          'reformed_presbyterian',
          'ecfe_fellowship',
          'eotc_educational',
          'catholic_educational',
          'sda_educational',
          'oneness_jesus_only_educational',
          'watchtower_jw_educational',
        }),
        isTrue,
        reason: 'locale=$lang',
      );
      expect((entry['creedsAndPillars'] as List).length, greaterThanOrEqualTo(3));
      expect((entry['glossary'] as List).length, greaterThanOrEqualTo(5));
      expect((entry['comparisonMatrix'] as List).length, 10);
    }

    final verseStrongsFile = File('assets/study/verse_strongs.json.gz');
    expect(verseStrongsFile.existsSync(), isTrue);
    final verseStrongsMap = jsonDecode(
      utf8.decode(gzip.decode(verseStrongsFile.readAsBytesSync())),
    ) as Map<String, dynamic>;
    expect(verseStrongsMap.length, greaterThan(30000));
    expect((verseStrongsMap['GEN.1.1'] as List).isNotEmpty, isTrue);
    expect((verseStrongsMap['JHN.3.16'] as List).isNotEmpty, isTrue);
  });

  test('AppTheme provides multiple light and dark presets', () {
    expect(AppTheme.presets.length, greaterThanOrEqualTo(6));
    final lightCount = AppTheme.presets.where((p) => !p.isDark).length;
    final darkCount = AppTheme.presets.where((p) => p.isDark).length;
    expect(lightCount, greaterThanOrEqualTo(3));
    expect(darkCount, greaterThanOrEqualTo(3));

    final ids = <String>{};
    for (final preset in AppTheme.presets) {
      expect(ids.add(preset.id), isTrue);
      expect(preset.name.isNotEmpty, isTrue);
      expect(
        preset.isDark,
        preset.brightness == Brightness.dark,
      );
      expect(AppTheme.presetById(preset.id).id, preset.id);
    }
  });

  test('AppStrings localizes covenants and UI across version languages', () {
    expect(AppStrings.forCode('am').oldCovenant, 'ብሉይ ኪዳን');
    expect(AppStrings.forCode('am').newCovenant, 'አዲስ ኪዳን');
    expect(AppStrings.forCode('om').oldCovenant, 'Kakuu Moofaa');
    expect(AppStrings.forCode('om').newCovenant, 'Kakuu Haaraa');
    expect(AppStrings.forCode('ti').newCovenant, 'ሓድሽ ኪዳን');
    expect(AppStrings.forCode('so').oldCovenant, 'Axdigii Hore');
    expect(AppStrings.forCode('dwr').appTitle, 'Geeshsha Maxaafaa');
    expect(AppStrings.forCode('mdy').appTitle, 'ፆኦሲ ማፃኣፔ');
    expect(AppStrings.forCode('am').yearEra(373), '373 ዓ.ም');
    expect(AppStrings.forCode('om').yearEra(373), '373 Dh.K.B.');
    expect(AppStrings.forCode('en').yearEra(373), 'AD 373');
    expect(ChurchHistoryService.normalizeLanguage('am'), 'am');
    expect(ChurchHistoryService.normalizeLanguage('om'), 'om');
    expect(ChurchHistoryService.normalizeLanguage('ti'), 'ti');
    expect(ChurchHistoryService.normalizeLanguage('so'), 'so');
    expect(ChurchHistoryService.normalizeLanguage('wal'), 'en');
    for (final opt in AppStrings.supportedOptions) {
      if (opt.code == 'auto') continue;
      final str = AppStrings.forCode(opt.code);
      expect(str.appTitle.isNotEmpty, isTrue, reason: opt.code);
      expect(str.oldCovenant.isNotEmpty, isTrue, reason: opt.code);
      expect(str.newCovenant.isNotEmpty, isTrue, reason: opt.code);
    }

    final locale = LocaleProvider();
    expect(locale.resolve('am'), 'am');
    expect(locale.resolve('om'), 'om');
    expect(
      AppStrings.supportedOptions.map((o) => o.code).toList(),
      ['auto', 'en', 'am', 'om', 'ti', 'so'],
    );
  });

  test('AppTheme reading font options have unique IDs and valid TextStyles', () async {
    expect(AppTheme.fonts.length, greaterThanOrEqualTo(12));
    final ids = <String>{};
    await runZonedGuarded(() async {
      for (final font in AppTheme.fonts) {
        expect(ids.add(font.id), isTrue);
        expect(font.name.isNotEmpty, isTrue);
        expect(font.subtitle.isNotEmpty, isTrue);
        expect(font.category.isNotEmpty, isTrue);
        final style = AppTheme.reading(font.id, fontSize: 18);
        expect(style.fontSize, 18);
        expect(style.height, closeTo(font.lineHeight, 0.001));
      }
      await GoogleFonts.pendingFonts().catchError((_) => <void>[]);
    }, (_, __) {});
    expect(AppTheme.fontById('unknown_id').id, AppTheme.fonts.first.id);

    final themeProvider = ThemeProvider();
    expect(themeProvider.followSystem, isTrue);
    expect(themeProvider.themeMode, ThemeMode.system);
    expect(themeProvider.effectivePreset(Brightness.dark).isDark, isTrue);
    expect(themeProvider.effectivePreset(Brightness.light).isDark, isFalse);

    await themeProvider.setThemePreset(AppTheme.presetById('amoled'));
    expect(themeProvider.followSystem, isFalse);
    expect(themeProvider.themeMode, ThemeMode.dark);
    expect(themeProvider.effectivePreset(Brightness.light).id, 'amoled');

    await themeProvider.setFollowSystem(true);
    expect(themeProvider.followSystem, isTrue);
    expect(themeProvider.effectivePreset(Brightness.dark).id, 'amoled');

    await themeProvider.setFontId('condensed');
    expect(themeProvider.fontId, 'condensed');
    await themeProvider.setFontSize(44);
    expect(themeProvider.fontSize, 36.0);
    await themeProvider.setFontSize(8);
    expect(themeProvider.fontSize, 13.0);
  });

  test('ReadingPlans.generateCustom builds chunked multi-book plans and persists JSON', () {
    final books = [
      Book(id: 'MAT', name: 'Matthew', chapterCount: 5, testament: Testament.newTestament),
      Book(id: 'MRK', name: 'Mark', chapterCount: 2, testament: Testament.newTestament),
    ];
    final plan = ReadingPlans.generateCustom(
      id: 'custom_123',
      title: 'My Gospels Pace',
      books: books,
      chaptersPerDay: 2,
      subtitleSuffix: 'days',
    );

    expect(plan.id, 'custom_123');
    expect(plan.isCustom, isTrue);
    expect(plan.title, 'My Gospels Pace');
    expect(plan.subtitle, '4 days');
    // Day 1: MAT 1-2, Day 2: MAT 3-4, Day 3: MAT 5 – MRK 1, Day 4: MRK 2
    expect(plan.days.length, 4);
    expect(plan.days[0].bookId, 'MAT');
    expect(plan.days[0].chapter, 1);
    expect(plan.days[0].endChapter, 2);
    expect(plan.days[1].chapter, 3);
    expect(plan.days[1].endChapter, 4);
    expect(plan.days[2].bookId, 'MAT');
    expect(plan.days[2].chapter, 5);
    expect(plan.days[2].endChapter, isNull);
    expect(plan.days[2].title, 'Matthew 5 → Mark 1');
    expect(plan.days[3].bookId, 'MRK');
    expect(plan.days[3].chapter, 2);
    expect(plan.days[3].endChapter, isNull);

    final decoded = ReadingPlan.fromJson(plan.toJson());
    expect(decoded.id, plan.id);
    expect(decoded.isCustom, isTrue);
    expect(decoded.days.length, 4);
    expect(decoded.days.first.endChapter, 2);
    expect(ReadingPlans.byId('custom_123', [decoded])?.title, 'My Gospels Pace');

    for (final lang in ['en', 'am', 'om', 'ti', 'so']) {
      final str = AppStrings.forCode(lang);
      expect(str.createPlanAction.isNotEmpty, isTrue, reason: lang);
      expect(str.customPlansLabel.isNotEmpty, isTrue, reason: lang);
      expect(str.createAndStartAction.isNotEmpty, isTrue, reason: lang);
      expect(str.storyStudioTitle.isNotEmpty, isTrue, reason: lang);
      expect(str.shareStoryImage.isNotEmpty, isTrue, reason: lang);
      expect(str.storyStudioTitle.contains('—'), isFalse, reason: lang);
    }
  });

  test('Study assets contain no em-dashes or spaced dashes', () {
    for (final name in [
      'verse_explanations.json.gz',
      'church_fathers.json.gz',
      'church_doctrine_history.json.gz',
      'strongs_dictionary.json.gz',
    ]) {
      final raw = utf8.decode(
        gzip.decode(File('assets/study/$name').readAsBytesSync()),
      );
      expect(raw.contains('—'), isFalse, reason: '$name has em-dash');
      expect(raw.contains(' – '), isFalse, reason: '$name has spaced en-dash');
      expect(raw.contains(' - '), isFalse, reason: '$name has spaced hyphen');
      expect(jsonDecode(raw), isNotNull, reason: '$name should be valid JSON');
    }
  });

  test('Localized dates and remaining strings cover Afaan Oromoo and all UI languages', () {
    final dt = DateTime(2026, 11, 28); // Saturday
    expect(AppStrings.forCode('om').formatDate(dt), 'Sanbata, 28 Sadaasa');
    expect(AppStrings.forCode('am').formatDate(dt), 'ቅዳሜ, 28 ኖቬምበር');
    expect(AppStrings.forCode('ti').formatDate(dt), 'ቀዳም, 28 ሕዳር');
    expect(AppStrings.forCode('so').formatDate(dt), 'Sabti, 28 Nofembar');
    expect(AppStrings.forCode('en').formatDate(dt), 'Saturday, 28 November');

    for (final lang in ['en', 'am', 'om', 'ti', 'so']) {
      final str = AppStrings.forCode(lang);
      expect(str.dailyVersePlaceholder.isNotEmpty, isTrue, reason: lang);
      expect(str.reminderSetFor('08:00').isNotEmpty, isTrue, reason: lang);
      expect(str.allowNotificationsMsg.isNotEmpty, isTrue, reason: lang);
      expect(str.outsideTranslationScope.isNotEmpty, isTrue, reason: lang);
      expect(str.verseNotInTranslation.isNotEmpty, isTrue, reason: lang);
      expect(str.libraryLicenseNote.isNotEmpty, isTrue, reason: lang);
      expect(str.offlineLibraryBanner.isNotEmpty, isTrue, reason: lang);
      expect(str.downloadErrorOffline.isNotEmpty, isTrue, reason: lang);
      expect(str.downloadErrorStorage.isNotEmpty, isTrue, reason: lang);
      expect(str.downloadErrorPlayStore.isNotEmpty, isTrue, reason: lang);
      expect(str.downloadErrorTimeout.isNotEmpty, isTrue, reason: lang);
      expect(str.retryAction.isNotEmpty, isTrue, reason: lang);
    }

    final om = AppStrings.forCode('om');
    expect(om.appTitle, 'Macaafa Qulqulluu');
    expect(om.appTitle.toLowerCase().contains('kitaab'), isFalse);
    expect(om.greeting(DateTime(2026, 11, 28, 9)), 'Akkam bultani');
    expect(om.greeting(DateTime(2026, 11, 28, 14)), 'Akkam ooltani');
    expect(om.greeting(DateTime(2026, 11, 28, 18)), 'Akkam ooltani');
  });

  testWidgets('VerseCardCreator renders without overflow in Afaan Oromoo on 320px screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final locale = LocaleProvider();
    await locale.setLanguage('om');
    final bible = BibleProvider();

    final verse = Verse(
      bookId: 'JHN',
      bookName: 'WANGEELA YOHANNIS',
      chapter: 1,
      verse: 1,
      text: 'Sagalichi jalqaba waan hundumaa dura ture; sagalichi Waaqayyo bira ture; sagalichi ofii isaa Waaqayyo ture.',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<LocaleProvider>.value(value: locale),
          ChangeNotifierProvider<BibleProvider>.value(value: bible),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.2),
            ),
            child: Scaffold(
              body: VerseCardCreator(
                verse: verse,
                shareText: 'Sagalichi...\n\nWANGEELA YOHANNIS 1:1 · MacQul',
                isDailyVerse: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    void assertNoOverflow(String stage) {
      final err = tester.takeException();
      if (err != null) {
        final msg = err is FlutterError ? err.toStringDeep() : '$err';
        fail('Overflow at $stage:\n$msg');
      }
    }

    assertNoOverflow('initial');
    // Switch through all 4 studio tabs to ensure zero RenderFlex overflows.
    for (final label in ['Qubee', 'Boca', "Qindaa'ina"]) {
      final finder = find.text(label);
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pump(const Duration(milliseconds: 250));
      assertNoOverflow('tab:$label');
    }
  });

  test('Preloaded providers resolve theme and title language synchronously on frame 1', () async {
    SharedPreferences.setMockInitialValues({
      'follow_system_theme': false,
      'theme_preset_id': 'paper',
      'app_ui_language': 'auto',
      'last_translation': 'macqul',
      'last_translation_lang': 'om',
    });
    final prefs = await SharedPreferences.getInstance();
    final theme = ThemeProvider(initialPrefs: prefs);
    final locale = LocaleProvider(initialPrefs: prefs);
    final bible = BibleProvider(initialPrefs: prefs);

    expect(theme.followSystem, isFalse);
    expect(theme.preset.id, 'paper');
    expect(bible.currentTranslation, 'macqul');
    expect(bible.currentLanguageCode, 'om');
    expect(
      AppStrings.forCode(locale.resolve(bible.currentLanguageCode)).appTitle,
      'Macaafa Qulqulluu',
    );
  });

  testWidgets('SettingsScreen toggles Match device theme and theme presets without errors', (tester) async {
    SharedPreferences.setMockInitialValues({
      'follow_system_theme': true,
      'theme_preset_id': 'paper',
      'last_light_theme_id': 'paper',
      'last_dark_theme_id': 'abyssal',
    });
    final prefs = await SharedPreferences.getInstance();
    final themeProvider = ThemeProvider(initialPrefs: prefs);
    final localeProvider = LocaleProvider(initialPrefs: prefs);
    final bibleProvider = BibleProvider(initialPrefs: prefs);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
          ChangeNotifierProvider<BibleProvider>.value(value: bibleProvider),
        ],
        child: Consumer3<ThemeProvider, BibleProvider, LocaleProvider>(
          builder: (_, theme, bible, _, _) => MaterialApp(
            themeMode: theme.themeMode,
            theme: theme.buildTheme(familyMode: bible.familyMode),
            darkTheme: theme.buildDarkTheme(familyMode: bible.familyMode),
            home: const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Toggle Match device theme off, then back on.
    final switchFinder = find.byType(Switch).first;
    await tester.tap(switchFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(themeProvider.followSystem, isFalse);

    await tester.tap(switchFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(themeProvider.followSystem, isTrue);

    // Toggle system brightness light <-> dark while followSystem is true.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Toggle Match device theme off while dark preset/brightness is active.
    await tester.tap(switchFinder);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Open Theme Studio sheet, pick a dark theme, and toggle Match device theme inside the sheet.
    await tester.tap(find.text('Warm Parchment'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final amoledFinder = find.text('AMOLED Obsidian');
    await tester.ensureVisible(amoledFinder);
    await tester.tap(amoledFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(themeProvider.followSystem, isFalse);

    // Toggle system brightness light and tap the Match device theme Switch inside the open sheet.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    final sheetSwitchFinder = find.byType(Switch).last;
    await tester.tap(sheetSwitchFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(themeProvider.followSystem, isTrue);

    tester.platformDispatcher.clearPlatformBrightnessTestValue();
  });

  testWidgets('ThemeData.lerp succeeds across all light and dark preset pairs', (tester) async {
    for (final a in AppTheme.presets) {
      final ta = AppTheme.fromPreset(a, 18);
      for (final b in AppTheme.presets) {
        final tb = AppTheme.fromPreset(b, 18);
        final lerped = ThemeData.lerp(ta, tb, 0.5);
        expect(lerped.colorScheme.primary, isNotNull);
      }
    }
  });

  testWidgets('VerseNoteEditorSheet and MyNotesScreen close and save cleanly without controller dispose error', (tester) async {
    final themeProvider = ThemeProvider();
    final localeProvider = LocaleProvider();
    final bibleProvider = BibleProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
          ChangeNotifierProvider<BibleProvider>.value(value: bibleProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(18),
          home: const MyNotesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap FAB ("New note") to open the study note bottom sheet.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Enter text and tap Cancel to close the modal sheet and pump the exit animation.
    await tester.enterText(find.byType(TextField).last, 'Study insight');
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Open VerseNoteEditorSheet directly and verify save + delete exit cleanly without controller error.
    var savedNote = '';
    var deletedCalled = false;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
          ChangeNotifierProvider<BibleProvider>.value(value: bibleProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(18),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: ctx,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (_) => VerseNoteEditorSheet(
                        reference: 'John 3:16',
                        initialText: 'Initial verse note',
                        hintText: 'Write note',
                        canDelete: true,
                        onSave: (txt) async => savedNote = txt,
                        onDelete: () async => deletedCalled = true,
                      ),
                    );
                  },
                  child: const Text('Open Verse Note'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Verse Note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Updated verse note');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(savedNote, 'Updated verse note');

    await tester.tap(find.text('Open Verse Note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(deletedCalled, isTrue);
  });

  test('Bundled offline fonts support all languages and working UI language list excludes broken options', () async {
    for (final path in const [
      'assets/fonts/NotoSerif-Regular.ttf',
      'assets/fonts/NotoSerif-Italic.ttf',
      'assets/fonts/NotoSerif-Bold.ttf',
      'assets/fonts/NotoSans-Regular.ttf',
      'assets/fonts/NotoSans-Bold.ttf',
      'assets/fonts/NotoSerifEthiopic-Regular.ttf',
      'assets/fonts/NotoSerifEthiopic-Bold.ttf',
      'assets/fonts/NotoSansEthiopic-Regular.ttf',
      'assets/fonts/NotoSansEthiopic-Bold.ttf',
      'assets/fonts/AbyssinicaSIL-Regular.ttf',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }

    final heritage = AppTheme.reading('ethiopic_heritage', fontSize: 18);
    expect(heritage.fontFamily, 'NotoSerifEthiopic');
    expect(heritage.fontFamilyFallback, contains('NotoSerif'));

    final clean = AppTheme.reading('ethiopic_modern', fontSize: 18);
    expect(clean.fontFamily, 'NotoSansEthiopic');
    expect(clean.fontFamilyFallback, contains('NotoSans'));

    final abyssinica = AppTheme.reading('ethiopic_abyssinica', fontSize: 18);
    expect(abyssinica.fontFamily, 'AbyssinicaSIL');
    expect(abyssinica.fontFamilyFallback, contains('NotoSerifEthiopic'));

    expect(
      AppTheme.scriptureScriptFamily(languageCode: 'am', script: 'Ethiopic'),
      'ethiopic',
    );
    expect(
      AppTheme.scriptureScriptFamily(languageCode: 'ti', script: 'Latin/Ethiopic'),
      'ethiopic',
    );
    expect(
      AppTheme.scriptureScriptFamily(languageCode: 'en', script: 'Latin'),
      'latin',
    );
    expect(
      AppTheme.scriptureScriptFamily(languageCode: 'om', script: 'Latin'),
      'latin',
    );
    expect(
      AppTheme.defaultFontIdForScript('ethiopic'),
      'ethiopic_heritage',
    );
    expect(
      AppTheme.fontsForScript('ethiopic').first.category,
      'Ethiopic',
    );
    expect(
      AppTheme.samplePassageForLanguage('am'),
      contains('ቃል'),
    );

    // Every font option provides valid bundled/system fallbacks for both scripts.
    for (final opt in AppTheme.fonts) {
      final style = AppTheme.reading(opt.id, fontSize: 18);
      final combined = <String?>[
        style.fontFamily,
        ...?style.fontFamilyFallback,
      ];
      expect(
        combined.any((f) => f == 'NotoSerif' || f == 'NotoSans' || f == 'serif' || f == 'sans-serif'),
        isTrue,
        reason: opt.id,
      );
    }

    // ThemeProvider reflects selected fontId into ThemeData.textTheme.bodyLarge.
    final tp = ThemeProvider();
    await tp.setFontId('ethiopic_modern');
    expect(tp.buildTheme().textTheme.bodyLarge?.fontFamily, 'NotoSansEthiopic');
    await tp.setFontId('classic');
    expect(tp.buildTheme().textTheme.bodyLarge?.fontFamily, 'NotoSerif');

    // Only working UI language choices appear in supportedOptions.
    final codes = AppStrings.supportedOptions.map((o) => o.code).toList();
    expect(codes, ['auto', 'en', 'am', 'om', 'ti', 'so']);

    // Unsupported legacy language codes normalize back to auto.
    SharedPreferences.setMockInitialValues({'app_ui_language': 'wal'});
    final prefs = await SharedPreferences.getInstance();
    final lp = LocaleProvider(initialPrefs: prefs);
    expect(lp.languageCode, 'auto');
    await lp.setLanguage('grc');
    expect(lp.languageCode, 'auto');
    await lp.setLanguage('om');
    expect(lp.languageCode, 'om');
  });
}
