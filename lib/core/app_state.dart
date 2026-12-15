import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/content_models.dart';
import '../services/audio_service.dart';
import '../services/content_repository.dart';
import 'app_config.dart';

enum StudyLevel { n5, n4, jftA1, jftA2 }

extension StudyLevelX on StudyLevel {
  String get code {
    switch (this) {
      case StudyLevel.n5:
        return 'N5';
      case StudyLevel.n4:
        return 'N4';
      case StudyLevel.jftA1:
        return 'JFT_A1';
      case StudyLevel.jftA2:
        return 'JFT_A2';
    }
  }

  String get shortLabel {
    switch (this) {
      case StudyLevel.n5:
        return 'JLPT N5';
      case StudyLevel.n4:
        return 'JLPT N4';
      case StudyLevel.jftA1:
        return 'JFT A1';
      case StudyLevel.jftA2:
        return 'JFT A2';
    }
  }

  String get subtitle {
    switch (this) {
      case StudyLevel.n5:
        return 'Minna no Nihongo I (L.1–25)';
      case StudyLevel.n4:
        return 'Minna no Nihongo II (L.26–50)';
      case StudyLevel.jftA1:
        return 'Irodori Starter (L.1–18)';
      case StudyLevel.jftA2:
        return 'Irodori Elem. 1 & 2 (L.1–36)';
    }
  }
}

enum AppThemeStyle { light, sepia, dark }

class AppPalette {
  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color accentText;
  final Color noteBg;
  final Color noteBorder;
  final Color noteTitle;
  final Color noteBody;

  const AppPalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.accentText,
    required this.noteBg,
    required this.noteBorder,
    required this.noteTitle,
    required this.noteBody,
  });
}

extension AppThemeStyleX on AppThemeStyle {
  String get label {
    switch (this) {
      case AppThemeStyle.light:
        return 'Light';
      case AppThemeStyle.sepia:
        return 'Sepia';
      case AppThemeStyle.dark:
        return 'Dark';
    }
  }

  AppPalette get palette {
    switch (this) {
      case AppThemeStyle.light:
        return const AppPalette(
          isDark: false,
          bg: Color(0xFFFBF9F6),
          surface: Color(0xFFFFFFFF),
          surfaceAlt: Color(0xFFF3F0EA),
          border: Color(0xFFE8E4DC),
          text: Color(0xFF141413),
          textMuted: Color(0xFF52525B),
          accent: Color(0xFF1E3A5F),
          accentText: Color(0xFF1E3A5F),
          noteBg: Color(0xFFFFF7ED),
          noteBorder: Color(0xFFFED7AA),
          noteTitle: Color(0xFF9A3412),
          noteBody: Color(0xFF7C2D12),
        );
      case AppThemeStyle.sepia:
        return const AppPalette(
          isDark: false,
          bg: Color(0xFFF2EBD9),
          surface: Color(0xFFFAF4E6),
          surfaceAlt: Color(0xFFE7DEC9),
          border: Color(0xFFD9CEB4),
          text: Color(0xFF2B241B),
          textMuted: Color(0xFF5C5040),
          accent: Color(0xFF274C5E),
          accentText: Color(0xFF274C5E),
          noteBg: Color(0xFFF5E8CE),
          noteBorder: Color(0xFFDEC597),
          noteTitle: Color(0xFF7D4214),
          noteBody: Color(0xFF643510),
        );
      case AppThemeStyle.dark:
        return const AppPalette(
          isDark: true,
          bg: Color(0xFF0F141C),
          surface: Color(0xFF171F2B),
          surfaceAlt: Color(0xFF212B3B),
          border: Color(0xFF2B374B),
          text: Color(0xFFE9EEF6),
          textMuted: Color(0xFFA6B2C5),
          accent: Color(0xFF2563EB),
          accentText: Color(0xFF7DD3FC),
          noteBg: Color(0xFF241D14),
          noteBorder: Color(0xFF4D381E),
          noteTitle: Color(0xFFFBBF24),
          noteBody: Color(0xFFFDE68A),
        );
    }
  }
}

enum DisplayLangMode { all, jpEn, jpMm, jpOnly }

extension DisplayLangModeX on DisplayLangMode {
  String get label {
    switch (this) {
      case DisplayLangMode.all:
        return 'JP+EN+MM';
      case DisplayLangMode.jpEn:
        return 'JP+EN';
      case DisplayLangMode.jpMm:
        return 'JP+MM';
      case DisplayLangMode.jpOnly:
        return 'JP';
    }
  }

  bool get showEn => this == DisplayLangMode.all || this == DisplayLangMode.jpEn;
  bool get showMm => this == DisplayLangMode.all || this == DisplayLangMode.jpMm;
}

class AppState extends ChangeNotifier {
  static const _prefBookmarksKey = 'saved_bookmarks';
  static const _prefCompletedKey = 'completed_lessons';
  static const _prefThemeKey = 'reading_theme_style';

  final ContentRepository repository = ContentRepository();
  final AudioService audio = AudioService();

  StudyLevel level = StudyLevel.n5;
  AppThemeStyle themeStyle = AppThemeStyle.sepia;
  DisplayLangMode langMode = DisplayLangMode.all;
  bool showFurigana = true;
  bool slowAudio = false;
  int activeNavIndex = 0;
  bool isLoading = true;
  bool isSyncing = false;
  String? _pendingUpdateBanner;
  AppUpdateInfo? _pendingAppUpdate;

  String get appVersionLabel =>
      '${AppConfig.currentVersion}+${AppConfig.currentBuildNumber}';

  MetaInfo? meta;
  List<LessonItem> lessons = [];
  List<VocabItem> vocab = [];
  List<KanjiItem> kanji = [];
  List<GrammarItem> grammar = [];
  List<TeacherTipItem> tips = [];
  ReferenceData? references;

  final Set<String> bookmarks = {};
  final Set<String> completedLessons = {};
  final Map<String, File> cachedMediaFiles = {};

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_prefThemeKey);
    if (savedTheme == 'light') {
      themeStyle = AppThemeStyle.light;
    } else if (savedTheme == 'dark') {
      themeStyle = AppThemeStyle.dark;
    } else {
      themeStyle = AppThemeStyle.sepia;
    }
    bookmarks.addAll(prefs.getStringList(_prefBookmarksKey) ?? ['v_mnn01_01']);
    completedLessons.addAll(prefs.getStringList(_prefCompletedKey) ?? []);

    await _loadFromRepository();
    isLoading = false;
    notifyListeners();

    Future<void>.microtask(_runSilentBackgroundUpdate);
  }

  Future<void> _loadFromRepository() async {
    final data = await repository.loadDataset();
    meta = data.meta;
    lessons = data.lessons;
    vocab = data.vocab;
    kanji = data.kanji;
    grammar = data.grammar;
    tips = data.tips;
    references = data.references;
  }

  Future<void> _runSilentBackgroundUpdate() async {
    final currentMeta = meta;
    if (currentMeta == null) return;
    final result = await repository.syncFromRemote(localMeta: currentMeta);
    final appUpdate = await repository.checkAppUpdate();
    if (result.updated) {
      await _loadFromRepository();
      _pendingUpdateBanner = 'သင်ခန်းစာအသစ်များ Update လုပ်ပြီးပါပြီ';
    }
    if (appUpdate != null) {
      _pendingAppUpdate = appUpdate;
    }
    if (result.updated || appUpdate != null) {
      notifyListeners();
    }
  }

  Future<SyncResult> checkForUpdates() async {
    final currentMeta = meta;
    if (currentMeta == null) {
      return const SyncResult(
        success: false,
        updated: false,
        version: '1.0',
        message: 'Offline',
      );
    }
    isSyncing = true;
    notifyListeners();
    final result = await repository.syncFromRemote(localMeta: currentMeta);
    final appUpdate = await repository.checkAppUpdate();
    if (result.updated) {
      await _loadFromRepository();
    }
    if (appUpdate != null) {
      _pendingAppUpdate = appUpdate;
    }
    isSyncing = false;
    notifyListeners();
    return result;
  }

  String? consumeUpdateBanner() {
    final msg = _pendingUpdateBanner;
    _pendingUpdateBanner = null;
    return msg;
  }

  AppUpdateInfo? consumePendingAppUpdate() {
    final info = _pendingAppUpdate;
    _pendingAppUpdate = null;
    return info;
  }

  void setLevel(StudyLevel newLevel) {
    level = newLevel;
    notifyListeners();
  }

  Future<void> setThemeStyle(AppThemeStyle style) async {
    themeStyle = style;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefThemeKey, style.name);
  }

  void setLangMode(DisplayLangMode mode) {
    langMode = mode;
    notifyListeners();
  }

  void toggleFurigana() {
    showFurigana = !showFurigana;
    notifyListeners();
  }

  void toggleSlowAudio() {
    slowAudio = !slowAudio;
    notifyListeners();
  }

  void setNavIndex(int index) {
    activeNavIndex = index;
    notifyListeners();
  }

  Future<void> toggleBookmark(String id) async {
    if (bookmarks.contains(id)) {
      bookmarks.remove(id);
    } else {
      bookmarks.add(id);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefBookmarksKey, bookmarks.toList());
  }

  Future<void> toggleLessonCompleted(String lessonId) async {
    if (completedLessons.contains(lessonId)) {
      completedLessons.remove(lessonId);
    } else {
      completedLessons.add(lessonId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefCompletedKey, completedLessons.toList());
  }

  Future<File?> ensureMediaCachedCheck(String relPath) async {
    if (relPath.isEmpty) return null;
    if (cachedMediaFiles.containsKey(relPath)) return cachedMediaFiles[relPath];
    final existing = await repository.getCachedMediaFile(relPath);
    if (existing != null) {
      cachedMediaFiles[relPath] = existing;
    }
    return existing;
  }

  Future<bool> downloadListeningMedia(ListeningItem item) async {
    bool ok = false;
    if (item.audioFile.isNotEmpty) {
      final f = await repository.downloadMedia(item.audioFile);
      if (f != null) {
        cachedMediaFiles[item.audioFile] = f;
        ok = true;
      }
    }
    if (item.imageFile.isNotEmpty) {
      final img = await repository.downloadMedia(item.imageFile);
      if (img != null) {
        cachedMediaFiles[item.imageFile] = img;
        ok = true;
      }
    }
    notifyListeners();
    return ok;
  }

  List<LessonIndexItem> get levelSyllabus =>
      (meta?.lessonIndex ?? []).where((l) => l.matchesLevel(level.code)).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  LessonItem? findLessonById(String lessonId) {
    for (final l in lessons) {
      if (l.lessonId == lessonId) return l;
    }
    return null;
  }

  List<VocabItem> get filteredVocab =>
      vocab.where((v) => v.levels.contains(level.code)).toList();

  List<KanjiItem> get filteredKanji =>
      kanji.where((k) => k.levels.contains(level.code)).toList();

  List<TeacherTipItem> tipsForLesson(String lessonId) =>
      tips.where((t) => t.lessonId == lessonId).toList();

  @override
  void dispose() {
    audio.dispose();
    super.dispose();
  }
}
