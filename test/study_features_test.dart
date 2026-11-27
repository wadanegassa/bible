import 'dart:convert';
import 'dart:io';

import 'package:amharicbible/core/l10n/app_strings.dart';
import 'package:amharicbible/core/services/cross_reference_service.dart';
import 'package:amharicbible/core/services/strongs_service.dart';
import 'package:amharicbible/core/theme/app_theme.dart';
import 'package:amharicbible/providers/locale_provider.dart';
import 'package:amharicbible/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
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
    expect(AppStrings.forCode('am').newCovenant, 'ሐዲስ ኪዳን');
    expect(AppStrings.forCode('om').oldCovenant, 'Kakuu Moofaa');
    expect(AppStrings.forCode('om').newCovenant, 'Kakuu Haaraa');
    expect(AppStrings.forCode('ti').newCovenant, 'ሓድሽ ኪዳን');
    expect(AppStrings.forCode('so').oldCovenant, 'Axdigii Hore');

    final locale = LocaleProvider();
    expect(locale.resolve('am'), 'am');
    expect(locale.resolve('om'), 'om');
    expect(AppStrings.supportedOptions.length, greaterThanOrEqualTo(24));
  });

  test('AppTheme reading font options have unique IDs and valid TextStyles', () async {
    expect(AppTheme.fonts.length, greaterThanOrEqualTo(12));
    final ids = <String>{};
    for (final font in AppTheme.fonts) {
      expect(ids.add(font.id), isTrue);
      expect(font.name.isNotEmpty, isTrue);
      expect(font.subtitle.isNotEmpty, isTrue);
      expect(font.category.isNotEmpty, isTrue);
      final style = AppTheme.reading(font.id, fontSize: 18);
      expect(style.fontSize, 18);
      expect(style.height, closeTo(font.lineHeight, 0.001));
    }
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
}
