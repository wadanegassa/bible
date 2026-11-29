import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:amharicbible/core/services/study_pack_service.dart';
import 'package:amharicbible/core/services/verse_study_service.dart';
import 'package:amharicbible/core/theme/app_theme.dart';
import 'package:amharicbible/data/models/bible_models.dart';
import 'package:amharicbible/providers/bible_provider.dart';
import 'package:amharicbible/providers/locale_provider.dart';
import 'package:amharicbible/providers/theme_provider.dart';
import 'package:amharicbible/screens/church_history_screen.dart';
import 'package:amharicbible/screens/plans_screen.dart';
import 'package:amharicbible/widgets/verse_card_creator.dart';
import 'package:amharicbible/widgets/verse_study_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadRealFonts() async {
  Future<void> addFont(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final f = File(p);
      if (f.existsSync()) {
        final bytes = await f.readAsBytes();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
    }
    await loader.load();
  }

  const serifPaths = [
    '/usr/share/fonts/truetype/noto/NotoSerif-Regular.ttf',
    '/usr/share/fonts/truetype/noto/NotoSerif-Bold.ttf',
    '/usr/share/fonts/truetype/noto/NotoSerif-Italic.ttf',
  ];
  const sansPaths = [
    '/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf',
    '/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf',
  ];
  const ethSerifPaths = [
    '/usr/share/fonts/truetype/noto/NotoSerifEthiopic-Regular.ttf',
    '/usr/share/fonts/truetype/noto/NotoSerifEthiopic-Bold.ttf',
  ];
  const ethSansPaths = [
    '/usr/share/fonts/truetype/noto/NotoSansEthiopic-Regular.ttf',
    '/usr/share/fonts/truetype/noto/NotoSansEthiopic-Bold.ttf',
  ];

  await addFont(AppTheme.serif().fontFamily ?? 'Literata', serifPaths);
  await addFont('Literata', serifPaths);
  await addFont('serif', serifPaths);
  await addFont(AppTheme.sans().fontFamily ?? 'Inter', sansPaths);
  await addFont('Inter', sansPaths);
  await addFont('Roboto', sansPaths);
  await addFont('sans-serif', sansPaths);
  await addFont('NotoSerifEthiopic_regular', ethSerifPaths);
  await addFont('NotoSerifEthiopic', ethSerifPaths);
  await addFont('NotoSansEthiopic_regular', ethSansPaths);
  await addFont('NotoSansEthiopic', ethSansPaths);

  await addFont('packages/lucide_icons/lucide', [
    '/home/pro/.pub-cache/hosted/pub.dev/lucide_icons-0.257.0/assets/lucide.ttf',
  ]);
  await addFont('MaterialIcons', [
    '/home/pro/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

Future<void> _capture(
  WidgetTester tester,
  GlobalKey key,
  String outPath,
) async {
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 2.0);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    final file = File(outPath);
    file.parent.createSync(recursive: true);
    await file.writeAsBytes(bd!.buffer.asUint8List());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUpAll(() async {
    runZonedGuarded(() {
      AppTheme.serif();
      AppTheme.sans();
    }, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });

  testWidgets('Capture fresh Light-theme screenshots of newest features', (tester) async {
    await tester.runAsync(_loadRealFonts);
    tester.view.physicalSize = const Size(390, 763);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      'follow_system_theme': false,
      'theme_preset_id': 'paper',
      'app_ui_language': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final themeProvider = ThemeProvider(initialPrefs: prefs);
    final localeProvider = LocaleProvider(initialPrefs: prefs);
    final bibleProvider = BibleProvider(initialPrefs: prefs);
    await tester.runAsync(() async {
      await StudyPackService.instance.init();
      await StudyPackService.instance.installFromLocalAssetsFolder();
      await VerseStudyService.instance.getExplanation('JHN', 3, 16);
      await VerseStudyService.instance.getChurchFathers('JHN', 3, 16);
      await VerseStudyService.instance.getWordDictionary('JHN', 3, 16);
    });

    final john316 = Verse(
      bookId: 'JHN',
      bookName: 'John',
      chapter: 3,
      verse: 16,
      text:
          'For God so loved the world, that he gave his only begotten Son, that whosoever believeth in him should not perish, but have everlasting life.',
      highlightColor: '#FFF5E199',
    );

    Widget wrap(GlobalKey key, Widget child) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
          ChangeNotifierProvider<BibleProvider>.value(value: bibleProvider),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.fromPreset(AppTheme.presetById('paper'), 18),
          home: RepaintBoundary(key: key, child: child),
        ),
      );
    }

    // 1. Story Card Studio (Daily Verse Editor)
    final kStory = GlobalKey();
    await tester.pumpWidget(wrap(
      kStory,
      Scaffold(
        body: SafeArea(
          child: VerseCardCreator(
            verse: john316,
            shareText: '${john316.text}\n\nJohn 3:16 · KJV',
            isDailyVerse: true,
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _capture(tester, kStory, 'play_store_assets/shots/shot_story_studio.png');

    // 2. Deep Verse Study Sheet (Explanations / Church Fathers / Strongs)
    final kStudy = GlobalKey();
    await tester.pumpWidget(wrap(
      kStudy,
      Scaffold(
        body: SizedBox.expand(
          child: VerseStudySheet(
            verse: john316,
            translationShort: 'NASV',
            translationId: 'nasv',
            initialTab: 0,
          ),
        ),
      ),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 900)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _capture(tester, kStudy, 'play_store_assets/shots/shot_study_sheet.png');

    // 3. Church History & Doctrine Explorer
    final kHistory = GlobalKey();
    await tester.pumpWidget(wrap(kHistory, const ChurchHistoryScreen()));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 700)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _capture(tester, kHistory, 'play_store_assets/shots/shot_church_history.png');

    // 4. Custom Reading Plans
    final kPlans = GlobalKey();
    await tester.pumpWidget(wrap(kPlans, PlansScreen(onOpenReader: () {})));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _capture(tester, kPlans, 'play_store_assets/shots/shot_plans.png');
  });
}
