import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/bible_provider.dart';
import '../../providers/locale_provider.dart';

class AppLanguageOption {
  final String code;
  final String name;
  final String nativeName;

  const AppLanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
  });
}

class AppStrings {
  final String lang;

  const AppStrings._(this.lang);

  static const List<AppLanguageOption> supportedOptions = [
    AppLanguageOption(code: 'auto', name: 'Auto (Follow Bible Version)', nativeName: 'Auto'),
    AppLanguageOption(code: 'en', name: 'English', nativeName: 'English'),
    AppLanguageOption(code: 'am', name: 'Amharic', nativeName: 'አማርኛ'),
    AppLanguageOption(code: 'om', name: 'Afaan Oromoo', nativeName: 'Afaan Oromoo'),
    AppLanguageOption(code: 'ti', name: 'Tigrigna', nativeName: 'ትግርኛ'),
    AppLanguageOption(code: 'so', name: 'Somali', nativeName: 'Soomaali'),
    AppLanguageOption(code: 'sid', name: 'Sidaamu Afoo', nativeName: 'Sidaamu Afoo'),
    AppLanguageOption(code: 'wal', name: 'Wolaytta', nativeName: 'Wolaytta'),
    AppLanguageOption(code: 'hdy', name: 'Hadiyyisa', nativeName: 'Hadiyyisa'),
    AppLanguageOption(code: 'dwr', name: 'Dawro', nativeName: 'Dawro'),
    AppLanguageOption(code: 'gmv', name: 'Gamo', nativeName: 'Gamo'),
    AppLanguageOption(code: 'gof', name: 'Gofa', nativeName: 'Gofa'),
    AppLanguageOption(code: 'alw', name: "Alaba-K'abeena", nativeName: "Alaba-K'abeena"),
    AppLanguageOption(code: 'bsw', name: 'Baiso', nativeName: 'Baiso'),
    AppLanguageOption(code: 'bwo', name: 'Borna', nativeName: 'Borna'),
    AppLanguageOption(code: 'gyl', name: 'Gayil', nativeName: 'Gayil'),
    AppLanguageOption(code: 'amf', name: 'Hamer-Banna', nativeName: 'Hamer-Banna'),
    AppLanguageOption(code: 'mdy', name: 'Maale', nativeName: 'Maale'),
    AppLanguageOption(code: 'mfx', name: 'Melo', nativeName: 'Melo'),
    AppLanguageOption(code: 'nus', name: 'Nuer', nativeName: 'Nuer'),
    AppLanguageOption(code: 'oyd', name: 'Oyda', nativeName: 'Oyda'),
    AppLanguageOption(code: 'jnj', name: 'Yemsa', nativeName: 'Yemsa'),
    AppLanguageOption(code: 'la', name: 'Latin', nativeName: 'Latina'),
    AppLanguageOption(code: 'grc', name: 'Ancient Greek', nativeName: 'Ἑλληνικά'),
    AppLanguageOption(code: 'hbo', name: 'Biblical Hebrew', nativeName: 'עברית'),
  ];

  static AppStrings of(BuildContext context, {String? overrideCode}) {
    final locale = context.watch<LocaleProvider>();
    final bible = context.watch<BibleProvider>();
    final code = overrideCode ?? locale.resolve(bible.currentVersion?.languageCode);
    return AppStrings._(code);
  }

  static AppStrings read(BuildContext context, {String? overrideCode}) {
    final locale = context.read<LocaleProvider>();
    final bible = context.read<BibleProvider>();
    final code = overrideCode ?? locale.resolve(bible.currentVersion?.languageCode);
    return AppStrings._(code);
  }

  static AppStrings forCode(String? code) => AppStrings._(code ?? 'en');

  String _pick(Map<String, String> map, String fallback) =>
      map[lang] ?? fallback;

  // --- App & Navigation ---
  String get appTitle => _pick({
        'am': 'መጽሐፍ ቅዱስ',
        'om': 'Kitaaba Qulqulluu',
        'ti': 'መጽሓፍ ቅዱስ',
        'so': 'Kitaabka Quduuska ah',
        'la': 'Biblia Sacra',
        'grc': 'Ἁγία Γραφή',
        'hbo': 'כתבי הקודש',
        'wal': 'Geeshsha Maxaafaa',
        'sid': 'Qullaawa Maxaafa',
        'hdy': 'Keesammi Kitaaba',
        'gmv': 'Geeshsha Maxaafa',
      }, 'Holy Bible');

  String get byLiq => 'by LIQ';

  String get booksAndChapters => _pick({
        'am': 'መጻሕፍትና ምዕራፎች',
        'om': 'Kitaabotaafi Boqonnaawwan',
        'ti': 'መጻሕፍትን ምዕራፋትን',
        'so': 'Kutubta iyo Cutubyada',
        'la': 'Libri et Capita',
        'grc': 'Βιβλία καὶ Κεφάλαια',
        'hbo': 'ספרים ופרקים',
      }, 'Books & Chapters');

  String get searchBooksHint => _pick({
        'am': 'መጽሐፍ ፈልግ…',
        'om': 'Kitaaba barbaadi…',
        'ti': 'መጽሓፍ ድለይ…',
        'so': 'Raadi kitaab…',
        'la': 'Quaere libros…',
      }, 'Search books…');

  String get noBooksMatch => _pick({
        'am': 'ምንም መጽሐፍ አልተገኘም',
        'om': 'Kitaabni hin argamne',
        'ti': 'መጽሓፍ ኣይተረኽበን',
        'so': 'Kitaab lama helin',
      }, 'No books match');

  String get oldCovenant => _pick({
        'am': 'ብሉይ ኪዳን',
        'om': 'Kakuu Moofaa',
        'ti': 'ብሉይ ኪዳን',
        'so': 'Axdigii Hore',
        'la': 'Vetus Testamentum',
        'grc': 'Παλαιὰ Διαθήκη',
        'hbo': 'הברית הישנה',
        'wal': 'Karetta Caaqquwaa',
        'dwr': 'Karetta Caaqquwaa',
        'gmv': 'Karetha Caaqo',
        'gof': 'Karetha Caaqo',
        'sid': 'Hundi Gondooro',
        'hdy': "Mosir Hud'il Matafe",
      }, 'Old Covenant');

  String get newCovenant => _pick({
        'am': 'ሐዲስ ኪዳን',
        'om': 'Kakuu Haaraa',
        'ti': 'ሓድሽ ኪዳን',
        'so': 'Axdigii Cusub',
        'la': 'Novum Testamentum',
        'grc': 'Καινὴ Διαθήκη',
        'hbo': 'הברית החדשה',
        'wal': 'Ooratta Caaqquwaa',
        'dwr': 'Ooratha Caaquwaa',
        'gmv': 'Ooratha Caaqo',
        'gof': 'Ooratha Caaqo',
        'sid': 'Haaro Gondooro',
        'hdy': "Harech Hud'il Matafe",
      }, 'New Covenant');

  String get deuterocanon => _pick({
        'am': 'መጻሕፍተ ቀኖና',
        'om': 'Kitaabota Dabalataa',
        'ti': 'መጻሕፍተ ቀኖና',
        'so': 'Kutubta Kale',
        'la': 'Deuterocanonici',
        'grc': 'Ἀπόκρυφα',
      }, 'Deuterocanon');

  String chaptersCount(int count) {
    switch (lang) {
      case 'am':
        return '$count ምዕራፎች';
      case 'om':
        return 'Boqonnaa $count';
      case 'ti':
        return '$count ምዕራፋት';
      case 'so':
        return '$count cutub';
      case 'la':
        return '$count capita';
      default:
        return '$count ${count == 1 ? 'chapter' : 'chapters'}';
    }
  }

  String chapterBadge(int? ch) {
    if (ch == null) return '';
    switch (lang) {
      case 'am':
        return 'ምዕ. $ch';
      case 'om':
        return 'Boq. $ch';
      case 'ti':
        return 'ምዕ. $ch';
      case 'so':
        return 'Cut. $ch';
      default:
        return 'Ch. $ch';
    }
  }

  // --- Menu items ---
  String get menuToday => _pick({
        'am': 'ዛሬ',
        'om': "Har'a",
        'ti': 'ሎሚ',
        'so': 'Maanta',
        'la': 'Hodie',
      }, 'Today');

  String get menuMyNotes => _pick({
        'am': 'ማስታወሻዎቼ',
        'om': 'Yaadannoo Koo',
        'ti': 'መዘኻኸርታተይ',
        'so': 'Qoraalladayda',
        'la': 'Notae Meae',
      }, 'My Notes');

  String get menuSaved => _pick({
        'am': 'የተቀመጡና ማድመቂያዎች',
        'om': "Kan Olkaa'aman",
        'ti': 'ዝተዓቀቡ',
        'so': 'La Kaydiyay',
        'la': 'Servata',
      }, 'Saved & Highlights');

  String get menuStrongs => _pick({
        'am': 'የስትሮንግ መዝገበ ቃላት',
        'om': 'Kuusaa Jechoota Strong',
        'ti': 'መዝገበ ቃላት ስትሮንግ',
        'so': 'Qaamuuska Strong',
      }, "Strong's Dictionary");

  String get menuPlans => _pick({
        'am': 'የንባብ እቅዶች',
        'om': 'Karoora Dubbisaa',
        'ti': 'መደብ ንባብ',
        'so': 'Qorshaha Akhriska',
      }, 'Reading Plans');

  String get menuReminders => _pick({
        'am': 'ማስታወሻ ደወሎች',
        'om': 'Yaadachiistuu',
        'ti': 'መዘኻኸሪ',
        'so': 'Xasuusin',
      }, 'Reminders');

  String get menuLibrary => _pick({
        'am': 'የመጽሐፍ ቅዱስ ቤተ መጻሕፍት',
        'om': 'Mana Kitaabaa',
        'ti': 'ቤተ መጻሕፍቲ',
        'so': 'Maktabadda Kitaabka',
      }, 'Bible Library');

  String get menuSettings => _pick({
        'am': 'ቅንብሮች',
        'om': "Qindaa'ina",
        'ti': 'ምቅናዕ',
        'so': 'Dejinta',
        'la': 'Optiones',
      }, 'Settings');

  String get menuShareApp => _pick({
        'am': 'መተግበሪያውን አጋራ',
        'om': 'Appii Qoodi',
        'ti': 'መተግበሪ ኣካፍል',
        'so': 'La Wadaag App-ka',
      }, 'Share App');

  // --- Home & Reader ---
  String get parallelReading => _pick({
        'am': 'ጎን ለጎን ንባብ',
        'om': 'Dubbisa Cinaa',
        'ti': 'ጎድኒ ንጎድኒ ንባብ',
        'so': 'Akhris Isbarbar-dhig',
      }, 'Parallel reading');

  String get search => _pick({
        'am': 'ፈልግ',
        'om': 'Barbaadi',
        'ti': 'ድለይ',
        'so': 'Raadi',
      }, 'Search');

  String get previousChapter => _pick({
        'am': 'ቀዳሚ ምዕራፍ',
        'om': 'Boqonnaa Darbe',
        'ti': 'ዝሓለፈ ምዕራፍ',
        'so': 'Cutubkii Hore',
      }, 'Previous chapter');

  String get nextChapter => _pick({
        'am': 'ቀጣይ ምዕራፍ',
        'om': 'Boqonnaa Itti Aanu',
        'ti': 'ዝቕጽል ምዕራፍ',
        'so': 'Cutubka Xiga',
      }, 'Next chapter');

  String get chooseBookChapter => _pick({
        'am': 'መጽሐፍና ምዕራፍ ይምረጡ',
        'om': 'Kitaabaafi Boqonnaa Filadhu',
        'ti': 'መጽሓፍን ምዕራፍን ምረጽ',
        'so': 'Dooro Kitaab & Cutub',
      }, 'Choose book & chapter');

  String get openingBible => _pick({
        'am': 'መጽሐፍ ቅዱስ በመክፈት ላይ…',
        'om': 'Kitaaba Qulqulluu banaa jira…',
        'ti': 'መጽሓፍ ቅዱስ ይኽፈት ኣሎ…',
        'so': 'Kitaabka ayaa furmaya…',
      }, 'Opening Bible…');

  String get moreBibles => _pick({
        'am': 'ተጨማሪ መጻሕፍት',
        'om': 'Kitaabota Dabalataa',
        'ti': 'ተወሳኺ መጽሓፍቲ',
        'so': 'Kitaabbo Dheeraad ah',
      }, 'More Bibles');

  String get changeVersion => _pick({
        'am': 'ትርጉም ቀይር',
        'om': 'Hiika Jijjiiri',
        'ti': 'ትርጉም ቀይር',
        'so': 'Beddel Turjumaadda',
      }, 'Change version');

  String get independentReading => _pick({
        'am': 'ራሱን የቻለ ንባብ',
        'om': 'Dubbisa Of Danda’e',
        'ti': 'ብውልቂ ምንባብ',
        'so': 'Akhris Madaxbannaan',
      }, 'Independent reading');

  String get prevShort => _pick({
        'am': 'ቀዳሚ',
        'om': 'Darbe',
        'ti': 'ቀዳማይ',
        'so': 'Hore',
      }, 'Prev');

  String get nextShort => _pick({
        'am': 'ቀጣይ',
        'om': 'Itti Aanu',
        'ti': 'ዝቕጽል',
        'so': 'Xiga',
      }, 'Next');

  // --- Verse Actions & Cross References ---
  String get crossReferences => _pick({
        'am': 'ተዛማጅ ጥቅሶች',
        'om': 'Caqasoota Walqabatan',
        'ti': 'ተዛመድቲ ጥቕስታት',
        'so': 'Tixraacyada Isweydaarka',
      }, 'Cross References');

  String get save => _pick({
        'am': 'አስቀምጥ',
        'om': "Olkaa'i",
        'ti': 'ዓቅብ',
        'so': 'Kaydi',
      }, 'Save');

  String get savedLabel => _pick({
        'am': 'ተቀምጧል',
        'om': "Olkaa'ame",
        'ti': 'ተዓቂቡ',
        'so': 'La Kaydiyay',
      }, 'Saved');

  String get note => _pick({
        'am': 'ማስታወሻ',
        'om': 'Yaadannoo',
        'ti': 'መዘኻኸሪ',
        'so': 'Qoraal',
      }, 'Note');

  String get refs => _pick({
        'am': 'ማጣቀሻ',
        'om': 'Caqasa',
        'ti': 'መወከሲ',
        'so': 'Tixraac',
      }, 'Refs');

  String get compare => _pick({
        'am': 'አነጻጽር',
        'om': 'Walbira Qabi',
        'ti': 'ኣነጻጽር',
        'so': 'Isbarbar-dhig',
      }, 'Compare');

  String get copy => _pick({
        'am': 'ቅዳ',
        'om': 'Garagalchi',
        'ti': 'ቅዳሕ',
        'so': 'Nuqul',
      }, 'Copy');

  String get share => _pick({
        'am': 'አጋራ',
        'om': 'Qoodi',
        'ti': 'ኣካፍል',
        'so': 'Wadaag',
      }, 'Share');

  String get cancel => _pick({
        'am': 'ተው',
        'om': 'Dhiisi',
        'ti': 'ስረዝ',
        'so': 'Jooji',
      }, 'Cancel');

  String get delete => _pick({
        'am': 'አጥፋ',
        'om': 'Haqi',
        'ti': 'ደምስስ',
        'so': 'Tirtir',
      }, 'Delete');

  String get verseCopied => _pick({
        'am': 'ጥቅሱ ተቀድቷል',
        'om': 'Caqasichi garagalfameera',
        'ti': 'ጥቕሲ ተቐዲሑ',
        'so': 'Aayadda waa la koobiyeeyay',
      }, 'Verse copied');

  // --- Settings ---
  String get settings => menuSettings;
  String get appLanguageLabel => _pick({
        'am': 'የመተግበሪያ ቋንቋ',
        'om': 'Afaan Appii',
        'ti': 'ቋንቋ መተግበሪ',
        'so': 'Luqadda App-ka',
      }, 'App language');

  String get languageSection => _pick({
        'am': 'ቋንቋ',
        'om': 'Afaan',
        'ti': 'ቋንቋ',
        'so': 'Luqadda',
      }, 'Language');

  String get themesSection => _pick({
        'am': 'ገጽታዎች',
        'om': 'Bifaafi Halluu',
        'ti': 'መልክዕ',
        'so': 'Muuqaallada',
      }, 'Themes');

  String get readingSection => _pick({
        'am': 'ንባብ',
        'om': 'Dubbisa',
        'ti': 'ንባብ',
        'so': 'Akhris',
      }, 'Reading');

  String get textSize => _pick({
        'am': 'የጽሑፍ መጠን',
        'om': 'Guddina Barreeffamaa',
        'ti': 'መጠን ጽሑፍ',
        'so': 'Cabbirka Qoraalka',
      }, 'Text size');

  String get fontFamily => _pick({
        'am': 'የፊደል ዓይነት',
        'om': 'Gosa Qubee',
        'ti': 'ዓይነት ፊደል',
        'so': 'Nooca Farta',
      }, 'Reading font');

  String get quickDarkMode => _pick({
        'am': 'ጨለማ ገጽታ',
        'om': 'Haala Dukkanaa',
        'ti': 'ጸሊም ገጽታ',
        'so': 'Habka Madow',
      }, 'Quick dark mode');

  String get matchSystemTheme => _pick({
        'am': 'የስልኩን ገጽታ ተከተል',
        'om': 'Bifa Bilbilaa Hordofi',
        'ti': 'መልክዕ ስልኪ ሰዓብ',
        'so': 'Raac Habka Taleefanka',
      }, 'Match device theme');

  String get familyMode => _pick({
        'am': 'የቤተሰብ ሁነታ',
        'om': 'Haala Maatii',
        'ti': 'ናይ ስድራቤት ኩነታት',
        'so': 'Habka Qoyska',
      }, 'Family mode');

  String get familyModeSub => _pick({
        'am': 'ለጋራ ንባብ ትልቅ ጽሑፍ',
        'om': 'Barreeffama guddaa waliin dubbisuuf',
        'ti': 'ብሓባር ንምንባብ ዓቢ ጽሑፍ',
        'so': 'Qoraal weyn oo wadajir loo akhriyo',
      }, 'Larger text for reading together');

  String get dailyReadingSection => _pick({
        'am': 'ዕለታዊ ንባብ',
        'om': 'Dubbisa Guyyaa',
        'ti': 'መዓልታዊ ንባብ',
        'so': 'Akhriska Maalinlaha',
      }, 'Daily reading');

  String get librarySection => _pick({
        'am': 'ቤተ መጻሕፍት',
        'om': 'Mana Kitaabaa',
        'ti': 'ቤተ መጻሕፍቲ',
        'so': 'Maktabadda',
      }, 'Library');

  String get aboutSection => _pick({
        'am': 'ስለ መተግበሪያው',
        'om': "Waa'ee Appii",
        'ti': 'ብዛዕባ መተግበሪ',
        'so': 'Ku Saabsan',
      }, 'About');

  // --- Today Screen ---
  String greeting(DateTime now) {
    if (now.hour < 12) {
      return _pick({
        'am': 'እንደምን አደሩ',
        'om': 'Akkam bultan',
        'ti': 'ከመይ ሓዲርኩም',
        'so': 'Subax wanaagsan',
      }, 'Good morning');
    }
    if (now.hour < 17) {
      return _pick({
        'am': 'እንደምን ዋሉ',
        'om': 'Akkam ooltan',
        'ti': 'ከመይ ውዒልኩም',
        'so': 'Galab wanaagsan',
      }, 'Good afternoon');
    }
    return _pick({
      'am': 'እንደምን አመሹ',
      'om': 'Akkam galgaltan',
      'ti': 'ከመይ ኣምሲኹም',
      'so': 'Habeen wanaagsan',
    }, 'Good evening');
  }

  String get verseOfTheDay => _pick({
        'am': 'የዕለቱ ጥቅስ',
        'om': 'Caqasa Guyyaa',
        'ti': 'ጥቕሲ መዓልቲ',
        'so': 'Aayadda Maanta',
      }, 'Verse of the day');

  String get readChapter => _pick({
        'am': 'ምዕራፉን አንብብ',
        'om': 'Boqonnaa dubbisi',
        'ti': 'ምዕራፍ ኣንብብ',
        'so': 'Akhri cutubka',
      }, 'Read chapter');

  String get pickUpWhereLeft => _pick({
        'am': 'ካቆሙበት ይቀጥሉ',
        'om': 'Bakka dhaabderraa itti fufi',
        'ti': 'ካብ ዝተረፈ ቀጽል',
        'so': 'Ka sii wad halkii aad maraysay',
      }, 'Pick up where you left off');

  String get recentlyRead => _pick({
        'am': 'በቅርብ የተነበቡ',
        'om': 'Dhihootti kan dubbifaman',
        'ti': 'ኣብ ቀረባ ዝተነበቡ',
        'so': 'Dhawaan la akhriyay',
      }, 'Recently read');

  // --- Saved / Notes / Strongs / Plans / Reminders / Search ---
  String get bookmarks => _pick({
        'am': 'ዕልባቶች',
        'om': 'Mallattoolee',
        'ti': 'ዕልባታት',
        'so': 'Calaamadaha',
      }, 'Bookmarks');

  String get highlights => _pick({
        'am': 'ማድመቂያዎች',
        'om': 'Calalliiwwan',
        'ti': 'ዝተደመቑ',
        'so': 'Iftiiminta',
      }, 'Highlights');

  String get notesLabel => _pick({
        'am': 'ማስታወሻዎች',
        'om': 'Yaadannoowwan',
        'ti': 'መዘኻኸሪታት',
        'so': 'Qoraallada',
      }, 'Notes');

  String get verseNotes => _pick({
        'am': 'የጥቅስ ማስታወሻዎች',
        'om': 'Yaadannoo Caqasaa',
        'ti': 'መዘኻኸሪ ጥቕሲ',
        'so': 'Qoraallada Aayadaha',
      }, 'Verse Notes');

  String get studyNotes => _pick({
        'am': 'የጥናት ማስታወሻዎች',
        'om': 'Yaadannoo Qo’annaa',
        'ti': 'መዘኻኸሪ መጽናዕቲ',
        'so': 'Qoraallada Waxbarashada',
      }, 'Study Notes');

  String get newNote => _pick({
        'am': 'አዲስ ማስታወሻ',
        'om': 'Yaadannoo Haaraa',
        'ti': 'ሓድሽ መዘኻኸሪ',
        'so': 'Qoraal Cusub',
      }, 'New Note');

  String get searchBibleHint => _pick({
        'am': 'በመጽሐፍ ቅዱስ ውስጥ ፈልግ',
        'om': 'Kitaaba Qulqulluu keessaa barbaadi',
        'ti': 'ኣብ መጽሓፍ ቅዱስ ድለይ',
        'so': 'Ka raadi Kitaabka',
      }, 'Search the Bible');

  String get readingPlansSubtitle => _pick({
        'am': 'በቀን አንድ ምዕራፍ በራስዎ ፍጥነት።',
        'om': 'Guyyaatti boqonnaa tokko, suuta keetiin.',
        'ti': 'ኣብ መዓልቲ ሓደ ምዕራፍ ብናትካ ፍጥነት።',
        'so': 'Hal cutub maalintii, xawaarahaaga.',
      }, 'One chapter a day, at your own pace.');

  String get librarySubtitle => _pick({
        'am': 'ሦስቱ መጻሕፍት አብረው ተጭነዋል። ተጨማሪ ከመስመር ውጭ ያክሉ።',
        'om': 'Kitaabonni sadii dursa keessa jiru. Dabalataa toora alaatiif fe’adhu.',
        'ti': 'ሰለስተ መጻሕፍቲ ኣቐዲሞም ኣለዉ። ተወሳኺ ካብ መስመር ወጻኢ ወስኽ።',
        'so': 'Saddex kitaab ayaa horay ugu jira. Ku dar kuwo kale oo offline ah.',
      }, 'Three Bibles are built in. Add more for offline reading.');

  String get remindersSubtitle => _pick({
        'am': 'ዕለታዊ የንባብ ልማድ ይገንቡ።',
        'om': 'Barmoota dubbisa guyyaa guyyaa ijaarradhu.',
        'ti': 'መዓልታዊ ልምዲ ንባብ ህነጽ።',
        'so': 'Dhis caado maalinle ah oo akhriska Kitaabka.',
      }, 'Build a steady daily rhythm in Scripture.');

  String get focusMode => _pick({
        'am': 'ሙሉ ማያ ንባብ',
        'om': 'Dubbisa Guutuu',
        'ti': 'ምሉእ ስክሪን ንባብ',
        'so': 'Akhris Buuxa',
      }, 'Focus Reading');

  String get showControls => _pick({
        'am': 'መቆጣጠሪያዎችን አሳይ',
        'om': 'To’annoo Agarsiisi',
        'ti': 'መቆጻጸሪ ኣርኢ',
        'so': 'Muuji Xakamaynta',
      }, 'Show Controls');
}
