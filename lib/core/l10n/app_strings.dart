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
  ];

  static const Set<String> _workingUiCodes = {'auto', 'en', 'am', 'om', 'ti', 'so'};

  /// Normalizes saved/selected UI language codes to a working option.
  static String normalizeUiCode(String? code) =>
      code != null && _workingUiCodes.contains(code) ? code : 'auto';

  static AppStrings of(BuildContext context, {String? overrideCode}) {
    final locale = context.watch<LocaleProvider>();
    final bible = context.watch<BibleProvider>();
    final code = overrideCode ?? locale.resolve(bible.currentLanguageCode);
    return AppStrings._(code);
  }

  static AppStrings read(BuildContext context, {String? overrideCode}) {
    final locale = context.read<LocaleProvider>();
    final bible = context.read<BibleProvider>();
    final code = overrideCode ?? locale.resolve(bible.currentLanguageCode);
    return AppStrings._(code);
  }

  static AppStrings forCode(String? code) => AppStrings._(code ?? 'en');

  String _pick(Map<String, String> map, String fallback) =>
      map[lang] ?? fallback;

  // --- App & Navigation ---
  String get appTitle => _pick({
        'am': 'መጽሐፍ ቅዱስ',
        'om': 'Macaafa Qulqulluu',
        'ti': 'መጽሓፍ ቅዱስ',
        'so': 'Kitaabka Quduuska ah',
        'la': 'Biblia Sacra',
        'grc': 'Ἁγία Γραφή',
        'hbo': 'כתבי הקודש',
        'wal': 'Geeshsha Maxaafaa',
        'dwr': 'Geeshsha Maxaafaa',
        'gmv': 'Geeshsha Maxaafaa',
        'gof': 'Geeshsha Maxaafaa',
        'sid': 'Qullaawa Maxaafa',
        'hdy': 'Keesammi Kitaaba',
        'mdy': 'ፆኦሲ ማፃኣፔ',
        'nus': 'Thok Nath',
      }, 'Holy Bible');

  String get byLiq => 'by LIQ';

  String get booksAndChapters => _pick({
        'am': 'መጻሕፍትና ምዕራፎች',
        'om': 'Macaafotaa fi Boqonnaawwan',
        'ti': 'መጻሕፍትን ምዕራፋትን',
        'so': 'Kutubta iyo Cutubyada',
        'la': 'Libri et Capita',
        'grc': 'Βιβλία καὶ Κεφάλαια',
        'hbo': 'ספרים ופרקים',
      }, 'Books & Chapters');

  String get searchBooksHint => _pick({
        'am': 'መጽሐፍ ፈልግ…',
        'om': 'Macaafa barbaadi…',
        'ti': 'መጽሓፍ ድለይ…',
        'so': 'Raadi kitaab…',
        'la': 'Quaere libros…',
        'grc': 'Ζήτει βιβλία…',
        'hbo': 'חפש ספר…',
      }, 'Search books…');

  String get noBooksMatch => _pick({
        'am': 'ምንም መጽሐፍ አልተገኘም',
        'om': 'Macaafni hin argamne',
        'ti': 'መጽሓፍ ኣይተረኽበን',
        'so': 'Kitaab lama helin',
        'la': 'Nulli libri inventi sunt',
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
        'am': 'አዲስ ኪዳን',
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
        'mfx': 'Ooratta Caaqquwaa',
        'oyd': 'Ooratta Caaqquwaa',
        'jnj': 'Ooratta Caaqquwaa',
        'bsw': 'Kakuu Haaraa',
        'bwo': 'Kakuu Haaraa',
        'amf': 'Kakuu Haaraa',
        'sid': 'Haaro Gondooro',
        'hdy': "Harech Hud'il Matafe",
        'alw': 'አዲስ ኪዳን',
        'gyl': 'አዲስ ኪዳን',
      }, 'New Covenant');

  String get deuterocanon => _pick({
        'am': 'መጻሕፍተ ቀኖና',
        'om': 'Macaafota Dabalataa',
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
      case 'grc':
        return '$count κεφάλαια';
      case 'hbo':
        return '$count פרקים';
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
      case 'la':
        return 'Cap. $ch';
      default:
        return 'Ch. $ch';
    }
  }

  String chapterTitle(int? ch) {
    if (ch == null) return '';
    switch (lang) {
      case 'am':
        return 'ምዕራፍ $ch';
      case 'om':
        return 'Boqonnaa $ch';
      case 'ti':
        return 'ምዕራፍ $ch';
      case 'so':
        return 'Cutubka $ch';
      case 'la':
        return 'Caput $ch';
      case 'grc':
        return 'Κεφάλαιον $ch';
      case 'hbo':
        return 'פרק $ch';
      default:
        return 'Chapter $ch';
    }
  }

  String yearEra(int year) {
    if (year < 0) {
      final y = -year;
      switch (lang) {
        case 'am':
        case 'ti':
          return '$y ዓ.ዓ';
        case 'om':
          return '$y Dh.K.D.';
        case 'so':
          return '$y CH';
        default:
          return '$y BC';
      }
    }
    switch (lang) {
      case 'am':
      case 'ti':
        return '$year ዓ.ም';
      case 'om':
        return '$year Dh.K.B.';
      case 'so':
        return '$year MD';
      default:
        return 'AD $year';
    }
  }

  // --- Menu items ---
  String get menuRead => _pick({
        'am': 'አንብብ',
        'om': 'Dubbisi',
        'ti': 'ኣንብብ',
        'so': 'Akhri',
        'la': 'Lege',
      }, 'Read');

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
        'am': 'የተቀመጡ ጥቅሶች',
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
        'la': 'Lexicon Strong',
      }, "Strong's Dictionary");

  String get menuPlans => _pick({
        'am': 'የንባብ ዕቅዶች',
        'om': 'Karoora Dubbisaa',
        'ti': 'መደብ ንባብ',
        'so': 'Qorshaha Akhriska',
        'la': 'Consilia Lectionis',
      }, 'Reading Plans');

  String get menuReminders => _pick({
        'am': 'ዕለታዊ ማስታወሻ',
        'om': 'Yaadachiistuu',
        'ti': 'መዘኻኸሪ',
        'so': 'Xasuusin',
      }, 'Reminders');

  String get menuLibrary => _pick({
        'am': 'የመጽሐፍ ቅዱስ ቤተ መጻሕፍት',
        'om': 'Mana Macaafaa',
        'ti': 'ቤተ መጻሕፍቲ',
        'so': 'Maktabadda Kitaabka',
        'la': 'Bibliotheca',
      }, 'Bible Library');

  String get menuChurchHistory => _pick({
        'am': 'የቤተ ክርስቲያን ትምህርት እና ታሪክ',
        'om': 'Seenaa fi Barsiisa Waldaa',
        'ti': 'ታሪኽን ትምህርትን ቤተ ክርስቲያን',
        'so': 'Taariikhda & Caqiidada Kaniisadda',
        'la': 'Historia et Doctrina Ecclesiae',
      }, 'Church History & Doctrine');

  String get verseExplanation => _pick({
        'am': 'ማብራሪያ',
        'om': 'Ibsa Caqasaa',
        'ti': 'መብርሂ',
        'so': 'Sharaxaad',
        'la': 'Expositio',
      }, 'Explanation');

  String get churchFathers => _pick({
        'am': 'የቀድሞ አባቶች',
        'om': 'Abbootii Waldaa',
        'ti': 'ቀዳሞት ኣቦታት',
        'so': 'Aabayaashii Hore',
        'la': 'Patres Ecclesiae',
      }, 'Church Fathers');

  String get wordDictionary => _pick({
        'am': 'መዝገበ ቃላት',
        'om': 'Galmee Jechootaa',
        'ti': 'መዝገበ ቃላት',
        'so': 'Qaamuus',
        'la': 'Lexicon',
      }, 'Dictionary');

  String get studyAndFathers => _pick({
        'am': 'ማብራሪያ፣ አባቶች እና መዝገበ ቃላት',
        'om': 'Ibsa, Abbootii fi Galmee Jechootaa',
        'ti': 'መብርሂ፣ ኣቦታትን መዝገበ ቃላትን',
        'so': 'Sharaxaad, Aabayaal & Qaamuus',
        'la': 'Expositio, Patres et Lexicon',
      }, 'Explain, Fathers & Dictionary');

  String get bookOverviewLabel => _pick({
        'am': 'የመጽሐፉ አጠቃላይ እይታ',
        'om': 'Ibsa Waliigalaa Macaafaa',
        'ti': 'ሓፈሻዊ ትሕዝቶ መጽሓፍ',
        'so': 'Guudmarka Kitaabka',
      }, 'Book Overview');

  String get chapterOverviewLabel => _pick({
        'am': 'የምዕራፉ አጠቃላይ እይታ',
        'om': 'Ibsa Waliigalaa Boqonnaa',
        'ti': 'ሓፈሻዊ ትሕዝቶ ምዕራፍ',
        'so': 'Guudmarka Cutubka',
      }, 'Chapter Overview');

  String get purposeLabel => _pick({
        'am': 'ዓላማ',
        'om': 'Kaayyoo',
        'ti': 'ዕላማ',
        'so': 'Ujeeddo',
      }, 'Purpose');

  String get authorLabel => _pick({
        'am': 'ጸሐፊ',
        'om': 'Barreessaa',
        'ti': 'ጸሓፊ',
        'so': 'Qoraa',
      }, 'Author');

  String get dateLabel => _pick({
        'am': 'ዘመን',
        'om': 'Yeroo',
        'ti': 'ዘመን',
        'so': 'Xilliga',
      }, 'Date');

  String get settingLabel => _pick({
        'am': 'ቦታ / ሁኔታ',
        'om': 'Bakka',
        'ti': 'ቦታ',
        'so': 'Goobta',
      }, 'Setting');

  String get noCommentaryIndexed => _pick({
        'am': 'ለዚህ ጥቅስ ማብራሪያ አልተመዘገበም።',
        'om': 'Caqasa kanaaf ibsi hin galmoofne.',
        'ti': 'ንዚ ጥቕሲ መብርሂ ኣይተመዝገበን።',
        'so': 'Aayaddan looma helin sharaxaad gaar ah.',
      }, 'No commentary note is indexed for this exact verse.');

  String get noFathersIndexed => _pick({
        'am': 'ለዚህ ጥቅስ የቀድሞ አባቶች ጥቅስ አልተመዘገበም።',
        'om': 'Caqasa kanaaf barreeffamni Abbootii hin argamne.',
        'ti': 'ንዚ ጥቕሲ ጽሑፍ ቀዳሞት ኣቦታት ኣይተመዝገበን።',
        'so': 'Aayaddan looma helin xigasho Aabayaashii Hore.',
      }, 'No Church Father quote indexed for this exact verse.');

  String get searchStrongsHint => _pick({
        'am': 'የዕብራይስጥ / ግሪክ ቃል ወይም G26 ፈልግ',
        'om': 'Jecha Ibraayisxii / Girikii ykn G26 barbaadi',
        'ti': 'ቃል እብራይስጢ / ግሪኽ ወይ G26 ድለይ',
        'so': 'Raadi erey Cibraani / Giriig ah ama G26',
      }, 'Search Hebrew / Greek word or Strong’s ID (e.g. G26)');

  String get verseWordsHeader => _pick({
        'am': 'በዚህ ጥቅስ ውስጥ ያሉ የዕብራይስጥና የግሪክ ቃላት',
        'om': 'Jechoota Ibraayisxii fi Girikii caqasa kanaa',
        'ti': 'ኣብዚ ጥቕሲ ዘለዉ ቃላት እብራይስጥን ግሪኽን',
        'so': 'Ereyada Cibraaniga iyo Giriigga ee aayaddan',
      }, 'Original Hebrew & Greek words in this verse:');

  String get menuSettings => _pick({
        'am': 'ቅንብሮች',
        'om': "Qindaa'ina",
        'ti': 'ምቅናዕ',
        'so': 'Dejinta',
        'la': 'Optiones',
        'grc': 'Ῥυθμίσεις',
        'hbo': 'הגדרות',
      }, 'Settings');

  String get menuShareApp => _pick({
        'am': 'መተግበሪያውን አጋራ',
        'om': 'Appii Qoodi',
        'ti': 'መተግበሪ ኣካፍል',
        'so': 'La Wadaag App-ka',
        'la': 'Partire App',
      }, 'Share App');

  // --- Home & Reader ---
  String get parallelReading => _pick({
        'am': 'ጎን ለጎን ንባብ',
        'om': 'Dubbisa Cinaa',
        'ti': 'ጎድኒ ንጎድኒ ንባብ',
        'so': 'Akhris Isbarbar-dhig',
        'la': 'Lectio Parallela',
      }, 'Parallel reading');

  String get search => _pick({
        'am': 'ፈልግ',
        'om': 'Barbaadi',
        'ti': 'ድለይ',
        'so': 'Raadi',
        'la': 'Quaere',
        'grc': 'Ζήτει',
      }, 'Search');

  String get previousChapter => _pick({
        'am': 'ቀዳሚ ምዕራፍ',
        'om': 'Boqonnaa Darbe',
        'ti': 'ዝሓለፈ ምዕራፍ',
        'so': 'Cutubkii Hore',
        'la': 'Caput Prius',
      }, 'Previous chapter');

  String get nextChapter => _pick({
        'am': 'ቀጣይ ምዕራፍ',
        'om': 'Boqonnaa Itti Aanu',
        'ti': 'ዝቕጽል ምዕራፍ',
        'so': 'Cutubka Xiga',
        'la': 'Caput Sequens',
      }, 'Next chapter');

  String get chooseBookChapter => _pick({
        'am': 'መጽሐፍና ምዕራፍ ይምረጡ',
        'om': 'Macaafaa fi Boqonnaa Filadhu',
        'ti': 'መጽሓፍን ምዕራፍን ምረጽ',
        'so': 'Dooro Kitaab & Cutub',
      }, 'Choose book & chapter');

  String get openingBible => _pick({
        'am': 'መጽሐፍ ቅዱስ በመክፈት ላይ…',
        'om': 'Macaafa Qulqulluu banaa jira…',
        'ti': 'መጽሓፍ ቅዱስ ይኽፈት ኣሎ…',
        'so': 'Kitaabka ayaa furmaya…',
      }, 'Opening Bible…');

  String get moreBibles => _pick({
        'am': 'ተጨማሪ መጻሕፍት',
        'om': 'Macaafota Dabalataa',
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
        'om': "Dubbisa Of Danda'e",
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

  String get noCrossReferences => _pick({
        'am': 'ለዚህ ጥቅስ ተዛማጅ ጥቅሶች አልተገኙም።',
        'om': 'Caqasa kanaaf walqabsiistonni hin argamne.',
        'ti': 'ንዚ ጥቕሲ ተዛመድቲ ጥቕስታት ኣይተረኽቡን።',
        'so': 'Tixraacyo looma helin aayaddan.',
      }, 'No cross references available for this verse.');

  String get save => _pick({
        'am': 'አስቀምጥ',
        'om': "Olkaa'i",
        'ti': 'ዓቅብ',
        'so': 'Kaydi',
        'la': 'Serva',
      }, 'Save');

  String get savedLabel => _pick({
        'am': 'ተቀምጧል',
        'om': "Olkaa'ame",
        'ti': 'ተዓቂቡ',
        'so': 'La Kaydiyay',
      }, 'Saved');

  String get removedFromSaved => _pick({
        'am': 'ከተቀመጡት ተወግዷል',
        'om': "Kan olkaa'ame keessaa haqameera",
        'ti': 'ካብ ዝተዓቀቡ ወጺኡ',
        'so': 'Waa laga saaray kuwii la kaydiyay',
      }, 'Removed from saved');

  String get note => _pick({
        'am': 'ማስታወሻ',
        'om': 'Yaadannoo',
        'ti': 'መዘኻኸሪ',
        'so': 'Qoraal',
      }, 'Note');

  String get refs => _pick({
        'am': 'ማጣቀሻ',
        'om': 'Wabii',
        'ti': 'መወከሲ',
        'so': 'Tixraac',
      }, 'Refs');

  String get compare => _pick({
        'am': 'አነጻጽር',
        'om': 'Walbira Qabi',
        'ti': 'ኣነጻጽር',
        'so': 'Isbarbar-dhig',
      }, 'Compare');

  String get compareSubtitle => _pick({
        'am': 'እስከ አራት ትርጉሞች ጎን ለጎን ያነጻጽሩ',
        'om': 'Hiikawwan hanga afurii cinaatti walbira qabi',
        'ti': 'ክሳብ ኣርባዕተ ትርጕማት ብጎድኒ ኣነጻጽር',
        'so': 'Isbarbar-dhig ilaa afar tarjumaadood',
      }, 'Side by side in up to four translations');

  String get installAnotherBibleHint => _pick({
        'am': 'ለማነጻጸር ከቤተ መጻሕፍት ሌላ መጽሐፍ ቅዱስ ይጫኑ።',
        'om': 'Walbira qabuuf mana macaafaa irraa Macaafa biraa buufadhu.',
        'ti': 'ንምንጽጻር ካብ ቤተ መጻሕፍቲ ካልእ መጽሓፍ ቅዱስ ኣውርድ።',
        'so': 'Ka soo degso kitaab kale maktabadda si aad u isbarbar-dhigto.',
      }, 'Install another Bible from the library to compare.');

  String get copy => _pick({
        'am': 'ቅዳ',
        'om': 'Garagalchi',
        'ti': 'ቅዳሕ',
        'so': 'Nuqul',
        'la': 'Exscribe',
      }, 'Copy');

  String get share => _pick({
        'am': 'አጋራ',
        'om': 'Qoodi',
        'ti': 'ኣካፍል',
        'so': 'Wadaag',
        'la': 'Partire',
      }, 'Share');

  String get shareVerse => _pick({
        'am': 'ጥቅሱን አጋራ',
        'om': 'Caqasicha Qoodi',
        'ti': 'ጥቕሲ ኣካፍል',
        'so': 'La Wadaag Aayadda',
      }, 'Share verse');

  String get cancel => _pick({
        'am': 'ተው',
        'om': 'Dhiisi',
        'ti': 'ስረዝ',
        'so': 'Jooji',
        'la': 'Abroga',
      }, 'Cancel');

  String get delete => _pick({
        'am': 'አጥፋ',
        'om': 'Haqi',
        'ti': 'ደምስስ',
        'so': 'Tirtir',
        'la': 'Dele',
      }, 'Delete');

  String get verseCopied => _pick({
        'am': 'ጥቅሱ ኮፒ ተደርጓል',
        'om': 'Caqasichi garagalfameera',
        'ti': 'ጥቕሲ ተቐዲሑ',
        'so': 'Aayadda waa la koobiyeeyay',
      }, 'Verse copied');

  String versesSelected(int count) => _pick({
        'am': count == 1 ? '1 ጥቅስ ተመርጧል' : '$count ጥቅሶች ተመርጠዋል',
        'om': count == 1 ? 'Caqasni 1 filatameera' : 'Caqasoonni $count filatamaniiru',
        'ti': count == 1 ? '1 ጥቕሲ ተመሪጹ' : '$count ጥቕስታት ተመሪጾም',
        'so': count == 1 ? '1 aayad ayaa la xushay' : '$count aayadood ayaa la xushay',
      }, count == 1 ? '1 verse selected' : '$count verses selected');

  String get selectVersesHint => _pick({
        'am': 'ሌሎች ጥቅሶችን ለመምረጥ ይንኩ',
        'om': 'Caqasoota biroo filachuuf tuqi',
        'ti': 'ካልኦት ጥቕስታት ንምምራጽ ጠውቕ',
        'so': 'Taabo si aad u doorato aayadaha kale',
      }, 'Tap more verses to select');

  String get selectMore => _pick({
        'am': 'ምረጥ',
        'om': 'Filadhu',
        'ti': 'ምረጽ',
        'so': 'Dooro',
      }, 'Select');

  String get highlightSelected => _pick({
        'am': 'የተመረጡትን አድምቅ',
        'om': 'Kan filataman calaqqisiisi',
        'ti': 'ዝተመርጹ ኣድምቕ',
        'so': 'Iftiimi kuwa la xushay',
      }, 'Highlight selected');

  String get clearHighlight => _pick({
        'am': 'ማድመቂያ አስወግድ',
        'om': 'Calaqqee haqi',
        'ti': 'ምድማቕ ኣልግስ',
        'so': 'Ka saar iftiiminta',
      }, 'Clear highlight');

  String get entryCopied => _pick({
        'am': 'ቃሉ ኮፒ ተደርጓል',
        'om': 'Jechichi garagalfameera',
        'ti': 'ቃሉ ተቐዲሑ',
        'so': 'Ereyga waa la koobiyeeyay',
      }, 'Entry copied');

  String get noteDeleted => _pick({
        'am': 'ማስታወሻው ተሰርዟል',
        'om': 'Yaadannoon haqameera',
        'ti': 'መዘኻኸሪ ተደምሲሱ',
        'so': 'Qoraalka waa la tirtiray',
      }, 'Note deleted');

  String get noteSaved => _pick({
        'am': 'ማስታወሻው ተቀምጧል',
        'om': "Yaadannoon olkaa'ameera",
        'ti': 'መዘኻኸሪ ተዓቂቡ',
        'so': 'Qoraalka waa la kaydiyay',
      }, 'Note saved');

  String get noteHint => _pick({
        'am': 'ልብዎን የነካው ምንድን ነው?',
        'om': 'Maaltu si tuqe?',
        'ti': 'እንታይ ተሰሚዑካ?',
        'so': 'Maxaa ku soo jiitay?',
      }, 'What stands out to you?');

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
        'la': 'Lingua',
      }, 'Language');

  String get themesSection => _pick({
        'am': 'ገጽታዎች',
        'om': 'Bifaa fi Halluu',
        'ti': 'መልክዕ',
        'so': 'Muuqaallada',
      }, 'Themes');

  String get lightThemesLabel => _pick({
        'am': 'ብርሃናማ ገጽታዎች',
        'om': 'Bifa Ifaa',
        'ti': 'ብሩህ መልክዕ',
        'so': 'Muuqaallo Iftiin ah',
      }, 'Light Themes');

  String get darkThemesLabel => _pick({
        'am': 'ጨለማ ገጽታዎች',
        'om': 'Bifa Dukkanaa',
        'ti': 'ጸሊም መልክዕ',
        'so': 'Muuqaallo Madow ah',
      }, 'Dark Themes');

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
        'om': 'Mana Macaafaa',
        'ti': 'ቤተ መጻሕፍቲ',
        'so': 'Maktabadda',
      }, 'Library');

  String get aboutSection => _pick({
        'am': 'ስለ መተግበሪያው',
        'om': "Waa'ee Appii",
        'ti': 'ብዛዕባ መተግበሪ',
        'so': 'Ku Saabsan',
      }, 'About');

  String get aboutAppBody => _pick({
        'am': 'ከመስመር ውጭ የሚሰራ የኢትዮጵያ እና ዓለም አቀፍ መጽሐፍ ቅዱስ አንባቢ። እያንዳንዱ ትርጉም የአሳታሚው ንብረት ነው።',
        'om': 'Dubbistuu Macaafa Qulqulluu Itoophiyaa fi addunyaa interneetii malee. Hiikkaan tokkoon tokkoo qabeenya maxxansaa ti.',
        'ti': 'ብዘይ ኢንተርኔት ዝሰርሕ ናይ ኢትዮጵያን ዓለምለኸን መጽሓፍ ቅዱስ መንበቢ። ነፍሲ ወከፍ ትርጉም ንብረት ኣሕታሚኡ እዩ።',
        'so': 'Akhriste Kitaabka Quduuska ah oo Itoobiya iyo caalamka oo offline ah. Tarjumaad kasta waa hanti daabacaha.',
      }, 'An offline Ethiopian & global Bible reader. Each translation remains the property of its publisher.');

  String get aboutChipOffline => _pick({
        'am': 'ከመስመር ውጭ',
        'om': 'Interneetii malee',
        'ti': 'ብዘይ ኢንተርኔት',
        'so': 'Offline',
      }, 'Offline first');

  String get aboutChipLanguages => _pick({
        'am': 'ብዙ ቋንቋዎች',
        'om': 'Afaanota hedduu',
        'ti': 'ብዙሓት ቋንቋታት',
        'so': 'Luqado badan',
      }, 'Many languages');

  String get aboutChipPrivate => _pick({
        'am': 'ግላዊ',
        'om': 'Dhuunfaa',
        'ti': 'ብሕታዊ',
        'so': 'Gaar ah',
      }, 'Private');

  String get privacyPolicyTitle => _pick({
        'am': 'የግላዊነት ፖሊሲ',
        'om': 'Imaammata Dhuunfaa',
        'ti': 'ፖሊሲ ብሕታውነት',
        'so': 'Siyaasadda Asturnaanta',
      }, 'Privacy Policy');

  String get privacyPolicySubtitle => _pick({
        'am': 'በንድፍ ግላዊ · ምንም ክትትል የለም',
        'om': 'Dhuunfaaf ijaarame · Hordoffiin hin jiru',
        'ti': 'ብንድፊ ብሕታዊ · ምክትታል የለን',
        'so': 'Si gaar ah loo dhisay · Dabagal ma jiro',
      }, 'Private by design · Zero tracking');

  String get privacyBadge => _pick({
        'am': 'ግላዊነት ቅድሚያ · ከመስመር ውጭ',
        'om': 'Dhuunfaan dura · Interneetii malee',
        'ti': 'ብሕታውነት ቀዳምነት · ብዘይ ኢንተርኔት',
        'so': 'Asturnaanta marka hore · Offline',
      }, 'Privacy-first · Offline by default');

  String get privacyLead => _pick({
        'am': 'መጽሐፍ ቅዱስ (Holy Bible) by LIQ የተሰራው መጽሐፍ ቅዱስን በግላዊነት ለማንበብ ነው። የእርስዎን የግል መረጃ አንሰብስብም፣ አንከታተልም፣ አንሸጥም።',
        'om': 'Macaafa Qulqulluu (Holy Bible) by LIQ dhuunfaan akka dubbistanitti ijaarame. Odeeffannoo dhuunfaa keessan hin funannu, hin hordofnu, hin gurgurru.',
        'ti': 'መጽሓፍ ቅዱስ (Holy Bible) by LIQ ብብሕታውነት ንምንባብ ዝተሃንጸ እዩ። ውልቃዊ ሓበሬታኹም ኣይንእክብን፣ ኣይንከታተልን፣ ኣይንሸይጥን።',
        'so': 'Kitaabka Quduuska ah (Holy Bible) by LIQ waxaa loo dhisay akhris gaar ah. Macluumaadkaaga gaarka ah ma ururinno, ma dabagallo, mana iibinno.',
      }, 'Holy Bible by LIQ is built so you can read Scripture privately. We do not collect, track, sell, or upload your personal data.');

  String get privacyPillNoAccount => _pick({
        'am': 'መለያ አያስፈልግም',
        'om': 'Herrega hin barbaachisu',
        'ti': 'ሕሳብ ኣየድልን',
        'so': 'Akoon looma baahna',
      }, 'No account');

  String get privacyPillNoAccountBody => _pick({
        'am': 'ያለ ምዝገባ ወይም መግቢያ ያንብቡ።',
        'om': 'Galmee ykn seensa malee dubbisaa.',
        'ti': 'ብዘይ ምዝገባ ወይ መእተዊ ኣንብቡ።',
        'so': 'Akhri adigoon is-diiwaangelin ama gelin.',
      }, 'Read without signup or login.');

  String get privacyPillNoTrackers => _pick({
        'am': 'ምንም ማስታወቂያ/መከታተያ የለም',
        'om': 'Beeksisa/hordoffii hin jiru',
        'ti': 'መወዓውዒ/መከታተሊ የለን',
        'so': 'Xayeysiis/dabagal ma jiro',
      }, 'No ads or trackers');

  String get privacyPillNoTrackersBody => _pick({
        'am': 'የማስታወቂያ ወይም የትንታኔ SDK የለም።',
        'om': 'SDK beeksisaa ykn xiinxalaa hin jiru.',
        'ti': 'ናይ መወዓውዒ ወይ ትንተና SDK የለን።',
        'so': 'SDK xayeysiis ama falanqayn ma jiro.',
      }, 'Zero ad networks and analytics SDKs.');

  String get privacyPillLocalOnly => _pick({
        'am': 'በመሳሪያዎ ላይ ብቻ',
        'om': 'Meeshaa keessan qofa irratti',
        'ti': 'ኣብ መሳርሒኹም ጥራሕ',
        'so': 'Kaliya taleefankaaga',
      }, 'Stored on your device');

  String get privacyPillLocalOnlyBody => _pick({
        'am': 'ማስታወሻ፣ ምልክት እና ዕቅዶች ከመሳሪያዎ አይወጡም።',
        'om': 'Yaadannoo, mallattoo fi karoorri meeshaa keessan hin bahu.',
        'ti': 'መዘኻኸሪ፣ ምልክትን መደባትን ካብ መሳርሒኹም ኣይወጹን።',
        'so': 'Qoraalada, calaamadaha iyo qorshayaasha kama baxaan qalabkaaga.',
      }, 'Notes, highlights, and plans never leave your phone.');

  String get privacySectionsLabel => _pick({
        'am': 'ዝርዝር ፖሊሲ',
        'om': 'Imaammata bal’inaan',
        'ti': 'ፖሊሲ ብዝርዝር',
        'so': 'Siyaasadda faahfaahsan',
      }, 'Policy details');

  String get privacyContactLabel => _pick({
        'am': 'ያግኙን',
        'om': 'Nu qunnamaa',
        'ti': 'ርከቡና',
        'so': 'Nala soo xiriir',
      }, 'Contact');

  String get emailCopied => _pick({
        'am': 'ኢሜይል ተቀድቷል',
        'om': 'Imeeliin garagalfameera',
        'ti': 'ኢመይል ተቐዲሑ',
        'so': 'Iimeelka waa la koobiyeeyay',
      }, 'Email copied');

  String get privacyFooterNote => _pick({
        'am': 'ዋናው ንባብ ከመስመር ውጭ ይሰራል። አማራጭ ትርጉሞችን ወይም የጥናት ጥቅሉን ሲያወርዱ ብቻ ኢንተርኔት ያስፈልጋል።',
        'om': 'Dubbisni bu’uuraa interneetii malee ni hojjeta. Hiikkaawwan dabalataa ykn qabiyyee qorannoo buufachuu qofaaf interneetiin barbaachisaadha.',
        'ti': 'መሰረታዊ ንባብ ብዘይ ኢንተርኔት ይሰርሕ። ኣማራጺ ትርጉማት ወይ ጥራዝ ትምህርቲ ንምውራድ ጥራይ ኢንተርኔት የድሊ።',
        'so': 'Akhriska aasaasiga ahi wuxuu ku shaqeeyaa offline. Internet waxaa loo baahan yahay kaliya markaad soo dejinayso tarjumaado dheeraad ah ama xirmada daraasadda.',
      }, 'Core reading works offline. Internet is only needed when you choose optional Bibles or the study pack.');

  String get privacyS1Title => _pick({
        'am': 'ምን እንሰበስባለን',
        'om': 'Maal funannaa',
        'ti': 'እንታይ ነእክብ',
        'so': 'Waxaan ururinno',
      }, 'Information we collect');

  String get privacyS1Body => _pick({
        'am': 'ምንም የግል መረጃ አንሰበስብም። ስም፣ ኢሜይል፣ ስልክ፣ አካባቢ፣ ዕውቂያዎች ወይም የመሳሪያ መለያዎች አያስፈልጉም።',
        'om': 'Odeeffannoo dhuunfaa tokkollee hin funannu. Maqaa, imeeli, bilbila, iddoo, quunnamtii ykn eenyummaa meeshaa hin barbaachisan.',
        'ti': 'ዝኾነ ውልቃዊ ሓበሬታ ኣይነእክብን። ስም፣ ኢመይል፣ ስልኪ፣ ቦታ፣ ኣድራሻታት ወይ መለለዪ መሳርሒ ኣየድልን።',
        'so': 'Macluumaad gaar ah ma ururinno. Magac, iimeel, telefoon, goob, xiriirada ama aqoonsiga qalabka looma baahna.',
      }, 'We do not collect personal information. No name, email, phone, location, contacts, or device identifiers are required.');

  String get privacyS2Title => _pick({
        'am': 'በመሳሪያዎ ላይ የሚቀመጥ',
        'om': 'Meeshaa keessan irratti kuufama',
        'ti': 'ኣብ መሳርሒኹም ዝቕመጥ',
        'so': 'Waxa ku kaydsan qalabkaaga',
      }, 'Data stored locally');

  String get privacyS2Body => _pick({
        'am': 'ሁሉም የንባብ እና ጥናት መረጃ በግል አካባቢያዊ ማከማቻ ብቻ ይቀመጣል።',
        'om': 'Odeeffannoon dubbisuu fi qorannoo hundi kuusaa dhuunfaa naannoo qofa irratti ni kuufama.',
        'ti': 'ኩሉ ሓበሬታ ንባብን ትምህርትን ኣብ ናይ ብሕቲ ኣካባብያዊ መኽዘን ጥራሕ ይቕመጥ።',
        'so': 'Dhammaan xogta akhriska iyo daraasadda waxay ku kaydsan yihiin kaydka maxalliga ah ee gaarka ah.',
      }, 'All reading and study data stays in private local storage on your device:');

  String get privacyS2B1 => _pick({
        'am': 'ዕልባቶች፣ ማድመቂያዎች እና ማስታወሻዎች',
        'om': 'Mallattoolee, calaqqeewwan fi yaadannoowwan',
        'ti': 'ዕልባታት፣ ዝተደመቑን መዘኻኸሪታትን',
        'so': 'Calaamadaha, iftiiminta iyo qoraallada',
      }, 'Bookmarks, highlights, and notes');

  String get privacyS2B2 => _pick({
        'am': 'የንባብ ሂደት እና ዕቅዶች',
        'om': 'Adeemsa dubbisuu fi karoora',
        'ti': 'ከይዲ ንባብን መደባትን',
        'so': 'Horumarka akhriska iyo qorshayaasha',
      }, 'Reading progress and plans');

  String get privacyS2B3 => _pick({
        'am': 'ገጽታ፣ የፊደል ዓይነት፣ ቋንቋ እና የማስታወሻ ቅንብሮች',
        'om': 'Bifa, gosa qubee, afaan fi qindaa’ina yaadachiisaa',
        'ti': 'መልክዕ፣ ዓይነት ፊደል፣ ቋንቋን ምቅናዕ መዘኻኸርን',
        'so': 'Muuqaalka, farta, luqadda iyo dejinta xasuusinta',
      }, 'Theme, font, language, and reminder settings');

  String get privacyS2B4 => _pick({
        'am': 'የወረዱ የመጽሐፍ ቅዱስ ትርጉሞች',
        'om': 'Hiikkaawwan Macaafa Qulqulluu buufataman',
        'ti': 'ዝወረዱ ትርጉማት መጽሓፍ ቅዱስ',
        'so': 'Tarjumaadaha Kitaabka ee la soo dejiyay',
      }, 'Downloaded Bible packs');

  String get privacyS3Title => _pick({
        'am': 'አማራጭ ማውረድ',
        'om': 'Buufachuu filannoo',
        'ti': 'ኣማራጺ ምውራድ',
        'so': 'Soo dejinta ikhtiyaariga ah',
      }, 'Optional downloads');

  String get privacyS3Body => _pick({
        'am': 'መሰረታዊ ንባብ ከመስመር ውጭ ነው። ኢንተርኔት የሚያስፈልገው እርስዎ ሲመርጡ ብቻ ነው።',
        'om': 'Dubbisni bu’uuraa interneetii malee. Interneetiin yeroo filattan qofa barbaachisaadha.',
        'ti': 'ንባብ መሰረታዊ ብዘይ ኢንተርኔት እዩ። ኢንተርኔት ምስ መረጽኩም ጥራይ የድሊ።',
        'so': 'Akhriska aasaasiga waa offline. Internet waxaa loo baahan yahay kaliya markaad doorato.',
      }, 'Core reading works offline. Internet is only used when you choose optional content:');

  String get privacyS3B1 => _pick({
        'am': 'ተጨማሪ የመጽሐፍ ቅዱስ ትርጉሞች',
        'om': 'Hiikkaawwan Macaafa Qulqulluu dabalataa',
        'ti': 'ተወሳኺ ትርጉማት መጽሓፍ ቅዱስ',
        'so': 'Tarjumaado dheeraad ah oo Kitaabka Quduuska ah',
      }, 'Extra Bible translations');

  String get privacyS3B2 => _pick({
        'am': 'የጥናት ጥቅል (ማብራሪያ፣ አባቶች፣ Strong’s)',
        'om': 'Qabiyyee qorannoo (ibsa, abbootii, Strong’s)',
        'ti': 'ጥራዝ ትምህርቲ (መብርሂ፣ ኣቦታት፣ Strong’s)',
        'so': 'Xirmada daraasadda (sharaxaad, aabayaal, Strong’s)',
      }, 'Optional study pack (explanations, Fathers, Strong’s)');

  String get privacyS3B3 => _pick({
        'am': 'ከወረደ በኋላ ሙሉ በሙሉ ከመስመር ውጭ ይሰራል',
        'om': 'Erga buufatamee booda interneetii malee ni hojjeta',
        'ti': 'ድሕሪ ምውራድ ምሉእ ብዘይ ኢንተርኔት ይሰርሕ',
        'so': 'Kadib soo dejinta wuxuu noqdaa offline buuxa',
      }, 'After download, content stays fully offline');

  String get privacyS3B4 => _pick({
        'am': 'ምንም የትንታኔ ወይም የማስታወቂያ መከታተያ የለም',
        'om': 'Hordoffii xiinxalaa ykn beeksisaa hin jiru',
        'ti': 'ናይ ትንተና ወይ መወዓውዒ ምክትታል የለን',
        'so': 'Dabagal falanqayn ama xayeysiis ma jiro',
      }, 'No analytics or ad tracking during downloads');

  String get privacyS4Title => _pick({
        'am': 'ፈቃዶች',
        'om': 'Hayyamoota',
        'ti': 'ፍቓዳት',
        'so': 'Ogolaanshaha',
      }, 'App permissions');

  String get privacyS4Body => _pick({
        'am': 'የማሳወቂያ ፈቃድ የሚጠየቀው ዕለታዊ የንባብ ማስታወሻ ሲያበሩ ብቻ ነው። ካሜራ፣ ማይክሮፎን፣ አካባቢ ወይም ዕውቂያዎች አይደረስባቸውም።',
        'om': 'Hayyamni beeksisaa yaadachiisa dubbisuu guyyaa yeroo bantan qofa gaafatama. Kaameraa, maayikiroofoonii, iddoo ykn quunnamtii hin fayyadamu.',
        'ti': 'ፍቓድ መፍለጢ ንዕለታዊ መዘኻኸሪ ንባብ ምስ ወላዕኩም ጥራይ ይሕተት። ካሜራ፣ ማይክሮፎን፣ ቦታ ወይ ርክባት ኣይንጥቀምን።',
        'so': 'Ogolaanshaha ogeysiinta waxaa la weyddiiyaa kaliya markaad daarto xasuusinta akhriska maalinlaha. Kamarada, makarafoonka, goobta ama xiriirada lama isticmaalo.',
      }, 'Notification permission is requested only if you enable daily reading reminders. Camera, microphone, location, and contacts are never accessed.');

  String get privacyS5Title => _pick({
        'am': 'ማጋራት',
        'om': 'Qooduu',
        'ti': 'ምክፋል',
        'so': 'Wadaagista',
      }, 'Sharing');

  String get privacyS5Body => _pick({
        'am': '«አጋራ» ሲጫኑ ጽሑፉ ወደ ስልክዎ የማጋሪያ ገጽ ብቻ ይሄዳል። እርስዎ እስኪያረጋግጡ ድረስ ምንም አይላክም።',
        'om': 'Yeroo «Qoodi» tuqxan barreeffamni gara fuula qoodduu bilbila keessanii qofa deema. Hanga mirkaneessitanitti waan ergamu hin jiru.',
        'ti': '«ኣካፍል» ምስ ጠወቕኩም ጽሑፍ ናብ ናይ ስልክኹም መካፈሊ ጥራይ ይኸይድ። ክሳብ እተረጋግጹ ዝኾነ ኣይልኣኽን።',
        'so': 'Markaad taabato «Wadaag» qoraalku wuxuu u gudbaa boggaga wadaagista ee taleefankaaga oo keliya. Waxba lama diro ilaa aad xaqiijiso.',
      }, 'When you tap Share, text is handed to your system share sheet only. Nothing is sent until you confirm.');

  String get privacyS6Title => _pick({
        'am': 'የልጆች ግላዊነት',
        'om': 'Dhuunfaa daa’immanii',
        'ti': 'ብሕታውነት ቆልዑ',
        'so': 'Asturnaanta carruurta',
      }, 'Children’s privacy');

  String get privacyS6Body => _pick({
        'am': 'መተግበሪያው ለሁሉም ዕድሜ ተስማሚ ነው። የግል መረጃ ስለማንሰበስብ ከልጆችም አንሰበስብም።',
        'om': 'Appiin umuriin hundaaf mijataadha. Odeeffannoo dhuunfaa waan hin funanneef daa’immanirraas hin funannu.',
        'ti': 'እቲ መተግበሪ ንኹሉ ዕድመ ይሰማማዕ። ውልቃዊ ሓበሬታ ስለ ዘይነእክብ ካብ ቆልዑ እውን ኣይነእክብን።',
        'so': 'Appku waa ku habboon dhammaan da\'adaha. Maadaama aanan ururin macluumaad gaar ah, kama ururinno carruurta.',
      }, 'Holy Bible is suitable for all ages. Because we collect no personal data, we do not collect children’s personal information.');

  String get privacyS7Title => _pick({
        'am': 'የመጽሐፍ ቅዱስ ጽሑፎች',
        'om': 'Barreeffamoota Macaafa Qulqulluu',
        'ti': 'ጽሑፋት መጽሓፍ ቅዱስ',
        'so': 'Qoraallada Kitaabka Quduuska ah',
      }, 'Bible texts & attributions');

  String get privacyS7Body => _pick({
        'am': 'እያንዳንዱ ትርጉም የአሳታሚው ንብረት ነው። ፈቃድ እና ምንጭ በቤተ መጻሕፍት ውስጥ ይታያል።',
        'om': 'Hiikkaan tokkoon tokkoo qabeenya maxxansaa ti. Hayyamni fi galatni Mana Macaafaa keessatti ni mul’ata.',
        'ti': 'ነፍሲ ወከፍ ትርጉም ንብረት ኣሕታሚኡ እዩ። ፍቓድን ምንጭን ኣብ ቤተ መጻሕፍቲ ይርአ።',
        'so': 'Tarjumaad kasta waa hanti daabacaha. Ogolaanshaha iyo xigashada waxay ka muuqdaan Maktabadda.',
      }, 'Each translation remains its publisher’s property. License and attribution details are shown in Library.');

  String get privacyS8Title => _pick({
        'am': 'ለውጦች እና ግንኙነት',
        'om': 'Jijjiiramaa fi quunnamtii',
        'ti': 'ለውጥታትን ርክክብን',
        'so': 'Isbeddellada iyo xiriirka',
      }, 'Changes & contact');

  String get privacyS8Body => _pick({
        'am': 'ፖሊሲው ሲዘመን ቀኑ በዚህ ገጽ ይታደሳል። ጥያቄ ካለዎት በኢሜይል ያግኙን።',
        'om': 'Imaammatni yeroo haaromfame guyyaan fuula kana irratti ni haaromfama. Gaaffii qabaattan imeeliin nu qunnamaa.',
        'ti': 'ፖሊሲ ምስ ተሓደሰ ዕለት ኣብዚ ገጽ ይሕደስ። ሕቶ እንተለኩም ብኢመይል ርኸቡና።',
        'so': 'Marka siyaasadda la cusboonaysiiyo taariikhda boggan waa la cusboonaysiinayaa. Haddii su\'aal aad qabtid, iimeel nagu soo dir.',
      }, 'If this policy is updated, the date on this page will change. Questions are welcome by email.');

  // --- Today Screen ---
  String greeting(DateTime now) {
    if (now.hour < 12) {
      return _pick({
        'am': 'እንደምን አደሩ',
        'om': 'Akkam bultani',
        'ti': 'ከመይ ሓዲርኩም',
        'so': 'Subax wanaagsan',
        'la': 'Salve mane',
      }, 'Good morning');
    }
    if (now.hour < 17) {
      return _pick({
        'am': 'እንደምን ዋሉ',
        'om': 'Akkam ooltani',
        'ti': 'ከመይ ውዒልኩም',
        'so': 'Galab wanaagsan',
        'la': 'Salve',
      }, 'Good afternoon');
    }
    return _pick({
      'am': 'እንደምን አመሹ',
      'om': 'Akkam ooltani',
      'ti': 'ከመይ ኣምሲኹም',
      'so': 'Fiid wanaagsan',
      'la': 'Bona vespera',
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
        'om': 'Bakka dhaabde irraa itti fufi',
        'ti': 'ካብ ዝተረፈ ቀጽል',
        'so': 'Ka sii wad halkii aad maraysay',
      }, 'Pick up where you left off');

  String get startReadingLabel => _pick({
        'am': 'ንባብ ጀምር',
        'om': 'Dubbisa jalqabi',
        'ti': 'ንባብ ጀምር',
        'so': 'Bilow akhriska',
      }, 'Start reading');

  String get recentlyRead => _pick({
        'am': 'በቅርብ የተነበቡ',
        'om': 'Dhihootti kan dubbifaman',
        'ti': 'ኣብ ቀረባ ዝተነበቡ',
        'so': 'Dhawaan la akhriyay',
      }, 'Recently read');

  String planDayProgress(int day, int total) {
    switch (lang) {
      case 'am':
        return 'ቀን $day ከ$total';
      case 'om':
        return 'Guyyaa $day / $total';
      case 'ti':
        return 'መዓልቲ $day ካብ $total';
      case 'so':
        return 'Maalinta $day ee $total';
      default:
        return 'Day $day of $total';
    }
  }

  String get readTodayComplete => _pick({
        'am': 'ዛሬ አንብበዋል',
        'om': "Har'a dubbisteetta",
        'ti': 'ሎሚ ኣንቢብካ',
        'so': 'Maanta waad akhriday',
      }, 'You’ve read today');

  // --- Saved / Notes / Strongs / Plans / Reminders / Library / Search ---
  String get bookmarks => _pick({
        'am': 'ዕልባቶች',
        'om': 'Mallattoolee',
        'ti': 'ዕልባታት',
        'so': 'Calaamadaha',
      }, 'Bookmarks');

  String get highlights => _pick({
        'am': 'የደመቁ ጥቅሶች',
        'om': 'Kan Calaqqifaman',
        'ti': 'ዝተደመቑ ጥቕስታት',
        'so': 'Iftiiminta',
      }, 'Highlights');

  String get notesLabel => _pick({
        'am': 'ማስታወሻዎች',
        'om': 'Yaadannoowwan',
        'ti': 'መዘኻኸሪታት',
        'so': 'Qoraallada',
      }, 'Notes');

  String get noBookmarksYet => _pick({
        'am': 'ገና ዕልባቶች የሉም',
        'om': 'Ammaaf mallattoon hin jiru',
        'ti': 'ክሳብ ሕጂ ዕልባት የለን',
        'so': 'Weli calaamado ma jiraan',
      }, 'No bookmarks yet');

  String get noHighlightsYet => _pick({
        'am': 'ገና የደመቁ ጥቅሶች የሉም',
        'om': 'Ammaaf caqasni calaqqifame hin jiru',
        'ti': 'ክሳብ ሕጂ ዝተደመቐ ጥቕሲ የለን',
        'so': 'Weli iftiimin ma jirto',
      }, 'No highlights yet');

  String get noNotesYet => _pick({
        'am': 'ገና ማስታወሻዎች የሉም',
        'om': 'Ammaaf yaadannoon hin jiru',
        'ti': 'ክሳብ ሕጂ መዘኻኸሪ የለን',
        'so': 'Weli qoraallo ma jiraan',
      }, 'No notes yet');

  String get searchNotesHint => _pick({
        'am': 'በማስታወሻዎችዎ ውስጥ ፈልግ',
        'om': 'Yaadannoo kee keessaa barbaadi',
        'ti': 'ኣብ መዘኻኸሪኻ ድለይ',
        'so': 'Ka raadi qoraalladaada',
      }, 'Search your notes');

  String get tapVerseToSaveHint => _pick({
        'am': 'ሲያነቡ ማንኛውንም ጥቅስ በመንካት ያስቀምጡ።',
        'om': "Yeroo dubbistu caqasa kamiyyuu tuqii olkaa'i.",
        'ti': 'ክተንብብ ከለኻ ዝኾነ ጥቕሲ ጠዊቕካ ዓቅብ።',
        'so': 'Taabo aayad kasta adigoo akhrinaya si aad u kaydiso.',
      }, 'Tap any verse while reading and choose Save.');

  String get verseNotes => _pick({
        'am': 'የጥቅስ ማስታወሻዎች',
        'om': 'Yaadannoo Caqasaa',
        'ti': 'መዘኻኸሪ ጥቕሲ',
        'so': 'Qoraallada Aayadaha',
      }, 'Verse Notes');

  String get studyNotes => _pick({
        'am': 'የጥናት ማስታወሻዎች',
        'om': "Yaadannoo Qo'annaa",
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
        'om': 'Macaafa Qulqulluu keessaa barbaadi',
        'ti': 'ኣብ መጽሓፍ ቅዱስ ድለይ',
        'so': 'Ka raadi Kitaabka',
      }, 'Search the Bible');

  String get searchVersionPrompt => _pick({
        'am': 'በሚያነቡት ትርጉም ውስጥ ቃል ወይም ሐረግ ይፈልጉ።',
        'om': 'Hiika dubbisaa jirtu keessatti jecha barbaadi.',
        'ti': 'ኣብዚ እተንብቦ ዘለኻ ትርጕም ቃል ድለይ።',
        'so': 'Ka raadi eray tarjumaadda aad akhrinayso.',
      }, 'Search for a word or phrase in the version you’re reading.');

  String get noVersesFound => _pick({
        'am': 'ምንም ጥቅስ አልተገኘም',
        'om': 'Caqasni hin argamne',
        'ti': 'ዝኾነ ጥቕሲ ኣይተረኽበን',
        'so': 'Aayad lama helin',
      }, 'No verses found');

  String searchResultsCount(int count, String version) => _pick({
        'am': count == 1
            ? '1 ጥቅስ በ $version'
            : '$count ጥቅሶች በ $version',
        'om': count == 1
            ? 'Caqasa 1 $version keessatti'
            : 'Caqasoota $count $version keessatti',
        'ti': count == 1
            ? '1 ጥቕሲ ኣብ $version'
            : '$count ጥቕስታት ኣብ $version',
        'so': count == 1
            ? '1 aayad gudaha $version'
            : '$count aayadood gudaha $version',
      }, count == 1
          ? '1 verse in $version'
          : '$count verses in $version');

  String get searchTryWordsLabel => _pick({
        'am': 'ይሞክሩ',
        'om': 'Yaali',
        'ti': 'ፈትን',
        'so': 'Isku day',
      }, 'Try these');

  String get searchRecentLabel => _pick({
        'am': 'በቅርብ የተነበቡ',
        'om': 'Dhihootti kan dubbifaman',
        'ti': 'ኣብ ቀረባ ዝተነበቡ',
        'so': 'Dhawaan la akhriyay',
      }, 'Recently read');

  /// Suggestion chips follow the Bible language when known, else UI language.
  List<String> searchSuggestionWords([String? bibleLanguageCode]) {
    switch ((bibleLanguageCode ?? lang).toLowerCase()) {
      case 'am':
      case 'amh':
        return const ['ፍቅር', 'ሰላም', 'እምነት', 'ብርሃን', 'እረኛ', 'ተስፋ'];
      case 'om':
      case 'orm':
        return const ['jaalala', 'nagaa', 'amantii', 'ifa', 'tiksaa', 'abdii'];
      case 'ti':
      case 'tir':
        return const ['ፍቕሪ', 'ሰላም', 'እምነት', 'ብርሃን', 'ጓሳ', 'ተስፋ'];
      case 'so':
      case 'som':
        return const ['jacayl', 'nabad', 'iimaan', 'iftiin', 'adhijir', 'rajo'];
      default:
        return const ['love', 'peace', 'faith', 'light', 'shepherd', 'hope'];
    }
  }

  String get filterVersionsHint => _pick({
        'am': 'በስም ወይም በቋንቋ ፈልግ',
        'om': 'Maqaa ykn afaaniin calali',
        'ti': 'ብስም ወይ ብቋንቋ ድለይ',
        'so': 'Ku shaandhee magac ama luqad',
      }, 'Filter by name or language');

  String get alwaysAvailable => _pick({
        'am': 'ሁልጊዜ ዝግጁ',
        'om': "Yeroo hundaa qophaa'aa",
        'ti': 'ኩሉ ግዜ ድሉው',
        'so': 'Had iyo jeer diyaar',
      }, 'Always available');

  String get installAction => _pick({
        'am': 'ጫን',
        'om': 'Buusi',
        'ti': 'ኣውርድ',
        'so': 'Rakib',
      }, 'Install');

  String get readingNowBadge => _pick({
        'am': 'በንባብ ላይ',
        'om': 'Dubbisaa jira',
        'ti': 'የንብብ ኣሎ',
        'so': 'La akhrinayo',
      }, 'Reading');

  String get readThisVersion => _pick({
        'am': 'ይህንን ትርጉም አንብብ',
        'om': 'Hiika kana dubbisi',
        'ti': 'ነዚ ትርጕም ኣንብብ',
        'so': 'Akhri tarjumaaddan',
      }, 'Read this version');

  String get removeDownload => _pick({
        'am': 'የወረደውን አጥፋ',
        'om': 'Kan buufame haqi',
        'ti': 'ዝወረደ ደምስስ',
        'so': 'Ka saar soo dejinta',
      }, 'Remove download');

  String get strongsDefLabel => _pick({
        'am': 'ትርጉም',
        'om': 'Hiika',
        'ti': 'ትርጕም',
        'so': 'Qeexid',
      }, 'Definition');

  String get strongsDerivLabel => _pick({
        'am': 'መነሻ ቃል',
        'om': 'Madda Jechichaa',
        'ti': 'መበገሲ ቃል',
        'so': 'Asalka Ereyga',
      }, 'Derivation');

  String get strongsUsageLabel => _pick({
        'am': 'በKJV አጠቃቀም',
        'om': 'Itti Fayyadama KJV',
        'ti': 'ኣጠቓቕማ KJV',
        'so': 'Isticmaalka KJV',
      }, 'KJV Usage');

  String get readingPlansSubtitle => _pick({
        'am': 'በቀን አንድ ምዕራፍ በራስዎ ፍጥነት።',
        'om': 'Guyyaatti boqonnaa tokko, suuta keetiin.',
        'ti': 'ኣብ መዓልቲ ሓደ ምዕራፍ ብናትካ ፍጥነት።',
        'so': 'Hal cutub maalintii, xawaarahaaga.',
      }, 'One chapter a day, at your own pace.');

  String get choosePlanLabel => _pick({
        'am': 'ዕቅድ ይምረጡ',
        'om': 'Karoora filadhu',
        'ti': 'መደብ ምረጽ',
        'so': 'Dooro qorshe',
      }, 'Choose a plan');

  String get morePlansLabel => _pick({
        'am': 'ተጨማሪ ዕቅዶች',
        'om': 'Karoora dabalataa',
        'ti': 'ተወሳኺ መደባት',
        'so': 'Qorshayaal kale',
      }, 'More plans');

  String get startPlanAction => _pick({
        'am': 'ጀምር',
        'om': 'Jalqabi',
        'ti': 'ጀምር',
        'so': 'Bilow',
      }, 'Start');

  String get readTodayAction => _pick({
        'am': 'የዛሬውን አንብብ',
        'om': "Kan har'aa dubbisi",
        'ti': 'ናይ ሎሚ ኣንብብ',
        'so': 'Akhri maanta',
      }, 'Read today');

  String get markDoneAction => _pick({
        'am': 'ጨርሻለሁ',
        'om': 'Xumureera',
        'ti': 'ወዲአ',
        'so': 'Waan dhammeeyey',
      }, 'Mark done');

  String get doneBadge => _pick({
        'am': 'ተጠናቋል',
        'om': 'Xumurame',
        'ti': 'ተፈጺሙ',
        'so': 'Dhammaaday',
      }, 'Done');

  String get allDaysLabel => _pick({
        'am': 'ሁሉም ቀናት',
        'om': 'Guyyoota hundaa',
        'ti': 'ኩሎም መዓልታት',
        'so': 'Maalmaha oo dhan',
      }, 'All days');

  String get stopPlanAction => _pick({
        'am': 'ዕቅዱን አቁም',
        'om': 'Karoora dhaabi',
        'ti': 'መደብ ኣቋርጽ',
        'so': 'Jooji qorshaha',
      }, 'Stop plan');

  String get librarySubtitle => _pick({
        'am': 'ዋና ዋና ትርጉሞች አብረው ተጭነዋል። ተጨማሪ ከኢንተርኔት ውጭ ያውርዱ።',
        'om': "Macaafonni ijoon keessatti argamu. Dabalataa toora alaatiif fe'adhu.",
        'ti': 'ሰለስተ መጻሕፍቲ ኣቐዲሞም ኣለዉ። ተወሳኺ ካብ መስመር ወጻኢ ወስኽ።',
        'so': 'Saddex kitaab ayaa horay ugu jira. Ku dar kuwo kale oo offline ah.',
      }, 'Three Bibles are built in. Add more for offline reading.');

  String get remindersSubtitle => _pick({
        'am': 'ዕለታዊ የንባብ ልማድ ይገንቡ።',
        'om': 'Amala dubbisa guyyaa guyyaa ijaarradhu.',
        'ti': 'መዓልታዊ ልምዲ ንባብ ህነጽ።',
        'so': 'Dhis caado maalinle ah oo akhriska Kitaabka.',
      }, 'Build a steady daily rhythm in Scripture.');

  String get scheduleLabel => _pick({
        'am': 'ሰዓት',
        'om': 'Sagantaa',
        'ti': 'ሰዓት',
        'so': 'Jadwalka',
      }, 'Schedule');

  String get dailyReminderLabel => _pick({
        'am': 'ዕለታዊ የንባብ ማስታወሻ',
        'om': 'Yaadachiistuu dubbisa guyyaa',
        'ti': 'መዓልታዊ መዘኻኸሪ ንባብ',
        'so': 'Xasuusinta akhriska maalinlaha',
      }, 'Daily reading reminder');

  String get reminderTimeLabel => _pick({
        'am': 'የማስታወሻ ሰዓት',
        'om': 'Sa\'aatii yaadachiisaa',
        'ti': 'ሰዓት መዘኻኸሪ',
        'so': 'Waqtiga xasuusinta',
      }, 'Reminder time');

  String get reminderMsgLabel => _pick({
        'am': 'የማስታወሻ መልዕክት',
        'om': 'Ergaa yaadachiisaa',
        'ti': 'መልእኽቲ መዘኻኸሪ',
        'so': 'Fariinta xasuusinta',
      }, 'Reminder message');

  String get testAction => _pick({
        'am': 'ሞክር',
        'om': 'Yaali',
        'ti': 'ፈትን',
        'so': 'Tijaabi',
      }, 'Test');

  String get focusMode => _pick({
        'am': 'ሙሉ ስክሪን ንባብ',
        'om': 'Dubbisa Guutuu',
        'ti': 'ምሉእ ስክሪን ንባብ',
        'so': 'Akhris Buuxa',
      }, 'Focus Reading');

  String get showControls => _pick({
        'am': 'መቆጣጠሪያዎችን አሳይ',
        'om': "To'annoo Agarsiisi",
        'ti': 'መቆጻጸሪ ኣርኢ',
        'so': 'Muuji Xakamaynta',
      }, 'Show Controls');

  String get createPlanAction => _pick({
        'am': 'የራስዎን ዕቅድ ይፍጠሩ',
        'om': 'Karoora Kee Uumi',
        'ti': 'ናይ ባዕልኻ መደብ ፍጠር',
        'so': 'Abuur Qorshahaaga',
      }, 'Create your own plan');

  String get customPlansLabel => _pick({
        'am': 'የግል ዕቅዶቼ',
        'om': 'Karoorawwan Koo',
        'ti': 'ናይ ብሕቲ መደባተይ',
        'so': 'Qorshayaashayda',
      }, 'My custom plans');

  String get planTitleLabel => _pick({
        'am': 'የዕቅዱ ስም',
        'om': 'Maqaa Karooraa',
        'ti': 'ስም መደብ',
        'so': 'Magaca qorshaha',
      }, 'Plan name');

  String get planTitleHint => _pick({
        'am': 'ምሳሌ፡ የጧት ወንጌላት፣ የሳምንቱ መዝሙር…',
        'om': 'Fkn: Wangeela Ganamaa, Faarfannaa…',
        'ti': 'ንኣብ. ናይ ንግሆ ወንጌላት…',
        'so': 'Tusaale: Injiillada Subaxdii…',
      }, 'e.g. Morning Gospels, Daily Psalms…');

  String get chaptersPerDayLabel => _pick({
        'am': 'በቀን ምዕራፎች',
        'om': 'Boqonnaa guyyaatti',
        'ti': 'ምዕራፋት ኣብ መዓልቲ',
        'so': 'Cutubyo maalintii',
      }, 'Chapters per day');

  String get selectBooksLabel => _pick({
        'am': 'መጻሕፍት ይምረጡ',
        'om': 'Macaafota Filadhu',
        'ti': 'መጻሕፍቲ ምረጽ',
        'so': 'Dooro kutubta',
      }, 'Select books');

  String get wholeBiblePreset => _pick({
        'am': 'ሙሉ መጽሐፍ',
        'om': 'Guutuu Macaafaa',
        'ti': 'ምሉእ መጽሓፍ',
        'so': 'Kitaabka Oo Dhan',
      }, 'Whole Bible');

  String get gospelsPreset => _pick({
        'am': 'አራቱ ወንጌላት',
        'om': 'Wangeelota Arfan',
        'ti': 'ኣርባዕተ ወንጌላት',
        'so': 'Afarta Injiil',
      }, 'Gospels');

  String get createAndStartAction => _pick({
        'am': 'ፍጠርና ጀምር',
        'om': 'Uumiitii Jalqabi',
        'ti': 'ፍጠርን ጀምርን',
        'so': 'Abuur & Bilow',
      }, 'Create & Start');

  String get deletePlanAction => _pick({
        'am': 'ዕቅዱን አጥፋ',
        'om': 'Karoora Haqi',
        'ti': 'መደብ ደምስስ',
        'so': 'Tirtir qorshaha',
      }, 'Delete plan');

  String get daysWord => _pick({
        'am': 'ቀናት',
        'om': 'guyyoota',
        'ti': 'መዓልታት',
        'so': 'maalmood',
      }, 'days');

  String get chaptersWord => _pick({
        'am': 'ምዕራፎች',
        'om': 'boqonnaa',
        'ti': 'ምዕራፋት',
        'so': 'cutub',
      }, 'chapters');

  String get downloadNeedsInternet => _pick({
        'am': 'ተጨማሪ ትርጉሞችን ለማውረድ ኢንተርኔት እና Google Play ያስፈልጋል። ከወረደ በኋላ ያለ ኢንተርኔት ይሰራል።',
        'om': 'Hiikkaawwan dabalataa buufachuuf interneetii fi Google Play barbaachisa. Erga buufamee booda interneetii malee ni hojjeta.',
        'ti': 'ተወሳኺ ትርጉማት ንምውራድ ኢንተርኔትን Google Playን የድሊ። ድሕሪ ምውራዱ ብዘይ ኢንተርኔት ይሰርሕ።',
        'so': 'Soo dejinta tarjumaadaha dheeraadka ah waxay u baahan tahay internet iyo Google Play. Marka la soo dejiyo waxay u shaqaysaa internet la\'aan.',
      }, 'Internet and Google Play are required to download extra Bibles. Once installed, they work 100% offline.');

  String get storyStudioTitle => _pick({
        'am': 'የስቶሪ ካርድ አርታዒ',
        'om': 'Qopheessaa Kaardii Istoorii',
        'ti': 'መዳለዊ ካርድ ስቶሪ',
        'so': 'Tafatiraha Kaarka Sheekada',
      }, 'Story Card Studio');

  String get shareStoryImage => _pick({
        'am': 'ምስል ለስቶሪ አጋራ',
        'om': 'Suuraa Qoodi',
        'ti': 'ስእሊ ንስቶሪ ኣካፍል',
        'so': 'La Wadaag Sawirka',
      }, 'Share Story Image');

  String get backgroundLabel => _pick({
        'am': 'ዳራ',
        'om': 'Duuba',
        'ti': 'ድሕረ ባይታ',
        'so': 'Gadaal',
      }, 'Background');

  String get fontLabel => _pick({
        'am': 'ፊደል',
        'om': 'Qubee',
        'ti': 'ፊደል',
        'so': 'Far',
      }, 'Font');

  String get layoutLabel => _pick({
        'am': 'ቅርጽ',
        'om': 'Boca',
        'ti': 'ቅርጺ',
        'so': 'Qaabka',
      }, 'Layout');

  String get tuneLabel => _pick({
        'am': 'ዝርዝር',
        'om': 'Qindaa\'ina',
        'ti': 'ምትዕርራይ',
        'so': 'Hagaaji',
      }, 'Details');

  String get textSizeLabel => _pick({
        'am': 'የጽሑፍ መጠን',
        'om': 'Guddina Barreeffamaa',
        'ti': 'መጠን ጽሑፍ',
        'so': 'Cabbirka Qoraalka',
      }, 'Text size');

  String get showDailyBadgeLabel => _pick({
        'am': 'የዕለቱ ጥቅስ መለያ',
        'om': 'Mallattoo Caqasa Guyyaa',
        'ti': 'ምልክት ጥቕሲ መዓልቲ',
        'so': 'Calaamadda Aayadda Maanta',
      }, 'Verse of the Day badge');

  String get showVersionTagLabel => _pick({
        'am': 'የትርጉም ስም አሳይ',
        'om': 'Maqaa Hiikkaa Agarsiisi',
        'ti': 'ስም ትርጉም ኣርኢ',
        'so': 'Muuji magaca tarjumaadda',
      }, 'Show translation badge');

  String get personalNoteHint => _pick({
        'am': 'አጭር ማስታወሻ ወይም መልእክት ያክሉ (አማራጭ)',
        'om': 'Yaadannoo gabaabaa dabali (dirqama miti)',
        'ti': 'ሓጺር መዘኻኸሪ ወስኽ (ኣማራጺ)',
        'so': 'Ku dar qoraal gaaban (ikhtiyaari)',
      }, 'Add a short reflection (optional)');

  String formatDate(DateTime dt) {
    final weekdays = switch (lang) {
      'am' => const ['ሰኞ', 'ማክሰኞ', 'ረቡዕ', 'ሐሙስ', 'ዓርብ', 'ቅዳሜ', 'እሑድ'],
      'om' => const ['Wixata', 'Kibxata', 'Roobii', 'Kamisa', 'Jimaata', 'Sanbata', 'Dilbata'],
      'ti' => const ['ሰኑይ', 'ሰሉስ', 'ረቡዕ', 'ሓሙስ', 'ዓርቢ', 'ቀዳም', 'ሰንበት'],
      'so' => const ['Isniin', 'Talaado', 'Arbaco', 'Khamiis', 'Jimco', 'Sabti', 'Axad'],
      _ => const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
    };
    final months = switch (lang) {
      'am' => const [
          'ጃንዋሪ', 'ፌብሩዋሪ', 'ማርች', 'ኤፕሪል', 'ሜይ', 'ጁን',
          'ጁላይ', 'ኦገስት', 'ሴፕቴምበር', 'ኦክቶበር', 'ኖቬምበር', 'ዲሴምበር',
        ],
      'om' => const [
          'Amajjii', 'Guraandhala', 'Bitootessa', 'Ebla', 'Caamsaa', 'Waxabajjii',
          'Adoolessa', 'Hagayya', 'Fulbaana', 'Onkoloolessa', 'Sadaasa', 'Muddee',
        ],
      'ti' => const [
          'ጥሪ', 'ለካቲት', 'መጋቢት', 'ሚያዝያ', 'ጉንበት', 'ሰነ',
          'ሓምለ', 'ነሓሰ', 'መስከረም', 'ጥቅምቲ', 'ሕዳር', 'ታሕሳስ',
        ],
      'so' => const [
          'Janaayo', 'Febraayo', 'Maarso', 'Abriil', 'Maayo', 'Juun',
          'Luulyo', 'Agoosto', 'Sebtembar', 'Oktoobar', 'Nofembar', 'Disembar',
        ],
      _ => const [
          'January', 'February', 'March', 'April', 'May', 'June',
          'July', 'August', 'September', 'October', 'November', 'December',
        ],
    };
    return '${weekdays[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]}';
  }

  String get dailyVersePlaceholder => _pick({
        'am': 'መጽሐፍ ቅዱስ ሲከፈት የዕለቱ ጥቅስ እዚህ ይታያል።',
        'om': 'Yeroo Macaafni Qulqulluun banamu caqasni guyyaa asitti mul\'ata.',
        'ti': 'መጽሓፍ ቅዱስ ምስ ተኸፍተ ጥቕሲ መዓልቲ ኣብዚ ክርአ እዩ።',
        'so': 'Aayadda maanta halkan ayay ka muuqan doontaa marka Kitaabka la furo.',
      }, 'Your verse will appear once the Bible has opened.');

  String reminderSetFor(String time) => _pick({
        'am': 'ለ $time ማስታወሻ ተዘጋጅቷል',
        'om': 'Yaadachiisaan sa\'aatii $time irra kaa\'ameera',
        'ti': 'ን $time መዘኻኸሪ ተዳልዩ ኣሎ',
        'so': 'Xasuusinta waxaa loo dejiyay $time',
      }, 'Reminder set for $time');

  String get allowNotificationsMsg => _pick({
        'am': 'የዕለት ማስታወሻዎችን ለማብራት እባክዎ ማሳወቂያዎችን ይፍቀዱ።',
        'om': 'Yaadachiisa guyyaa banuuf beeksisa hayyami.',
        'ti': 'መዓልታዊ መዘኻኸሪ ንምውላዕ በጃኻ መፍለጢ ፍቐድ።',
        'so': 'Fadlan u ogolow ogeysiisyada si aad u daarato xasuusinta maalinlaha.',
      }, 'Please allow notifications to enable daily reminders.');

  String streakDaysLabel(int days) => _pick({
        'am': 'ተከታታይ $days ቀናት ንባብ',
        'om': 'Walitti aansuun guyyoota $days dubbisteetta',
        'ti': 'ተኸታታሊ $days መዓልታት ንባብ',
        'so': 'Akhris joogto ah $days maalmood',
      }, '$days day reading streak');

  String get youReadTodayLabel => _pick({
        'am': 'ዛሬ አንብበዋል',
        'om': 'Har\'a dubbisteetta',
        'ti': 'ሎሚ ኣንቢብካ ኣለኻ',
        'so': 'Maanta waad akhriday',
      }, 'You read today');

  String get readyToReadLabel => _pick({
        'am': 'ለዛሬው ንባብ ዝግጁ ነዎት',
        'om': 'Dubbisa har\'aaf qophaa\'aadha',
        'ti': 'ንንባብ ሎሚ ድሉው ኢኻ',
        'so': 'Diyaar u ah akhriska maanta',
      }, 'Ready for today\'s reading');

  String dailyReminderScheduled(String time) => _pick({
        'am': 'የዕለት ማስታወሻ በ $time ተቀምጧል',
        'om': 'Yaadachiisaan guyyaa sa\'aatii $time irratti qophaa\'eera',
        'ti': 'መዓልታዊ መዘኻኸሪ ብ $time ተሰሪዑ ኣሎ',
        'so': 'Xasuusinta maalinlaha waxaa la qorsheeyay $time',
      }, 'Daily reminder scheduled for $time');

  String get dailyReminderOffLabel => _pick({
        'am': 'የዕለት ማስታወሻ አሁን ጠፍቷል',
        'om': 'Yaadachiisaan guyyaa amma cufaadha',
        'ti': 'መዓልታዊ መዘኻኸሪ ሕጂ ጠፊኡ ኣሎ',
        'so': 'Xasuusinta maalinlaha hadda way dansan tahay',
      }, 'Daily reminder is currently off');

  String get reminderDefaultHint => _pick({
        'am': 'ዛሬ ከቃሉ ጋር ጥቂት ጊዜ ይውሰዱ።',
        'om': 'Har\'a yeroo gabaabaa Sagalee Waaqayyoo wajjin dabarsi.',
        'ti': 'ሎሚ ምስ ቃል ኣምላኽ ቁሩብ ግዜ ኣሕልፍ።',
        'so': 'Maanta waqti deggan la qaado Qoraalka.',
      }, 'Take a quiet moment with Scripture today.');

  String get notificationNotGrantedMsg => _pick({
        'am': 'የማሳወቂያ ፈቃድ አልተሰጠም።',
        'om': 'Hayyamni beeksisaa hin kennamne.',
        'ti': 'ፍቓድ መፍለጢ ኣይተዋህበን።',
        'so': 'Ogolaanshaha ogeysiiska lama siin.',
      }, 'Notification permission not granted.');

  String get testReminderSentMsg => _pick({
        'am': 'የሙከራ ማስታወሻ ተልኳል',
        'om': 'Yaadachiisaan yaalii ergameera',
        'ti': 'ናይ ፈተነ መዘኻኸሪ ተላኢኹ',
        'so': 'Xasuusinta tijaabada waa la diray',
      }, 'Test reminder sent');

  String get reminderSavedMsg => _pick({
        'am': 'ማስታወሻ ተቀምጧል',
        'om': 'Yaadachiisaan olkaa\'ameera',
        'ti': 'መዘኻኸሪ ተዓቂቡ',
        'so': 'Xasuusinta waa la keydiyay',
      }, 'Reminder saved');

  String get outsideTranslationScope => _pick({
        'am': 'አሁን ባለው ትርጉም ውስጥ የለም',
        'om': 'Hiikkaa ammaa keessa hin jiru',
        'ti': 'ኣብ ናይ ሕጂ ትርጉም የለን',
        'so': 'Kuma jiro tarjumaadda hadda jirta',
      }, 'Outside current translation scope');

  String get verseNotInTranslation => _pick({
        'am': 'ይህ ጥቅስ በዚህ ትርጉም ውስጥ የለም።',
        'om': 'Caqasni kun hiikkaa kana keessa hin jiru.',
        'ti': 'እዚ ጥቕሲ ኣብዚ ትርጉም የለን።',
        'so': 'Aayaddani kuma jirto tarjumaaddan.',
      }, 'This verse is not in this translation.');

  String get libraryLicenseNote => _pick({
        'am': 'ክፍት ፈቃድ ያላቸውን ጽሑፎች ከምንጭ ማሳወቂያ ጋር ማጋራት ይቻላል። በአታሚ የተገደቡ እትሞች ለግል፣ ለንግድ ላልሆነ ንባብ ብቻ ናቸው።',
        'om': 'Barreeffamoonni hayyama banaa qaban madda isaanii waliin qoodamuu danda\'u. Maxxansiwwan dhaabbilee dhuunfaa dubbisa dhuunfaa qofaaf oolu.',
        'ti': 'ክፉት ፍቓድ ዘለዎም ጽሑፋት ምስ ምንጮም ክካፈሉ ይኽእሉ። ብኣሕተምቲ ዝተገደቡ ሕታማት ንብሕታዊ ዘይንግዳዊ ንባብ ጥራይ እዮም።',
        'so': 'Qoraallada ruqsadda furan waa la wadaagi karaa iyadoo la xusayo isha. Daabacaadaha xaddidan waxaa loogu talagalay akhris gaar ah oo aan ganacsi ahayn.',
      }, 'Open-licensed texts may be shared with attribution. Publisher-restricted editions are for personal, non-commercial reading.');

  String stylesCountLabel(int n) => _pick({
        'am': '$n ቅርጾች',
        'om': 'akaakuu $n',
        'ti': '$n ቅርጽታት',
        'so': '$n qaab',
      }, '$n styles');

  String get fontSampleLocalized => _pick({
        'am': 'በመጀመሪያ ቃል ነበረ፤ ቃልም በእግዚአብሔር ዘንድ ነበረ።',
        'om': 'Sagalichi jalqaba waan hundumaa dura ture; sagalichi Waaqayyo bira ture.',
        'ti': 'ብመጀመርታ ቃል ነበረ፤ እቲ ቃል ድማ ኣብ ኣምላኽ ነበረ።',
        'so': 'Bilowgii waxaa jiray Erayga, Erayguna wuxuu la jiray Ilaah.',
      }, 'In the beginning was the Word, and the Word was with God.');

  String get fontRecommendedForBible => _pick({
        'am': 'ለአሁኑ መጽሐፍ ቅዱስ የሚመከር',
        'om': 'Kan Macaafa ammaa irratti gorfame',
        'ti': 'ንናይ ሕጂ መጽሓፍ ቅዱስ ዝምከር',
        'so': 'Lagula talinayo Kitaabka hadda',
      }, 'Recommended for this Bible');

  String fontForBibleLanguage(String languageName) => _pick({
        'am': 'የአሁኑ ቋንቋ፡ $languageName',
        'om': 'Afaan ammaa: $languageName',
        'ti': 'ቋንቋ ናይ ሕጂ፡ $languageName',
        'so': 'Luqadda hadda: $languageName',
      }, 'Current Bible language: $languageName');

  String get noteHintText => _pick({
        'am': 'ማስታወሻዎ…',
        'om': 'Yaadannoo kee…',
        'ti': 'መዘኻኸሪኻ…',
        'so': 'Qoraalkaaga…',
      }, 'Your note…');

  String get studyNoteTitleHint => _pick({
        'am': 'ርዕስ (ምሳሌ፡ የእሑድ ስብከት)',
        'om': 'Mata duree (fkn: Lallaba Dilbataa)',
        'ti': 'ኣርእስቲ (ንኣብ. ስብከት ሰንበት)',
        'so': 'Cinwaan (tusaale: Wacdiga Axadda)',
      }, 'Title (e.g. Sunday Sermon, Faith Study)');

  String get studyNoteBodyHint => _pick({
        'am': 'ሐሳብዎን፣ ጸሎትዎን ወይም ማብራሪያ ይጻፉ…',
        'om': 'Yaada kee, kadhannaa ykn ibsa barreessi…',
        'ti': 'ሓሳብካ፣ ጸሎትካ ወይ መብርሂ ጽሓፍ…',
        'so': 'Qor fikradahaaga, ducada, ama sharaxaadda…',
      }, 'Write your reflections, prayers, or outline…');

  String get untitledLabel => _pick({
        'am': 'ያለ ርዕስ',
        'om': 'Mata duree malee',
        'ti': 'ብዘይ ኣርእስቲ',
        'so': 'Cinwaan la\'aan',
      }, 'Untitled');

  String get noMatchingNotesLabel => _pick({
        'am': 'ተዛማጅ ማስታወሻዎች አልተገኙም',
        'om': 'Yaadannoon walsimu hin argamne',
        'ti': 'ዝመሳሰል መዘኻኸሪ ኣይተረኽበን',
        'so': 'Qoraal u dhigma lama helin',
      }, 'No matching study notes');

  String get noStudyNotesYetLabel => _pick({
        'am': 'ገና የጥናት ማስታወሻ የለም',
        'om': 'Ammaaf yaadannoon qo\'annoo hin jiru',
        'ti': 'ክሳብ ሕጂ መዘኻኸሪ መጽናዕቲ የለን',
        'so': 'Weli ma jiraan qoraallo daraasad ah',
      }, 'No study notes yet');

  String get noStudyNotesSubtitleLabel => _pick({
        'am': 'አዲስ የጥናት ወይም የስብከት ማስታወሻ ለመጻፍ ይንኩ።',
        'om': 'Yaadannoo qo\'annoo haaraa barreessuuf tuqi.',
        'ti': 'ሓድሽ መዘኻኸሪ መጽናዕቲ ንምጽሓፍ ጠውቕ።',
        'so': 'Taabo si aad u qorto qoraal daraasad ah oo cusub.',
      }, 'Tap New Note to write a sermon or study note.');

  String get writeNoteAction => _pick({
        'am': 'ማስታወሻ ጻፍ',
        'om': 'Yaadannoo barreessi',
        'ti': 'መዘኻኸሪ ጽሓፍ',
        'so': 'Qor qoraal',
      }, 'Write note');

  String get retryAction => _pick({
        'am': 'እንደገና ሞክር',
        'om': 'Irra deebi\'ii yaali',
        'ti': 'ዳግም ፈትን',
        'so': 'Isku day mar kale',
      }, 'Retry');

  String get offlineLibraryBanner => _pick({
        'am': 'ዋናዎቹ 3 ትርጉሞች ያለ ኢንተርኔት ይሰራሉ። ሌሎች ትርጉሞች አንዴ በኢንተርኔት ከወረዱ በኋላ ከመስመር ውጭ ይሰራሉ።',
        'om': 'Hiikkaawwan bu\'uuraa 3n interneetii malee ni hojjetu. Kanneen biroo interneetiin al tokko buufatamuu qabu; sana booda interneetii malee ni hojjetu.',
        'ti': 'እቶም 3 ቀንዲ ትርጉማት ብዘይ ኢንተርኔት ይሰርሑ። ካልኦት ትርጉማት ብኢንተርኔት ምስ ወረዱ ብዘይ ኢንተርኔት ይሰርሑ።',
        'so': 'Saddexda tarjumaad ee aasaasiga ah waxay shaqeeyaan internet la\'aan. Kuwa kale mar ayay internet ku soo degaan, kadibna waa offline.',
      }, 'Default Bibles always work offline. Other versions download once over the internet, then stay available offline.');

  String get studyPackSection => _pick({
        'am': 'የጥናት ይዘት',
        'om': 'Qabiyyee Qorannoo',
        'ti': 'ትሕዝቶ ትምህርቲ',
        'so': 'Macluumaadka Daraasadda',
      }, 'Study content');

  String get studyPackTitle => _pick({
        'am': 'ጥናት፣ አባቶች እና መዝገበ ቃላት',
        'om': 'Qorannoo, Abbootii fi Galmee Jechootaa',
        'ti': 'ትምህርቲ፣ ኣቦታትን መዝገበ ቃላትን',
        'so': 'Daraasad, Aabayaasha iyo Qaamuuska',
      }, 'Study, Fathers & Dictionary');

  String get studyPackSubtitle => _pick({
        'am': 'ጥቅስ ማብራሪያ፣ የቤተክርስቲያን አባቶች እና Strong\'s። አንዴ ካወረዱ በኋላ ከመስመር ውጭ ይሰራል።',
        'om': 'Ibsa keewwataa, abbootii mana kiristaanaa fi Strong\'s. Al tokko buufadhu; sana booda offline.',
        'ti': 'መብርሂ ጥቕሲ፣ ኣቦታት ቤተ ክርስቲያንን Strong\'sን። ሓደ ግዜ ምስ ወረደ ብዘይ ኢንተርኔት ይሰርሕ።',
        'so': 'Faahfaahinta aayadaha, aabayaasha kaniisadda iyo Strong\'s. Mar soo deji, kadibna offline.',
      }, 'Verse explanations, Church Fathers, and Strong\'s. Download once, then offline.');

  String get studyPackInstalled => _pick({
        'am': 'ተጭኗል · ከመስመር ውጭ ዝግጁ',
        'om': 'Ni buufame · Interneetii malee qophaa\'aa',
        'ti': 'ተጸዒኑ · ብዘይ ኢንተርኔት ድሉው',
        'so': 'Waa la rakibay · Offline diyaar',
      }, 'Installed · Ready offline');

  String get studyPackDownload => _pick({
        'am': 'የጥናት ይዘት አውርድ',
        'om': 'Qabiyyee qorannoo buufadhu',
        'ti': 'ትሕዝቶ ትምህርቲ ኣውርድ',
        'so': 'Soo deji macluumaadka daraasadda',
      }, 'Download study content');

  String get studyPackNeeded => _pick({
        'am': 'ይህ ባህሪ የጥናት ይዘት ማውረድ ይፈልጋል። አንዴ ካወረዱ በኋላ ያለ ኢንተርኔት ይሰራል።',
        'om': 'Amalli kun qabiyyee qorannoo buufachuu barbaada. Al tokko buufatamuu qaba; sana booda interneetii malee ni hojjeta.',
        'ti': 'እዚ ባህሪ እዚ ትሕዝቶ ትምህርቲ ምውራድ የድሊ። ሓደ ግዜ ምስ ወረደ ብዘይ ኢንተርኔት ይሰርሕ።',
        'so': 'Astaamahan wuxuu u baahan yahay soo dejinta macluumaadka daraasadda. Mar soo deji, kadibna waa offline.',
      }, 'This feature needs the study pack. Download once, then it works fully offline.');

  String get downloadErrorOffline => _pick({
        'am': 'ኢንተርኔት የለም። ይህንን ትርጉም ለማውረድ እባክዎ ከኢንተርኔት ጋር ይገናኙ።',
        'om': 'Interneetiin hin jiru. Macaafa kana buufachuuf interneetii qabsiisiitii irra deebi\'ii yaali.',
        'ti': 'ኢንተርኔት የለን። ነዚ ትርጉም ንምውራድ ብኢንተርኔት ተራኺብካ ደጊምካ ፈትን።',
        'so': 'Internet ma jiro. Fadlan ku xirnow internetka si aad u soo dejiso tarjumaaddan.',
      }, 'No internet connection. Connect to the internet to download this version.');

  String get downloadErrorStorage => _pick({
        'am': 'በስልክዎ ላይ በቂ ቦታ የለም። እባክዎ ቦታ አጽድተው እንደገና ይሞክሩ።',
        'om': 'Bilbila kee irratti iddoon duwwaan gahaan hin jiru.',
        'ti': 'ኣብ ስልክኻ እኹል ቦታ የለን።',
        'so': 'Meel bannaan oo ku filan kama jirto taleefankaaga.',
      }, 'Not enough free storage on this device to install this version.');

  String get downloadErrorPlayStore => _pick({
        'am': 'ይህን ትርጉም ለማውረድ Google Play እና ኢንተርኔት ያስፈልጋሉ።',
        'om': 'Buufachuuf Google Play fi interneetiin barbaachisaadha.',
        'ti': 'ንምውራድ Google Playን ኢንተርኔትን የድሊ።',
        'so': 'Soo dejintu waxay u baahan tahay Google Play iyo internet.',
      }, 'Downloads require Google Play Store and an active internet connection.');

  String get downloadErrorTimeout => _pick({
        'am': 'ማውረዱ ዘግይቷል። እባክዎ ኢንተርኔትዎን አረጋግጠው እንደገና ይሞክሩ።',
        'om': 'Buufachuun yeroo fudhateera. Interneeta kee mirkaneessiitii yaali.',
        'ti': 'ምውራድ ደንጒዩ። ኢንተርኔትካ ኣረጋጊጽካ ፈትን።',
        'so': 'Soo dejintu way daahday. Hubi internetkaaga oo isku day mar kale.',
      }, 'Download timed out. Check your connection and try again.');

  String get preparingScripture => _pick({
        'am': 'ቃሉን በማዘጋጀት ላይ…',
        'om': 'Macaafa qopheessaa jira…',
        'ti': 'መጽሓፍ ቅዱስ የዳሉ ኣሎ…',
        'so': 'Diyaarinta Qoraalka…',
      }, 'Preparing Scripture…');

  // --- Extra UI polish ---
  String get autoFollowBibleLabel => _pick({
        'am': 'ራስ-ሰር (የመጽሐፍ ቅዱስ ቋንቋን ተከተል)',
        'om': 'Ofiin (Afaan Macaafaa hordofi)',
        'ti': 'ባዕላዊ (ቋንቋ መጽሓፍ ቅዱስ ሰዓብ)',
        'so': 'Toos ah (Raac luqadda Kitaabka)',
      }, 'Auto (Follow Bible Version)');

  String get clearAction => _pick({
        'am': 'አጽዳ',
        'om': 'Qulqulleessi',
        'ti': 'ኣጽሪ',
        'so': 'Nadiifi',
      }, 'Clear');

  String get optionsAction => _pick({
        'am': 'አማራጮች',
        'om': 'Filannoowwan',
        'ti': 'ኣማራጺታት',
        'so': 'Xulashooyinka',
      }, 'Options');

  String get editNoteAction => _pick({
        'am': 'ማስታወሻ አርትዕ',
        'om': 'Yaadannoo gulaali',
        'ti': 'መዘኻኸሪ ኣርትዕ',
        'so': 'Wax ka beddel qoraalka',
      }, 'Edit note');

  String get filterAll => _pick({
        'am': 'ሁሉም',
        'om': 'Hunda',
        'ti': 'ኩሉ',
        'so': 'Dhammaan',
      }, 'All');

  String get filterHebrew => _pick({
        'am': 'ዕብራይስጥ (H)',
        'om': 'Ibraayisxii (H)',
        'ti': 'እብራይስጢ (H)',
        'so': 'Cibraani (H)',
      }, 'Hebrew (H)');

  String get filterGreek => _pick({
        'am': 'ግሪክ (G)',
        'om': 'Girikii (G)',
        'ti': 'ግሪኽ (G)',
        'so': 'Giriig (G)',
      }, 'Greek (G)');

  String get noStrongsFoundTitle => _pick({
        'am': 'ምንም ቃል አልተገኘም',
        'om': 'Jechi hin argamne',
        'ti': 'ዝኾነ ቃል ኣይተረኽበን',
        'so': 'Erey lama helin',
      }, 'No entries found');

  String get noStrongsFoundSubtitle => _pick({
        'am': 'እንደ H430 ወይም G26 ያለ የስትሮንግ ቁጥር ወይም የእንግሊዝኛ ቃል ይሞክሩ።',
        'om': 'Lakkoofsa Strong kan akka H430 ykn G26, yookaan jecha Ingiliffaa yaali.',
        'ti': 'ከም H430 ወይ G26 ዝበለ ቁጽሪ ስትሮንግ ወይ ቃል እንግሊዝኛ ፈትን።',
        'so': 'Isku day lambarka Strong sida H430 ama G26, ama erey Ingiriisi ah.',
      }, 'Try a Strong number like H430 or G26, or an English word.');

  String get metaPackageLabel => _pick({
        'am': 'ጥቅል',
        'om': 'Paakeejii',
        'ti': 'ጥቕላል',
        'so': 'Xirmo',
      }, 'Package');

  String get metaDeveloperLabel => _pick({
        'am': 'አበልጻጊ',
        'om': 'Misoomsaa',
        'ti': 'ኣማዕባሊ',
        'so': 'Horumariye',
      }, 'Developer');

  String get metaUpdatedLabel => _pick({
        'am': 'የተሻሻለበት',
        'om': 'Haaromfame',
        'ti': 'ዝተመሓየሸሉ',
        'so': 'La cusboonaysiiyay',
      }, 'Updated');

  String get storyImageFailed => _pick({
        'am': 'የስቶሪ ምስሉን መፍጠር አልተቻለም። እባክዎ እንደገና ይሞክሩ።',
        'om': 'Suuraa istoorii uumuun hin danda\'amne. Maaloo irra deebi\'ii yaali.',
        'ti': 'ስእሊ ስቶሪ ምፍጣር ኣይተኻእለን። በጃኻ ዳግም ፈትን።',
        'so': 'Lama abuuri karin sawirka sheekada. Fadlan mar kale isku day.',
      }, 'Could not create story image. Please try again.');

  String systemPresetSubtitle(String presetName) => _pick({
        'am': 'የስልኩ ገጽታ ($presetName)',
        'om': 'Bifa bilbilaa ($presetName)',
        'ti': 'መልክዕ ስልኪ ($presetName)',
        'so': 'Habka taleefanka ($presetName)',
      }, 'System ($presetName)');

  String get darkWord => _pick({
        'am': 'ጨለማ',
        'om': 'Dukkana',
        'ti': 'ጸሊም',
        'so': 'Madow',
      }, 'Dark');

  String get lightWord => _pick({
        'am': 'ብርሃን',
        'om': 'Ifaa',
        'ti': 'ብሩህ',
        'so': 'Iftiin',
      }, 'Light');

  String get offWord => _pick({
        'am': 'ጠፍቷል',
        'om': 'Cufaadha',
        'ti': 'ጠፊኡ',
        'so': 'Dansan',
      }, 'Off');

  String get libraryLanguagesHint => _pick({
        'am': 'አማርኛ፣ ኦሮምኛ፣ እንግሊዝኛ እና ሌሎችም',
        'om': 'Afaan Oromoo, Amaariffa, Ingiliffa fi kan biroo',
        'ti': 'ትግርኛ፣ ኣምሓርኛ፣ እንግሊዝኛን ካልኦትን',
        'so': 'Soomaali, Amxaari, Oromo, Ingiriisi iyo kuwo kale',
      }, 'Oromo, Amharic, English and more');

  String extraBiblesDownloaded(int count) => _pick({
        'am': '$count ተጨማሪ ${count == 1 ? 'መጽሐፍ ቅዱስ ወርዷል' : 'መጻሕፍት ወርደዋል'}',
        'om': 'Macaafni dabalataa $count buufameera',
        'ti': '$count ተወሳኺ ${count == 1 ? 'መጽሓፍ ወሪዱ' : 'መጻሕፍቲ ወሪዶም'}',
        'so': '$count kitaab oo dheeraad ah ayaa la soo dejiyay',
      }, '$count extra ${count == 1 ? 'Bible' : 'Bibles'} downloaded');

  String fontCategoryLabel(String category) {
    return switch (category) {
      'All' => filterAll,
      'Ethiopic' => _pick({
          'am': 'ኢትዮጵያዊ (ግዕዝ)',
          'om': 'Itoophiyaa (Gi\'iizii)',
          'ti': 'ግዕዝ / ኢትዮጵያዊ',
          'so': 'Itoobiya (Ge\'ez)',
        }, 'Ethiopic'),
      'Serif' => _pick({
          'am': 'ሴሪፍ',
          'om': 'Seeriif',
          'ti': 'ሴሪፍ',
          'so': 'Serif',
        }, 'Serif'),
      'Sans' => _pick({
          'am': 'ሳንስ (ቀላል)',
          'om': 'Saans (Salphaa)',
          'ti': 'ሳንስ (ንጹር)',
          'so': 'Sans',
        }, 'Sans'),
      'Study' => _pick({
          'am': 'ጥናት',
          'om': 'Qo\'annaa',
          'ti': 'መጽናዕቲ',
          'so': 'Daraasad',
        }, 'Study'),
      'Expressive' => _pick({
          'am': 'ውብ ጽሕፈት',
          'om': 'Miidhagaa',
          'ti': 'ምልኩዕ ጽሕፈት',
          'so': 'Qurux',
        }, 'Expressive'),
      _ => category,
    };
  }
}
