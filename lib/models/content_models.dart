class LocalizedText {
  final String jp;
  final String en;
  final String mm;

  const LocalizedText({
    required this.jp,
    required this.en,
    required this.mm,
  });

  factory LocalizedText.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LocalizedText(jp: '', en: '', mm: '');
    return LocalizedText(
      jp: (json['jp'] ?? '').toString(),
      en: (json['en'] ?? '').toString(),
      mm: (json['mm'] ?? '').toString(),
    );
  }
}

class LessonIndexItem {
  final String lessonId;
  final int order;
  final String jlpt;
  final String jft;
  final String themeTag;
  final String titleJp;
  final String titleEn;
  final String titleMm;

  const LessonIndexItem({
    required this.lessonId,
    required this.order,
    required this.jlpt,
    required this.jft,
    required this.themeTag,
    required this.titleJp,
    required this.titleEn,
    required this.titleMm,
  });

  bool matchesLevel(String activeLevelCode) {
    return jlpt == activeLevelCode || jft == activeLevelCode;
  }

  factory LessonIndexItem.fromJson(Map<String, dynamic> json) {
    return LessonIndexItem(
      lessonId: (json['lesson_id'] ?? '').toString(),
      order: (json['order'] ?? 0) is int
          ? json['order'] as int
          : int.tryParse('${json['order']}') ?? 0,
      jlpt: (json['jlpt'] ?? '').toString(),
      jft: (json['jft'] ?? '').toString(),
      themeTag: (json['theme_tag'] ?? '').toString(),
      titleJp: (json['title_jp'] ?? '').toString(),
      titleEn: (json['title_en'] ?? '').toString(),
      titleMm: (json['title_mm'] ?? '').toString(),
    );
  }
}

class MetaInfo {
  final String schemaVersion;
  final String contentVersion;
  final Map<String, int> files;
  final List<LessonIndexItem> lessonIndex;

  const MetaInfo({
    required this.schemaVersion,
    required this.contentVersion,
    required this.files,
    required this.lessonIndex,
  });

  List<String> get filePaths => files.keys.toList();

  factory MetaInfo.fromJson(Map<String, dynamic> json) {
    final filesRaw = json['files'] as Map<String, dynamic>? ?? {};
    final parsedFiles = <String, int>{};
    filesRaw.forEach((k, v) {
      parsedFiles[k] = v is int ? v : int.tryParse('$v') ?? 1;
    });

    final indexRaw = json['lesson_index'] as List<dynamic>? ?? [];
    return MetaInfo(
      schemaVersion: (json['schema_version'] ?? '2.0.0').toString(),
      contentVersion: (json['content_version'] ?? '1.0').toString(),
      files: parsedFiles,
      lessonIndex: indexRaw
          .map((e) => LessonIndexItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class SentenceItem {
  final String id;
  final String jp;
  final String furigana;
  final String en;
  final String mm;
  final String nuanceEn;
  final String nuanceMm;

  const SentenceItem({
    required this.id,
    required this.jp,
    required this.furigana,
    required this.en,
    required this.mm,
    required this.nuanceEn,
    required this.nuanceMm,
  });

  factory SentenceItem.fromJson(Map<String, dynamic> json) {
    final nuance = json['nuance'] as Map<String, dynamic>? ?? {};
    return SentenceItem(
      id: (json['id'] ?? '').toString(),
      jp: (json['jp'] ?? '').toString(),
      furigana: (json['furigana'] ?? json['jp'] ?? '').toString(),
      en: (json['en'] ?? '').toString(),
      mm: (json['mm'] ?? '').toString(),
      nuanceEn: (nuance['en'] ?? '').toString(),
      nuanceMm: (nuance['mm'] ?? '').toString(),
    );
  }
}

class DialogueTurn {
  final int turn;
  final String speaker;
  final String role;
  final String voiceGender;
  final String jp;
  final String furigana;
  final String en;
  final String mm;

  const DialogueTurn({
    required this.turn,
    required this.speaker,
    required this.role,
    required this.voiceGender,
    required this.jp,
    required this.furigana,
    required this.en,
    required this.mm,
  });

  static String inferGender(String rawGender, String speaker, String role) {
    final g = rawGender.toLowerCase();
    if (g == 'female' || g == 'male') return g;
    final s = speaker.toLowerCase();
    if (s.contains('ヤミン') ||
        s.contains('yamin') ||
        s.contains('小林') ||
        s.contains('kobayashi') ||
        s.contains('店員') ||
        s.contains('マリア') ||
        s.contains('先生') ||
        s.contains('女性')) {
      return 'female';
    }
    if (s.contains('ケン') ||
        s.contains('ken') ||
        s.contains('管理人') ||
        s.contains('manager') ||
        s.contains('林') ||
        s.contains('同僚') ||
        s.contains('客') ||
        s.contains('男性')) {
      return 'male';
    }
    return role == 'staff' ? 'female' : 'male';
  }

  factory DialogueTurn.fromJson(Map<String, dynamic> json) {
    final speaker = (json['speaker'] ?? '').toString();
    final role = (json['role'] ?? 'speaker').toString();
    final rawGender = (json['voice_gender'] ?? '').toString();
    return DialogueTurn(
      turn: (json['turn'] ?? 0) is int
          ? json['turn'] as int
          : int.tryParse('${json['turn']}') ?? 0,
      speaker: speaker,
      role: role,
      voiceGender: inferGender(rawGender, speaker, role),
      jp: (json['jp'] ?? '').toString(),
      furigana: (json['furigana'] ?? json['jp'] ?? '').toString(),
      en: (json['en'] ?? '').toString(),
      mm: (json['mm'] ?? '').toString(),
    );
  }
}

class QuizOption {
  final String jp;
  final String furigana;
  final String mm;

  const QuizOption({
    required this.jp,
    required this.furigana,
    required this.mm,
  });

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      jp: (json['jp'] ?? '').toString(),
      furigana: (json['furigana'] ?? json['jp'] ?? '').toString(),
      mm: (json['mm'] ?? '').toString(),
    );
  }
}

class QuizItem {
  final String quizId;
  final String questionJp;
  final String questionFurigana;
  final String questionEn;
  final String questionMm;
  final List<QuizOption> options;
  final int correctIndex;
  final String explanationMm;

  const QuizItem({
    required this.quizId,
    required this.questionJp,
    required this.questionFurigana,
    required this.questionEn,
    required this.questionMm,
    required this.options,
    required this.correctIndex,
    required this.explanationMm,
  });

  factory QuizItem.fromJson(Map<String, dynamic> json) {
    final q = json['question'] as Map<String, dynamic>? ?? {};
    final opts = json['options'] as List<dynamic>? ?? [];
    return QuizItem(
      quizId: (json['quiz_id'] ?? '').toString(),
      questionJp: (q['jp'] ?? '').toString(),
      questionFurigana: (q['furigana'] ?? q['jp'] ?? '').toString(),
      questionEn: (q['en'] ?? '').toString(),
      questionMm: (q['mm'] ?? '').toString(),
      options: opts
          .map((e) => QuizOption.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      correctIndex: (json['correct_index'] ?? 0) is int
          ? json['correct_index'] as int
          : int.tryParse('${json['correct_index']}') ?? 0,
      explanationMm: (json['explanation_mm'] ?? '').toString(),
    );
  }
}

class ReadingItem {
  final String readingId;
  final String topicTag;
  final LocalizedText title;
  final String passageJp;
  final String passageFurigana;
  final String passageEn;
  final String passageMm;
  final String audioFile;
  final List<QuizItem> quiz;

  const ReadingItem({
    required this.readingId,
    required this.topicTag,
    required this.title,
    required this.passageJp,
    required this.passageFurigana,
    required this.passageEn,
    required this.passageMm,
    this.audioFile = '',
    required this.quiz,
  });

  factory ReadingItem.fromJson(Map<String, dynamic> json) {
    final passage = json['passage'] as Map<String, dynamic>? ?? {};
    final quizRaw = json['quiz'] as List<dynamic>? ?? [];
    final jp = (passage['jp'] ?? json['passage_jp'] ?? '').toString();
    final furigana =
        (passage['furigana'] ?? json['passage_furigana'] ?? jp).toString();
    return ReadingItem(
      readingId: (json['reading_id'] ?? '').toString(),
      topicTag: (json['topic_tag'] ?? 'Reading').toString(),
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>?),
      passageJp: jp,
      passageFurigana: furigana.isEmpty ? jp : furigana,
      passageEn: (passage['en'] ?? json['passage_en'] ?? '').toString(),
      passageMm: (passage['mm'] ?? json['passage_mm'] ?? '').toString(),
      audioFile: (json['audio_file'] ?? '').toString(),
      quiz: quizRaw
          .map((e) => QuizItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class ListeningItem {
  final String listeningId;
  final LocalizedText title;
  final String setting;
  final String visualDescEn;
  final String visualDescMm;
  final String imagePrompt;
  final String imageFile;
  final String audioFile;
  final List<DialogueTurn> script;
  final List<QuizItem> quiz;

  const ListeningItem({
    required this.listeningId,
    required this.title,
    required this.setting,
    required this.visualDescEn,
    required this.visualDescMm,
    required this.imagePrompt,
    required this.imageFile,
    required this.audioFile,
    required this.script,
    required this.quiz,
  });

  factory ListeningItem.fromJson(Map<String, dynamic> json) {
    final scene = json['scene'] as Map<String, dynamic>? ?? {};
    final scriptRaw = json['script'] as List<dynamic>? ?? [];
    final quizRaw = json['quiz'] as List<dynamic>? ?? [];
    return ListeningItem(
      listeningId: (json['listening_id'] ?? '').toString(),
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>?),
      setting: (scene['setting'] ?? '').toString(),
      visualDescEn: (scene['visual_description_en'] ?? '').toString(),
      visualDescMm: (scene['visual_description_mm'] ?? '').toString(),
      imagePrompt: (scene['image_prompt'] ?? '').toString(),
      imageFile: (json['image_file'] ?? '').toString(),
      audioFile: (json['audio_file'] ?? '').toString(),
      script: scriptRaw
          .map((e) => DialogueTurn.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      quiz: quizRaw
          .map((e) => QuizItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class LessonItem {
  final String lessonId;
  final String jlptLevel;
  final String jftLevel;
  final String themeTag;
  final LocalizedText title;
  final String canDoEn;
  final String canDoMm;
  final List<String> vocabIds;
  final List<String> kanjiIds;
  final List<String> grammarIds;
  final List<SentenceItem> sentences;
  final List<ReadingItem> reading;
  final List<ListeningItem> listening;

  const LessonItem({
    required this.lessonId,
    required this.jlptLevel,
    required this.jftLevel,
    required this.themeTag,
    required this.title,
    required this.canDoEn,
    required this.canDoMm,
    required this.vocabIds,
    required this.kanjiIds,
    required this.grammarIds,
    required this.sentences,
    this.reading = const [],
    required this.listening,
  });

  bool matchesLevel(String activeLevelCode) {
    return jlptLevel == activeLevelCode || jftLevel == activeLevelCode;
  }

  factory LessonItem.fromJson(Map<String, dynamic> json) {
    final canDo = json['can_do'] as Map<String, dynamic>? ?? {};
    final sentRaw = json['sample_sentences'] as List<dynamic>? ?? [];
    final readingRaw = json['reading'];
    final parsedReading = <ReadingItem>[];
    if (readingRaw is List) {
      for (final item in readingRaw) {
        if (item is Map) {
          parsedReading.add(
            ReadingItem.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    } else if (readingRaw is Map) {
      parsedReading.add(
        ReadingItem.fromJson(Map<String, dynamic>.from(readingRaw)),
      );
    }
    final lstRaw = json['listening'] as List<dynamic>? ?? [];
    return LessonItem(
      lessonId: (json['lesson_id'] ?? '').toString(),
      jlptLevel: (json['jlpt_level'] ?? 'N5').toString(),
      jftLevel: (json['jft_level'] ?? 'JFT_A1').toString(),
      themeTag: (json['theme_tag'] ?? '').toString(),
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>?),
      canDoEn: (canDo['en'] ?? '').toString(),
      canDoMm: (canDo['mm'] ?? '').toString(),
      vocabIds: List<String>.from(json['vocab_ids'] ?? []),
      kanjiIds: List<String>.from(json['kanji_ids'] ?? []),
      grammarIds: List<String>.from(json['grammar_ids'] ?? []),
      sentences: sentRaw
          .map((e) => SentenceItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      reading: parsedReading,
      listening: lstRaw
          .map((e) => ListeningItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class VocabItem {
  final String id;
  final String lessonId;
  final List<String> levels;
  final String word;
  final String reading;
  final String furigana;
  final String romaji;
  final String pos;
  final String chapterLabel;
  final String? crossBadge;
  final String en;
  final String mm;
  final String noteMm;
  final LocalizedText example;

  const VocabItem({
    required this.id,
    this.lessonId = '',
    required this.levels,
    required this.word,
    required this.reading,
    required this.furigana,
    required this.romaji,
    required this.pos,
    required this.chapterLabel,
    this.crossBadge,
    required this.en,
    required this.mm,
    required this.noteMm,
    required this.example,
  });

  factory VocabItem.fromJson(Map<String, dynamic> json) {
    final meaning = json['meaning'] as Map<String, dynamic>? ?? {};
    return VocabItem(
      id: (json['id'] ?? '').toString(),
      lessonId: (json['lesson_id'] ?? '').toString(),
      levels: List<String>.from(json['levels'] ?? []),
      word: (json['word'] ?? '').toString(),
      reading: (json['reading'] ?? '').toString(),
      furigana: (json['furigana'] ?? json['word'] ?? '').toString(),
      romaji: (json['romaji'] ?? '').toString(),
      pos: (json['pos'] ?? '').toString(),
      chapterLabel: (json['chapter_label'] ?? '').toString(),
      crossBadge: json['cross_badge']?.toString(),
      en: (meaning['en'] ?? '').toString(),
      mm: (meaning['mm'] ?? '').toString(),
      noteMm: (json['note_mm'] ?? '').toString(),
      example: LocalizedText.fromJson(json['example'] as Map<String, dynamic>?),
    );
  }
}

class KanjiExample {
  final String word;
  final String furigana;
  final String meaningMm;

  const KanjiExample({
    required this.word,
    required this.furigana,
    required this.meaningMm,
  });

  factory KanjiExample.fromJson(Map<String, dynamic> json) {
    return KanjiExample(
      word: (json['word'] ?? '').toString(),
      furigana: (json['furigana'] ?? json['word'] ?? '').toString(),
      meaningMm: (json['meaning_mm'] ?? '').toString(),
    );
  }
}

class KanjiItem {
  final String id;
  final String lessonId;
  final List<String> levels;
  final String kanji;
  final int strokes;
  final List<String> onyomi;
  final List<String> kunyomi;
  final String en;
  final String mm;
  final String groupTag;
  final String sources;
  final String noteEn;
  final String noteMm;
  final List<String> similarIds;
  final List<String> antonymIds;
  final List<KanjiExample> examples;

  const KanjiItem({
    required this.id,
    this.lessonId = '',
    required this.levels,
    required this.kanji,
    required this.strokes,
    required this.onyomi,
    required this.kunyomi,
    required this.en,
    required this.mm,
    required this.groupTag,
    required this.sources,
    required this.noteEn,
    required this.noteMm,
    required this.similarIds,
    required this.antonymIds,
    required this.examples,
  });

  factory KanjiItem.fromJson(Map<String, dynamic> json) {
    final meaning = json['meaning'] as Map<String, dynamic>? ?? {};
    final note = json['note'] as Map<String, dynamic>? ?? {};
    final exRaw = json['examples'] as List<dynamic>? ?? [];
    return KanjiItem(
      id: (json['id'] ?? '').toString(),
      lessonId: (json['lesson_id'] ?? '').toString(),
      levels: List<String>.from(json['levels'] ?? []),
      kanji: (json['kanji'] ?? '').toString(),
      strokes: (json['strokes'] ?? 0) is int
          ? json['strokes'] as int
          : int.tryParse('${json['strokes']}') ?? 0,
      onyomi: List<String>.from(json['onyomi'] ?? []),
      kunyomi: List<String>.from(json['kunyomi'] ?? []),
      en: (meaning['en'] ?? '').toString(),
      mm: (meaning['mm'] ?? '').toString(),
      groupTag: (json['group_tag'] ?? '').toString(),
      sources: (json['sources'] ?? '').toString(),
      noteEn: (note['en'] ?? '').toString(),
      noteMm: (note['mm'] ?? '').toString(),
      similarIds: List<String>.from(json['similar_ids'] ?? []),
      antonymIds: List<String>.from(json['antonym_ids'] ?? []),
      examples: exRaw
          .map((e) => KanjiExample.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class GrammarItem {
  final String id;
  final String lessonId;
  final List<String> levels;
  final String tag;
  final String pattern;
  final String formation;
  final String textbookEn;
  final String textbookMm;
  final String teacherTitle;
  final String teacherEn;
  final String teacherMm;
  final String teacherSource;
  final LocalizedText example;

  const GrammarItem({
    required this.id,
    this.lessonId = '',
    required this.levels,
    required this.tag,
    required this.pattern,
    required this.formation,
    required this.textbookEn,
    required this.textbookMm,
    required this.teacherTitle,
    required this.teacherEn,
    required this.teacherMm,
    required this.teacherSource,
    required this.example,
  });

  factory GrammarItem.fromJson(Map<String, dynamic> json) {
    final tb = json['textbook'] as Map<String, dynamic>? ?? {};
    final tn = json['teacher_note'] as Map<String, dynamic>? ?? {};
    return GrammarItem(
      id: (json['id'] ?? '').toString(),
      lessonId: (json['lesson_id'] ?? '').toString(),
      levels: List<String>.from(json['levels'] ?? []),
      tag: (json['tag'] ?? '').toString(),
      pattern: (json['pattern'] ?? '').toString(),
      formation: (json['formation'] ?? '').toString(),
      textbookEn: (tb['en'] ?? '').toString(),
      textbookMm: (tb['mm'] ?? '').toString(),
      teacherTitle: (tn['title'] ?? 'Teacher Note').toString(),
      teacherEn: (tn['en'] ?? '').toString(),
      teacherMm: (tn['mm'] ?? '').toString(),
      teacherSource: (tn['source'] ?? '').toString(),
      example: LocalizedText.fromJson(json['example'] as Map<String, dynamic>?),
    );
  }
}

class TeacherTipItem {
  final String id;
  final List<String> levels;
  final String? grammarId;
  final String? lessonId;
  final String category;
  final String title;
  final String en;
  final String mm;
  final LocalizedText example;
  final String source;

  const TeacherTipItem({
    required this.id,
    required this.levels,
    this.grammarId,
    this.lessonId,
    required this.category,
    required this.title,
    required this.en,
    required this.mm,
    required this.example,
    required this.source,
  });

  factory TeacherTipItem.fromJson(Map<String, dynamic> json) {
    return TeacherTipItem(
      id: (json['id'] ?? '').toString(),
      levels: List<String>.from(json['levels'] ?? []),
      grammarId: json['grammar_id']?.toString(),
      lessonId: json['lesson_id']?.toString(),
      category: (json['category'] ?? 'Study Tip').toString(),
      title: (json['title'] ?? '').toString(),
      en: (json['en'] ?? '').toString(),
      mm: (json['mm'] ?? '').toString(),
      example: LocalizedText.fromJson(json['example'] as Map<String, dynamic>?),
      source: (json['source'] ?? '').toString(),
    );
  }
}

class KanaPair {
  final String display;
  final String romaji;

  const KanaPair({required this.display, required this.romaji});

  factory KanaPair.fromJson(Map<String, dynamic> json) {
    return KanaPair(
      display: (json['display'] ?? '').toString(),
      romaji: (json['romaji'] ?? '').toString(),
    );
  }
}

class ReferenceData {
  final List<KanaPair> kanaPreview;
  final List<Map<String, String>> curriculumTracks;
  final List<Map<String, dynamic>> studyTables;

  const ReferenceData({
    required this.kanaPreview,
    required this.curriculumTracks,
    required this.studyTables,
  });

  factory ReferenceData.fromJson(Map<String, dynamic> json) {
    final kanaRaw = json['kana_preview'] as List<dynamic>? ?? [];
    final tracksRaw = json['curriculum_tracks'] as List<dynamic>? ?? [];
    final tablesRaw = json['study_tables'] as List<dynamic>? ?? [];
    return ReferenceData(
      kanaPreview: kanaRaw
          .map((e) => KanaPair.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      curriculumTracks: tracksRaw
          .map(
            (e) => Map<String, String>.from(
              (e as Map).map((k, v) => MapEntry('$k', '$v')),
            ),
          )
          .toList(),
      studyTables: tablesRaw
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
    );
  }
}

class AppUpdateInfo {
  final String latestVersion;
  final int latestBuild;
  final bool forceUpdate;
  final String apkDownloadUrl;
  final String changelogMm;

  const AppUpdateInfo({
    required this.latestVersion,
    required this.latestBuild,
    required this.forceUpdate,
    required this.apkDownloadUrl,
    required this.changelogMm,
  });

  bool isNewerThan(int currentBuild) =>
      latestBuild > currentBuild && apkDownloadUrl.isNotEmpty;

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      latestVersion: (json['latest_version'] ?? '1.0.0').toString(),
      latestBuild: (json['latest_build'] ?? 1) is int
          ? json['latest_build'] as int
          : int.tryParse('${json['latest_build']}') ?? 1,
      forceUpdate: json['force_update'] == true,
      apkDownloadUrl: (json['apk_download_url'] ?? '').toString(),
      changelogMm: (json['changelog_mm'] ?? '').toString(),
    );
  }
}
