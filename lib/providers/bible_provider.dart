import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/l10n/app_strings.dart';
import '../core/services/cross_reference_service.dart';
import '../core/services/daily_verse_service.dart';
import '../core/services/play_asset_pack_service.dart';
import '../core/services/reminder_service.dart';
import '../core/services/storage_service.dart';
import '../core/services/study_pack_service.dart';
import '../core/utils/verse_text.dart';
import '../data/models/bible_models.dart';
import '../data/models/bible_version_models.dart';
import '../data/plans/reading_plans.dart';
import '../data/repositories/bible_repository.dart';

class BibleProvider with ChangeNotifier {
  final BibleRepository _repository = BibleRepository();
  final StorageService _storageService = StorageService();
  final DailyVerseService _dailyVerseService = DailyVerseService();

  List<Book> _books = [];
  List<Verse> _verses = [];
  List<Verse> _bookmarks = [];
  List<Verse> _highlights = [];
  List<Verse> _searchResults = [];
  List<BibleVersion> _availableVersions = [];
  List<String> _defaultIds = const ['nasv', 'engkjv', 'macqul'];
  List<Map<String, dynamic>> _notes = [];
  List<Map<String, dynamic>> _allNotes = [];
  List<Map<String, dynamic>> _studyNotes = [];
  List<Map<String, dynamic>> _history = [];
  List<String> _compareIds = [];

  bool _isLoading = false;
  bool _isInitializing = false;
  String? _loadingMessage;
  String? _errorMessage;
  String _currentTranslation = 'nasv';
  String? _cachedLanguageCode;
  String? _installingId;

  BibleProvider({SharedPreferences? initialPrefs}) {
    if (initialPrefs != null) {
      _currentTranslation =
          initialPrefs.getString('last_translation') ?? _currentTranslation;
      _cachedLanguageCode = initialPrefs.getString('last_translation_lang');
    }
  }
  double? _installProgress;
  PackErrorKind? _installErrorKind;
  String? _installErrorDetail;

  final Set<String> _readChapters = {};
  Book? _currentBook;
  int? _currentChapter;

  int _streak = 0;
  String? _lastReadDay;
  Verse? _dailyVerse;
  bool _familyMode = false;
  bool _reminderEnabled = false;
  int _reminderHour = 20;
  int _reminderMinute = 0;
  String _reminderMessage = 'Take a quiet moment with Scripture today.';

  String? _activePlanId;
  int _activePlanDay = 1;
  List<int> _planCompletedDays = [];
  List<ReadingPlan> _customPlans = [];

  // Parallel reader state (left & right by default)
  bool _parallelEnabled = false;
  String _parallelTranslation = 'engkjv';
  List<Book> _parallelBooks = [];
  Book? _parallelBook;
  int _parallelChapter = 1;
  List<Verse> _parallelVerses = [];
  bool _parallelSynced = true;
  double _parallelRatio = 0.5;
  bool _parallelSideBySide = true;
  bool _parallelSwapped = false;
  bool _parallelLoading = false;
  String? _parallelError;

  // Inline cross-references expanded per verse key ("BOOK.CH.V")
  final Set<String> _expandedCrossRefs = {};

  Map<String, dynamic> get readingStats => {
        'totalBookmarks': _bookmarks.length,
        'totalHighlights': _highlights.length,
        'totalNotes': _notes.length + _studyNotes.length,
        'chaptersRead': _readChapters.length,
        'currentBookProgress': bookProgress,
        'streak': _streak,
      };

  List<Book> get books => _books;
  List<Verse> get verses => _verses;
  List<Verse> get bookmarks => _bookmarks;
  List<Verse> get highlights => _highlights;
  List<Verse> get searchResults => _searchResults;
  List<BibleVersion> get availableVersions => _availableVersions;
  List<BibleVersion> get downloadedVersions =>
      _availableVersions.where((v) => v.isDownloaded).toList();
  List<BibleVersion> get optionalVersions =>
      _availableVersions.where((v) => !v.bundled).toList();

  /// The three always-offline defaults for the home version card.
  List<BibleVersion> get defaultVersions {
    final byId = {for (final v in _availableVersions) v.id: v};
    final ordered = <BibleVersion>[
      for (final id in _defaultIds)
        if (byId.containsKey(id)) byId[id]!,
    ];
    if (ordered.isNotEmpty) return ordered;
    return _availableVersions.where((v) => v.bundled).toList();
  }

  List<BibleVersion> get extraDownloadedVersions =>
      downloadedVersions.where((v) => !v.bundled).toList();

  /// Version picker: always keep defaults, then append any extra downloads.
  List<BibleVersion> get versionCardVersions {
    final seen = <String>{};
    final out = <BibleVersion>[];
    for (final v in defaultVersions) {
      if (seen.add(v.id)) out.add(v);
    }
    for (final v in extraDownloadedVersions) {
      if (seen.add(v.id)) out.add(v);
    }
    if (out.isNotEmpty) return out;
    return downloadedVersions;
  }

  /// Versions shown when picking a parallel version (defaults + downloads).
  List<BibleVersion> get parallelPickerVersions {
    final seen = <String>{};
    final out = <BibleVersion>[];
    for (final v in defaultVersions) {
      if (seen.add(v.id)) out.add(v);
    }
    for (final v in downloadedVersions) {
      if (seen.add(v.id)) out.add(v);
    }
    return out;
  }

  List<Map<String, dynamic>> get notes => _notes;
  List<Map<String, dynamic>> get allNotes => _allNotes;
  List<Map<String, dynamic>> get studyNotes => _studyNotes;
  List<Map<String, dynamic>> get history => _history;
  List<String> get compareIds => List.unmodifiable(_compareIds);

  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String? get loadingMessage => _loadingMessage;
  String? get errorMessage => _errorMessage;
  String get currentTranslation => _currentTranslation;
  String? get installingId => _installingId;
  double? get installProgress => _installProgress;
  PackErrorKind? get installErrorKind => _installErrorKind;
  String? get installErrorDetail => _installErrorDetail;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearInstallError() {
    _installErrorKind = null;
    _installErrorDetail = null;
  }

  String localizedInstallError(AppStrings s) {
    return switch (_installErrorKind) {
      PackErrorKind.offline => s.downloadErrorOffline,
      PackErrorKind.lowStorage => s.downloadErrorStorage,
      PackErrorKind.playStoreRequired => s.downloadErrorPlayStore,
      PackErrorKind.timeout => s.downloadErrorTimeout,
      _ => s.downloadNeedsInternet,
    };
  }
  Book? get currentBook => _currentBook;
  int? get currentChapter => _currentChapter;

  int get streak => _streak;
  String? get lastReadDay => _lastReadDay;
  Verse? get dailyVerse => _dailyVerse;
  bool get familyMode => _familyMode;
  bool get reminderEnabled => _reminderEnabled;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;
  String get reminderMessage => _reminderMessage;

  String? get activePlanId => _activePlanId;
  int get activePlanDay => _activePlanDay;
  List<int> get planCompletedDays => List.unmodifiable(_planCompletedDays);
  List<ReadingPlan> get customPlans => List.unmodifiable(_customPlans);
  List<ReadingPlan> get allPlans => [..._customPlans, ...ReadingPlans.all];
  ReadingPlan? get activePlan => ReadingPlans.byId(_activePlanId, _customPlans);

  // Parallel reader getters
  bool get parallelEnabled => _parallelEnabled;
  String get parallelTranslation => _parallelTranslation;
  List<Book> get parallelBooks => _parallelBooks;
  Book? get parallelBook => _parallelBook;
  int get parallelChapter => _parallelChapter;
  List<Verse> get parallelVerses => _parallelVerses;
  bool get parallelSynced => _parallelSynced;
  double get parallelRatio => _parallelRatio;
  bool get parallelSideBySide => _parallelSideBySide;
  bool get parallelSwapped => _parallelSwapped;
  bool get parallelLoading => _parallelLoading;
  String? get parallelError => _parallelError;

  bool isCrossRefExpanded(Verse verse) =>
      _expandedCrossRefs.contains(verse.id);

  void toggleCrossRef(Verse verse) {
    if (_expandedCrossRefs.contains(verse.id)) {
      _expandedCrossRefs.remove(verse.id);
    } else {
      _expandedCrossRefs.add(verse.id);
    }
    notifyListeners();
  }

  void closeCrossRef(Verse verse) {
    if (_expandedCrossRefs.remove(verse.id)) {
      notifyListeners();
    }
  }

  BibleVersion? get parallelVersion {
    for (final v in _availableVersions) {
      if (v.id == _parallelTranslation) return v;
    }
    return null;
  }

  bool get isParallelRtl => parallelVersion?.textDirection == 'rtl';

  bool get readToday {
    final today = _dayKey(DateTime.now());
    return _lastReadDay == today;
  }

  String? get continueLabel {
    if (_currentBook == null || _currentChapter == null) return null;
    return '${_currentBook!.name} $_currentChapter';
  }

  BibleVersion? get currentVersion {
    if (_availableVersions.isEmpty) return null;
    return _availableVersions.firstWhere(
      (v) => v.id == _currentTranslation,
      orElse: () => _availableVersions.first,
    );
  }

  String? get currentLanguageCode =>
      currentVersion?.languageCode ?? _cachedLanguageCode;

  bool get isRtl => currentVersion?.textDirection == 'rtl';
  bool get hasDeuterocanon =>
      _books.any((b) => b.testament == Testament.deuterocanonical);

  double get bookProgress {
    if (_currentBook == null ||
        _currentChapter == null ||
        _currentBook!.chapterCount == 0) {
      return 0.0;
    }
    return _currentChapter! / _currentBook!.chapterCount;
  }

  double get planProgress {
    final plan = activePlan;
    if (plan == null || plan.length == 0) return 0;
    return _planCompletedDays.length / plan.length;
  }

  Future<void> init({bool isStartup = false}) async {
    _isInitializing = true;
    _loadingMessage = isStartup ? 'Opening Bible…' : 'Switching translation…';
    _errorMessage = null;
    notifyListeners();

    try {
      String? savedBookId;
      int? savedChapter;
      var preferredId = _currentTranslation;

      if (isStartup) {
        await _loadEngagementPrefs();
        final session = await _storageService.loadSession();
        preferredId = session['translation'] as String? ?? _defaultIds.first;
        savedBookId = session['bookId'] as String?;
        savedChapter = session['chapter'] as int?;
      }

      // Auto-install active default first for instant startup, then remaining defaults in background.
      final readyResult = await _repository.ensureReady(preferredId: preferredId);
      final catalog = readyResult.catalog;
      _defaultIds = catalog.defaultTranslationIds;
      _availableVersions = List<BibleVersion>.from(catalog.translations);

      final preferredOk = _availableVersions.any(
        (v) => v.id == preferredId && (v.isDownloaded || v.bundled),
      );
      if (preferredOk) {
        _currentTranslation = preferredId;
      } else if (_defaultIds.isNotEmpty) {
        _currentTranslation = _defaultIds.first;
      } else if (downloadedVersions.isNotEmpty) {
        _currentTranslation = downloadedVersions.first.id;
      }

      _ensureValidParallelTranslation();
      _cachedLanguageCode = currentVersion?.languageCode ?? _cachedLanguageCode;
      unawaited(_storageService.saveTranslationLanguage(_cachedLanguageCode));

      _books = await _repository.getBooks(_currentTranslation);
      await Future.wait([
        loadBookmarks(notify: false),
        loadHighlights(notify: false),
        loadNotes(notify: false),
        refreshDailyVerse(notify: false),
      ]);

      if (savedBookId != null &&
          savedChapter != null &&
          _books.any((b) => b.id == savedBookId)) {
        await loadChapter(savedBookId, savedChapter, save: false, notify: false);
      } else if (_books.isNotEmpty) {
        await loadChapter(_books.first.id, 1, save: !isStartup, notify: false);
      }

      _isInitializing = false;
      _loadingMessage = null;

      // Defer heavy secondary reads and background installs until after first frame.
      unawaited(
        _runDeferredStartupWork(
          remainingDefaultIds: readyResult.remainingDefaultIds,
          scheduleReminder: isStartup && _reminderEnabled,
        ),
      );
    } catch (e) {
      _isInitializing = false;
      _loadingMessage = null;
      debugPrint('Failed to load Bible: $e');
      _errorMessage = 'Failed to load Bible.';
    }
    notifyListeners();
  }

  Future<void> _runDeferredStartupWork({
    required List<String> remainingDefaultIds,
    required bool scheduleReminder,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    try {
      await Future.wait([
        loadAllNotes(notify: false),
        loadStudyNotes(notify: false),
        loadHistory(notify: false),
      ]);
      if (remainingDefaultIds.isNotEmpty) {
        final updatedCatalog =
            await _repository.ensureRemainingDefaults(remainingDefaultIds);
        _availableVersions =
            List<BibleVersion>.from(updatedCatalog.translations);
        _ensureValidParallelTranslation();
      }
      notifyListeners();
      try {
        if (StudyPackService.instance.hasCrossReferences ||
            StudyPackService.instance.isInstalled) {
          await CrossReferenceService.instance.ensureLoaded();
        }
      } catch (e) {
        debugPrint('Cross-reference pack not ready: $e');
      }
      if (scheduleReminder) {
        await ReminderService.instance.scheduleDaily(
          hour: _reminderHour,
          minute: _reminderMinute,
          body: _reminderMessage,
        );
      }
    } catch (e) {
      debugPrint('Deferred startup task skipped: $e');
    }
  }

  void _ensureValidParallelTranslation() {
    final pool = parallelPickerVersions;
    if (pool.isEmpty) return;
    final valid = pool.any((v) => v.id == _parallelTranslation);
    if (!valid || _parallelTranslation == _currentTranslation) {
      final alt = pool.firstWhere(
        (v) => v.id != _currentTranslation,
        orElse: () => pool.first,
      );
      _parallelTranslation = alt.id;
    }
  }

  Future<void> _loadEngagementPrefs() async {
    final streakData = await _storageService.loadStreak();
    _streak = streakData.streak;
    _lastReadDay = streakData.lastReadDay;

    _customPlans = await _storageService.loadCustomPlans();
    final plan = await _storageService.loadActivePlan();
    _activePlanId = plan.planId;
    _activePlanDay = plan.day;
    _planCompletedDays = List<int>.from(plan.completedDays);

    _familyMode = await _storageService.loadFamilyMode();
    final reminder = await _storageService.loadReminder();
    _reminderEnabled = reminder.enabled;
    _reminderHour = reminder.hour;
    _reminderMinute = reminder.minute;
    _reminderMessage = reminder.message;
    _compareIds = await _storageService.loadCompareIds();

    final parallel = await _storageService.loadParallelPrefs();
    if (parallel.translation != null) {
      _parallelTranslation = parallel.translation!;
    }
    _parallelRatio = parallel.ratio.clamp(0.25, 0.75);
    _parallelSideBySide = parallel.sideBySide;
    _parallelSwapped = parallel.swapped;
  }

  String getVersionName(String id) {
    for (final v in _availableVersions) {
      if (v.id == id) return v.shortName;
    }
    return id.toUpperCase();
  }

  String getBookName(String bookId) {
    for (final b in _books) {
      if (b.id == bookId) return b.name;
    }
    return _canonicalBookNames[bookId] ?? bookId;
  }

  Future<void> setTranslation(String translation) async {
    if (_currentTranslation == translation) return;
    final version = _availableVersions.firstWhere((v) => v.id == translation);
    if (!version.isDownloaded) {
      await installVersion(version);
      return;
    }

    final prevBookId = _currentBook?.id;
    final prevChapter = _currentChapter;

    _isLoading = true;
    _loadingMessage = 'Switching to ${version.shortName}…';
    _errorMessage = null;
    notifyListeners();

    try {
      _currentTranslation = translation;
      _cachedLanguageCode = version.languageCode;
      unawaited(_storageService.saveTranslationLanguage(version.languageCode));
      _books = await _repository.getBooks(_currentTranslation);
      await Future.wait([
        loadBookmarks(notify: false),
        loadHighlights(notify: false),
        loadNotes(notify: false),
        refreshDailyVerse(notify: false),
      ]);

      Book? targetBook;
      if (prevBookId != null) {
        for (final b in _books) {
          if (b.id == prevBookId) {
            targetBook = b;
            break;
          }
        }
      }
      if (targetBook != null && prevChapter != null) {
        final clampedChapter = prevChapter.clamp(1, targetBook.chapterCount);
        await loadChapter(targetBook.id, clampedChapter, notify: false);
      } else if (_books.isNotEmpty) {
        await loadChapter(_books.first.id, 1, notify: false);
      }
    } catch (e) {
      debugPrint('Failed to switch translation: $e');
      _errorMessage = 'Failed to switch translation.';
    } finally {
      _isLoading = false;
      _loadingMessage = null;
      notifyListeners();
    }
  }

  Future<void> loadChapter(
    String bookId,
    int chapter, {
    bool save = true,
    bool notify = true,
  }) async {
    _errorMessage = null;

    try {
      _verses = await _repository.getVerses(
        bookId,
        chapter,
        translation: _currentTranslation,
      );
      _currentBook = _books.firstWhere(
        (b) => b.id == bookId,
        orElse: () => Book(
          id: '',
          name: '',
          chapterCount: 0,
          testament: Testament.oldTestament,
        ),
      );
      _currentChapter = chapter;
      _readChapters.add('$bookId.$chapter');
      _expandedCrossRefs.clear();
      _isLoading = false;

      if (notify) notifyListeners();

      if (_parallelEnabled && _parallelSynced) {
        unawaited(_syncParallelWithPrimary());
      }

      if (save) {
        unawaited(
          _persistChapterVisit(
            translation: _currentTranslation,
            bookId: bookId,
            bookName: _currentBook?.name ?? bookId,
            chapter: chapter,
          ),
        );
      }
    } catch (e) {
      _isLoading = false;
      debugPrint('Failed to load chapter: $e');
      _errorMessage = 'Failed to load chapter.';
      if (notify) notifyListeners();
    }
  }

  Future<void> _persistChapterVisit({
    required String translation,
    required String bookId,
    required String bookName,
    required int chapter,
  }) async {
    try {
      await _storageService.saveSession(
        translation,
        bookId,
        chapter,
        languageCode: currentLanguageCode,
      );
      await _repository.addHistory(
        translation: translation,
        bookId: bookId,
        bookName: bookName,
        chapter: chapter,
      );
      _streak = await _storageService.recordReadingDay();
      final streakData = await _storageService.loadStreak();
      _lastReadDay = streakData.lastReadDay;
      await loadHistory(notify: false);
    } catch (e) {
      debugPrint('Error persisting chapter visit: $e');
    }
  }

  // --- Parallel Reader Methods ---

  Future<void> openParallelWithVersion(String translationId) async {
    _parallelEnabled = true;
    _parallelSideBySide = true;
    _parallelSynced = true;
    await setParallelTranslation(translationId);
    await _storageService.saveParallelPrefs(sideBySide: true);
    notifyListeners();
  }

  Future<void> toggleParallel() async {
    _parallelEnabled = !_parallelEnabled;
    if (_parallelEnabled) {
      _parallelSideBySide = true;
      _ensureValidParallelTranslation();
      if (_parallelBooks.isEmpty) {
        _parallelBooks = await _repository.getBooks(_parallelTranslation);
      }
      if (_parallelSynced) {
        await _syncParallelWithPrimary();
      } else if (_parallelBook == null && _parallelBooks.isNotEmpty) {
        await loadParallelChapter(_parallelBooks.first.id, 1);
      }
    }
    notifyListeners();
  }

  Future<void> _syncParallelWithPrimary() async {
    if (_currentBook == null || _currentChapter == null) return;
    if (_parallelBooks.isEmpty) {
      _parallelBooks = await _repository.getBooks(_parallelTranslation);
    }
    final matchingBook = _parallelBooks.where((b) => b.id == _currentBook!.id);
    if (matchingBook.isNotEmpty) {
      final b = matchingBook.first;
      final ch = _currentChapter!.clamp(1, b.chapterCount);
      await loadParallelChapter(b.id, ch);
    } else if (_parallelBooks.isNotEmpty) {
      _parallelError =
          '${_currentBook!.name} is not in ${getVersionName(_parallelTranslation)}.';
      _parallelVerses = [];
      notifyListeners();
    }
  }

  Future<void> setParallelTranslation(String translation) async {
    final version = _availableVersions.firstWhere((v) => v.id == translation);
    if (!version.isDownloaded) {
      await _installForParallel(version);
    }
    _parallelTranslation = translation;
    await _storageService.saveParallelPrefs(translation: translation);
    _parallelLoading = true;
    _parallelError = null;
    notifyListeners();

    try {
      _parallelBooks = await _repository.getBooks(_parallelTranslation);
      final targetBookId = _parallelSynced
          ? _currentBook?.id
          : (_parallelBook?.id ?? _currentBook?.id);
      final targetChapter =
          _parallelSynced ? (_currentChapter ?? 1) : _parallelChapter;

      Book? found;
      if (targetBookId != null) {
        for (final b in _parallelBooks) {
          if (b.id == targetBookId) {
            found = b;
            break;
          }
        }
      }
      if (found != null) {
        await loadParallelChapter(
          found.id,
          targetChapter.clamp(1, found.chapterCount),
        );
      } else if (_parallelBooks.isNotEmpty) {
        await loadParallelChapter(_parallelBooks.first.id, 1);
      }
    } catch (e) {
      debugPrint('Failed to load parallel version: $e');
      _parallelError = 'Failed to load parallel version.';
    } finally {
      _parallelLoading = false;
      notifyListeners();
    }
  }

  Future<void> _installForParallel(BibleVersion version) async {
    if (_installingId != null) return;
    _installingId = version.id;
    _installProgress = null;
    _parallelLoading = true;
    notifyListeners();
    try {
      await _repository.installVersion(
        version,
        onProgress: (p) {
          _installProgress = p;
          notifyListeners();
        },
      );
      final catalog = await _repository.loadCatalog(forceReload: true);
      _availableVersions = List<BibleVersion>.from(catalog.translations);
    } finally {
      _installingId = null;
      _installProgress = null;
      _parallelLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadParallelChapter(String bookId, int chapter) async {
    _parallelLoading = true;
    _parallelError = null;
    notifyListeners();

    try {
      if (_parallelBooks.isEmpty) {
        _parallelBooks = await _repository.getBooks(_parallelTranslation);
      }
      _parallelVerses = await _repository.getVerses(
        bookId,
        chapter,
        translation: _parallelTranslation,
      );
      _parallelBook = _parallelBooks.firstWhere(
        (b) => b.id == bookId,
        orElse: () => Book(
          id: bookId,
          name: getBookName(bookId),
          chapterCount: chapter,
          testament: Testament.oldTestament,
        ),
      );
      _parallelChapter = chapter;
    } catch (e) {
      debugPrint('Could not open parallel chapter: $e');
      _parallelError = 'Could not open chapter.';
    } finally {
      _parallelLoading = false;
      notifyListeners();
    }
  }

  Future<void> setParallelSynced(bool synced) async {
    _parallelSynced = synced;
    if (synced && _parallelEnabled) {
      await _syncParallelWithPrimary();
    }
    notifyListeners();
  }

  void setParallelRatio(double ratio) {
    _parallelRatio = ratio.clamp(0.25, 0.75);
    notifyListeners();
  }

  Future<void> commitParallelRatio() async {
    await _storageService.saveParallelPrefs(ratio: _parallelRatio);
  }

  Future<void> toggleParallelOrientation() async {
    _parallelSideBySide = !_parallelSideBySide;
    await _storageService.saveParallelPrefs(sideBySide: _parallelSideBySide);
    notifyListeners();
  }

  Future<void> swapParallelPanes() async {
    _parallelSwapped = !_parallelSwapped;
    await _storageService.saveParallelPrefs(swapped: _parallelSwapped);
    notifyListeners();
  }

  void nextParallelChapter() {
    if (_parallelBook == null) return;
    if (_parallelChapter < _parallelBook!.chapterCount) {
      loadParallelChapter(_parallelBook!.id, _parallelChapter + 1);
    } else {
      final idx = _parallelBooks.indexWhere((b) => b.id == _parallelBook!.id);
      if (idx != -1 && idx < _parallelBooks.length - 1) {
        loadParallelChapter(_parallelBooks[idx + 1].id, 1);
      }
    }
  }

  void prevParallelChapter() {
    if (_parallelBook == null) return;
    if (_parallelChapter > 1) {
      loadParallelChapter(_parallelBook!.id, _parallelChapter - 1);
    } else {
      final idx = _parallelBooks.indexWhere((b) => b.id == _parallelBook!.id);
      if (idx > 0) {
        final prev = _parallelBooks[idx - 1];
        loadParallelChapter(prev.id, prev.chapterCount);
      }
    }
  }

  Future<void> openReferenceInParallel(String bookId, int chapter) async {
    _parallelEnabled = true;
    _parallelSynced = false;
    _ensureValidParallelTranslation();
    if (_parallelBooks.isEmpty) {
      _parallelBooks = await _repository.getBooks(_parallelTranslation);
    }
    await loadParallelChapter(bookId, chapter);
  }

  // --- Cross References ---

  Future<List<Verse>> getVersesForCrossRef(CrossRefTarget target) async {
    return _repository.getVersesRange(
      translation: _currentTranslation,
      bookId: target.bookId,
      startChapter: target.startChapter,
      startVerse: target.startVerse,
      endChapter: target.endChapter,
      endVerse: target.endVerse,
    );
  }

  Future<void> continueReading() async {
    if (_currentBook != null && _currentChapter != null) {
      await loadChapter(_currentBook!.id, _currentChapter!);
      return;
    }
    final session = await _storageService.loadSession();
    final bookId = session['bookId'] as String?;
    final chapter = session['chapter'] as int?;
    if (bookId != null && chapter != null) {
      await loadChapter(bookId, chapter);
    } else if (_books.isNotEmpty) {
      await loadChapter(_books.first.id, 1);
    }
  }

  Future<void> openDailyVerse() async {
    final verse = _dailyVerse;
    if (verse == null) return;
    await loadChapter(verse.bookId, verse.chapter);
  }

  Future<bool> installVersion(BibleVersion version) async {
    if (_installingId != null) return false;
    if (version.isDownloaded && !version.bundled) return true;

    final prevBookId = _currentBook?.id;
    final prevChapter = _currentChapter;

    _installingId = version.id;
    _installProgress = null;
    _installErrorKind = null;
    _installErrorDetail = null;
    _isLoading = true;
    _loadingMessage = 'Installing ${version.fullname}...';
    notifyListeners();

    try {
      await _repository.installVersion(
        version,
        onProgress: (p) {
          _installProgress = p;
          notifyListeners();
        },
      );
      final catalog = await _repository.loadCatalog(forceReload: true);
      _availableVersions = List<BibleVersion>.from(catalog.translations);
      _currentTranslation = version.id;
      _books = await _repository.getBooks(_currentTranslation);
      await Future.wait([
        loadBookmarks(notify: false),
        loadHighlights(notify: false),
        loadNotes(notify: false),
        refreshDailyVerse(notify: false),
      ]);

      Book? targetBook;
      if (prevBookId != null) {
        for (final b in _books) {
          if (b.id == prevBookId) {
            targetBook = b;
            break;
          }
        }
      }
      if (targetBook != null && prevChapter != null) {
        await loadChapter(
          targetBook.id,
          prevChapter.clamp(1, targetBook.chapterCount),
          notify: false,
        );
      } else if (_books.isNotEmpty) {
        await loadChapter(_books.first.id, 1, notify: false);
      }
      return true;
    } on PackDownloadException catch (e) {
      _installErrorKind = e.kind;
      _installErrorDetail = e.message;
      return false;
    } catch (e) {
      debugPrint('Version install failed: $e');
      _installErrorKind = PackErrorKind.unknown;
      _installErrorDetail = 'Download failed. Please try again.';
      return false;
    } finally {
      _installingId = null;
      _installProgress = null;
      _isLoading = false;
      _loadingMessage = null;
      notifyListeners();
    }
  }

  Future<void> uninstallVersion(BibleVersion version) async {
    if (version.bundled) {
      _errorMessage = 'Default offline Bibles cannot be removed.';
      notifyListeners();
      return;
    }
    if (!version.isDownloaded) return;

    _isLoading = true;
    _loadingMessage = 'Removing ${version.fullname}...';
    notifyListeners();

    try {
      final wasCurrent = _currentTranslation == version.id;
      final wasParallel = _parallelTranslation == version.id;
      await _repository.uninstallVersion(
        version,
        remainingInstalled: _availableVersions,
      );
      final catalog = await _repository.loadCatalog(forceReload: true);
      _availableVersions = List<BibleVersion>.from(catalog.translations);

      _compareIds.remove(version.id);
      await _storageService.saveCompareIds(_compareIds);

      if (wasCurrent) {
        _currentTranslation = downloadedVersions.first.id;
        _currentBook = null;
        _currentChapter = null;
        _books = await _repository.getBooks(_currentTranslation);
        await Future.wait([
          loadBookmarks(notify: false),
          loadHighlights(notify: false),
          loadNotes(notify: false),
          refreshDailyVerse(notify: false),
        ]);
        if (_books.isNotEmpty) {
          await loadChapter(_books.first.id, 1, notify: false);
        }
      }

      if (wasParallel) {
        _ensureValidParallelTranslation();
        if (_parallelEnabled) {
          await setParallelTranslation(_parallelTranslation);
        }
      }
    } catch (e) {
      debugPrint('Remove failed: $e');
      _errorMessage = 'Remove failed.';
    } finally {
      _isLoading = false;
      _loadingMessage = null;
      notifyListeners();
    }
  }

  void nextChapter() {
    if (_currentBook == null || _currentChapter == null) return;

    if (_currentChapter! < _currentBook!.chapterCount) {
      loadChapter(_currentBook!.id, _currentChapter! + 1);
    } else {
      final currentIndex = _books.indexOf(_currentBook!);
      if (currentIndex != -1 && currentIndex < _books.length - 1) {
        final nextBook = _books[currentIndex + 1];
        loadChapter(nextBook.id, 1);
      }
    }
  }

  void prevChapter() {
    if (_currentBook == null || _currentChapter == null) return;

    if (_currentChapter! > 1) {
      loadChapter(_currentBook!.id, _currentChapter! - 1);
    } else {
      final currentIndex = _books.indexOf(_currentBook!);
      if (currentIndex > 0) {
        final prevBook = _books[currentIndex - 1];
        loadChapter(prevBook.id, prevBook.chapterCount);
      }
    }
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _searchResults = await _repository.search(
        query,
        translation: _currentTranslation,
      );
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      debugPrint('Search failed: $e');
      _errorMessage = 'Search failed.';
    }
    notifyListeners();
  }

  Future<void> toggleBookmark(Verse verse) async {
    try {
      await _repository.toggleBookmark(verse);
      await loadBookmarks(notify: false);

      final index = _verses.indexWhere((v) => v.dbId == verse.dbId);
      if (index != -1) {
        _verses[index] = verse.copyWith(isBookmarked: !verse.isBookmarked);
      }
      final pIdx = _parallelVerses.indexWhere((v) => v.dbId == verse.dbId);
      if (pIdx != -1) {
        _parallelVerses[pIdx] = verse.copyWith(isBookmarked: !verse.isBookmarked);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update bookmark: $e');
      _errorMessage = 'Failed to update bookmark.';
      notifyListeners();
    }
  }

  Future<void> updateHighlight(Verse verse, String? color) async {
    try {
      await _repository.updateHighlight(verse, color);

      final index = _verses.indexWhere((v) => v.dbId == verse.dbId);
      if (index != -1) {
        _verses[index] = verse.copyWith(
          highlightColor: color,
          clearHighlight: color == null,
        );
      }
      final pIdx = _parallelVerses.indexWhere((v) => v.dbId == verse.dbId);
      if (pIdx != -1) {
        _parallelVerses[pIdx] = verse.copyWith(
          highlightColor: color,
          clearHighlight: color == null,
        );
      }
      await loadHighlights(notify: false);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update highlight: $e');
      _errorMessage = 'Failed to update highlight.';
      notifyListeners();
    }
  }

  Future<void> loadBookmarks({bool notify = true}) async {
    try {
      _bookmarks = await _repository.getBookmarks(
        translation: _currentTranslation,
      );
      if (notify) notifyListeners();
    } catch (e) {
      debugPrint('Error loading bookmarks: $e');
    }
  }

  Future<void> loadHighlights({bool notify = true}) async {
    try {
      _highlights = await _repository.getHighlights(
        translation: _currentTranslation,
      );
      if (notify) notifyListeners();
    } catch (e) {
      debugPrint('Error loading highlights: $e');
    }
  }

  Future<void> loadNotes({String? query, bool notify = true}) async {
    try {
      _notes = await _repository.getNotes(
        translation: _currentTranslation,
        query: query,
      );
      if (notify) notifyListeners();
    } catch (e) {
      debugPrint('Error loading notes: $e');
    }
  }

  Future<void> loadAllNotes({String? query, bool notify = true}) async {
    try {
      _allNotes = await _repository.getNotes(
        translation: null,
        query: query,
      );
      if (notify) notifyListeners();
    } catch (e) {
      debugPrint('Error loading all notes: $e');
    }
  }

  Future<void> loadStudyNotes({String? query, bool notify = true}) async {
    try {
      _studyNotes = await _repository.getStudyNotes(query: query);
      if (notify) notifyListeners();
    } catch (e) {
      debugPrint('Error loading study notes: $e');
    }
  }

  Future<void> saveStudyNote({
    int? id,
    required String title,
    required String body,
  }) async {
    await _repository.upsertStudyNote(id: id, title: title, body: body);
    await loadStudyNotes();
  }

  Future<void> deleteStudyNote(int id) async {
    await _repository.deleteStudyNote(id);
    await loadStudyNotes();
  }

  Future<void> loadHistory({bool notify = true}) async {
    try {
      _history = await _repository.getHistory();
      if (notify) notifyListeners();
    } catch (e) {
      debugPrint('Error loading history: $e');
    }
  }

  Future<void> refreshDailyVerse({bool notify = true}) async {
    try {
      _dailyVerse = await _dailyVerseService.loadForTranslation(_currentTranslation);
      if (notify) notifyListeners();
    } catch (e) {
      debugPrint('Error loading daily verse: $e');
    }
  }

  Future<String?> getNoteForVerse(Verse verse) {
    return _repository.getNote(
      translation: _currentTranslation,
      bookId: verse.bookId,
      chapter: verse.chapter,
      verse: verse.verse,
    );
  }

  Future<void> saveNote(Verse verse, String note) async {
    await _repository.upsertNote(
      translation: _currentTranslation,
      bookId: verse.bookId,
      bookName: verse.bookName,
      chapter: verse.chapter,
      verse: verse.verse,
      note: note,
    );
    await Future.wait([loadNotes(notify: false), loadAllNotes(notify: false)]);
    notifyListeners();
  }

  Future<void> saveNoteRaw({
    required String translation,
    required String bookId,
    required String bookName,
    required int chapter,
    required int verse,
    required String note,
  }) async {
    await _repository.upsertNote(
      translation: translation,
      bookId: bookId,
      bookName: bookName,
      chapter: chapter,
      verse: verse,
      note: note,
    );
    await Future.wait([loadNotes(notify: false), loadAllNotes(notify: false)]);
    notifyListeners();
  }

  Future<void> setFamilyMode(bool enabled) async {
    _familyMode = enabled;
    await _storageService.saveFamilyMode(enabled);
    notifyListeners();
  }

  Future<bool> setReminder({
    required bool enabled,
    int? hour,
    int? minute,
    String? message,
  }) async {
    if (hour != null) _reminderHour = hour;
    if (minute != null) _reminderMinute = minute;
    if (message != null && message.trim().isNotEmpty) {
      _reminderMessage = message.trim();
    }

    if (enabled) {
      final granted = await ReminderService.instance.requestPermissions();
      if (!granted) {
        _reminderEnabled = false;
        await _storageService.saveReminder(
          enabled: false,
          hour: _reminderHour,
          minute: _reminderMinute,
          message: _reminderMessage,
        );
        notifyListeners();
        return false;
      }
      _reminderEnabled = true;
      await _storageService.saveReminder(
        enabled: true,
        hour: _reminderHour,
        minute: _reminderMinute,
        message: _reminderMessage,
      );
      await ReminderService.instance.scheduleDaily(
        hour: _reminderHour,
        minute: _reminderMinute,
        body: _reminderMessage,
      );
      notifyListeners();
      return true;
    }

    _reminderEnabled = false;
    await _storageService.saveReminder(
      enabled: false,
      hour: _reminderHour,
      minute: _reminderMinute,
      message: _reminderMessage,
    );
    await ReminderService.instance.cancelDaily();
    notifyListeners();
    return true;
  }

  Future<void> setCompareIds(List<String> ids) async {
    _compareIds = ids.where((id) => id != _currentTranslation).take(3).toList();
    await _storageService.saveCompareIds(_compareIds);
    notifyListeners();
  }

  Future<void> toggleCompareId(String id) async {
    if (id == _currentTranslation) return;
    final next = List<String>.from(_compareIds);
    if (next.contains(id)) {
      next.remove(id);
    } else if (next.length < 3) {
      next.add(id);
    }
    await setCompareIds(next);
  }

  Future<Map<String, Verse?>> compareVerse(Verse verse) async {
    final ids = <String>{_currentTranslation, ..._compareIds};
    final result = <String, Verse?>{};
    for (final id in ids) {
      if (id == _currentTranslation) {
        result[id] = verse;
        continue;
      }
      result[id] = await _repository.getVerseByRef(
        translation: id,
        bookId: verse.bookId,
        chapter: verse.chapter,
        verse: verse.verse,
      );
    }
    return result;
  }

  Future<void> startPlan(String planId) async {
    final plan = ReadingPlans.byId(planId, _customPlans);
    if (plan == null) return;
    _activePlanId = planId;
    _activePlanDay = 1;
    _planCompletedDays = [];
    await _storageService.saveActivePlan(
      planId: planId,
      day: 1,
      completedDays: _planCompletedDays,
    );
    notifyListeners();
  }

  Future<ReadingPlan> createCustomPlan({
    required String title,
    required List<Book> selectedBooks,
    required int chaptersPerDay,
    String subtitleSuffix = '',
    bool autoStart = true,
  }) async {
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final plan = ReadingPlans.generateCustom(
      id: id,
      title: title.trim(),
      books: selectedBooks,
      chaptersPerDay: chaptersPerDay,
      subtitleSuffix: subtitleSuffix,
    );
    _customPlans = [plan, ..._customPlans];
    await _storageService.saveCustomPlans(_customPlans);
    if (autoStart && plan.days.isNotEmpty) {
      await startPlan(plan.id);
    } else {
      notifyListeners();
    }
    return plan;
  }

  Future<void> deleteCustomPlan(String planId) async {
    _customPlans = _customPlans.where((p) => p.id != planId).toList();
    await _storageService.saveCustomPlans(_customPlans);
    if (_activePlanId == planId) {
      await clearPlan();
    } else {
      notifyListeners();
    }
  }

  Future<void> clearPlan() async {
    _activePlanId = null;
    _activePlanDay = 1;
    _planCompletedDays = [];
    await _storageService.saveActivePlan(
      planId: null,
      day: 1,
      completedDays: const [],
    );
    notifyListeners();
  }

  Future<void> openPlanDay(PlanDay day) async {
    await loadChapter(day.bookId, day.chapter);
  }

  Future<void> completePlanDay(int day) async {
    final plan = activePlan;
    if (plan == null) return;
    if (!_planCompletedDays.contains(day)) {
      _planCompletedDays = [..._planCompletedDays, day]..sort();
    }
    final next = (day + 1).clamp(1, plan.length);
    _activePlanDay = next;
    await _storageService.saveActivePlan(
      planId: _activePlanId,
      day: _activePlanDay,
      completedDays: _planCompletedDays,
    );
    notifyListeners();
  }

  String formatVerseCopy(Verse verse, {String? translationId}) {
    final id = translationId ?? _currentTranslation;
    final short = getVersionName(id);
    return '${cleanVerseText(verse.text)}\n\n${verse.reference} · $short';
  }

  /// Formats one or more verses for clipboard / share.
  String formatVersesCopy(List<Verse> verses, {String? translationId}) {
    if (verses.isEmpty) return '';
    if (verses.length == 1) {
      return formatVerseCopy(verses.first, translationId: translationId);
    }
    final sorted = [...verses]..sort((a, b) => a.verse.compareTo(b.verse));
    final id = translationId ?? _currentTranslation;
    final short = getVersionName(id);
    final book = sorted.first.bookName;
    final chapter = sorted.first.chapter;
    final nums = sorted.map((v) => v.verse).toList();
    final contiguous = nums.length > 1 &&
        nums.last - nums.first == nums.length - 1 &&
        nums.toSet().length == nums.length;
    final ref = contiguous
        ? '$book $chapter:${nums.first}–${nums.last}'
        : '$book $chapter:${nums.join(',')}';
    final body = sorted
        .map((v) => '${v.verse} ${cleanVerseText(v.text)}')
        .join('\n');
    return '$body\n\n$ref · $short';
  }

  Future<void> updateHighlights(List<Verse> verses, String? color) async {
    if (verses.isEmpty) return;
    try {
      for (final verse in verses) {
        await _repository.updateHighlight(verse, color);
        final index = _verses.indexWhere((v) => v.dbId == verse.dbId);
        if (index != -1) {
          _verses[index] = verse.copyWith(
            highlightColor: color,
            clearHighlight: color == null,
          );
        }
        final pIdx = _parallelVerses.indexWhere((v) => v.dbId == verse.dbId);
        if (pIdx != -1) {
          _parallelVerses[pIdx] = verse.copyWith(
            highlightColor: color,
            clearHighlight: color == null,
          );
        }
      }
      await loadHighlights(notify: false);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update highlight: $e');
      _errorMessage = 'Failed to update highlight.';
      notifyListeners();
    }
  }

  String _dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static const Map<String, String> _canonicalBookNames = {
    'GEN': 'Genesis', 'EXO': 'Exodus', 'LEV': 'Leviticus', 'NUM': 'Numbers',
    'DEU': 'Deuteronomy', 'JOS': 'Joshua', 'JDG': 'Judges', 'RUT': 'Ruth',
    '1SA': '1 Samuel', '2SA': '2 Samuel', '1KI': '1 Kings', '2KI': '2 Kings',
    '1CH': '1 Chronicles', '2CH': '2 Chronicles', 'EZR': 'Ezra', 'NEH': 'Nehemiah',
    'EST': 'Esther', 'JOB': 'Job', 'PSA': 'Psalms', 'PRO': 'Proverbs',
    'ECC': 'Ecclesiastes', 'SNG': 'Song of Solomon', 'ISA': 'Isaiah', 'JER': 'Jeremiah',
    'LAM': 'Lamentations', 'EZK': 'Ezekiel', 'DAN': 'Daniel', 'HOS': 'Hosea',
    'JOL': 'Joel', 'AMO': 'Amos', 'OBA': 'Obadiah', 'JON': 'Jonah',
    'MIC': 'Micah', 'NAM': 'Nahum', 'HAB': 'Habakkuk', 'ZEP': 'Zephaniah',
    'HAG': 'Haggai', 'ZEC': 'Zechariah', 'MAL': 'Malachi',
    'MAT': 'Matthew', 'MRK': 'Mark', 'LUK': 'Luke', 'JHN': 'John',
    'ACT': 'Acts', 'ROM': 'Romans', '1CO': '1 Corinthians', '2CO': '2 Corinthians',
    'GAL': 'Galatians', 'EPH': 'Ephesians', 'PHP': 'Philippians', 'COL': 'Colossians',
    '1TH': '1 Thessalonians', '2TH': '2 Thessalonians', '1TI': '1 Timothy',
    '2TI': '2 Timothy', 'TIT': 'Titus', 'PHM': 'Philemon', 'HEB': 'Hebrews',
    'JAS': 'James', '1PE': '1 Peter', '2PE': '2 Peter', '1JN': '1 John',
    '2JN': '2 John', '3JN': '3 John', 'JUD': 'Jude', 'REV': 'Revelation',
  };
}
