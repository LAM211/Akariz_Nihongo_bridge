import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/furigana_text.dart';
import '../models/content_models.dart';
import '../services/content_repository.dart';
import '../widgets/common_widgets.dart';

class LessonDetailScreen extends StatefulWidget {
  final AppState appState;
  final LessonIndexItem stub;

  const LessonDetailScreen({
    super.key,
    required this.appState,
    required this.stub,
  });

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  int _stepIndex = 0; // 0=Words, 1=Grammar, 2=Sentences, 3=Reading, 4=Listening, 5=Kanji
  bool _vocabCardMode = false;
  bool _blurRecall = false;
  int _cardIdx = 0;
  bool _cardFlipped = false;
  final Set<String> _revealedIds = {};
  final Map<String, int> _quizAnswers = {};
  String? _selectedKanjiId;
  bool _isPlayingAudio = false;
  bool _isDownloading = false;

  static const _stepLabels = [
    '① စကားလုံး',
    '② သဒ္ဒါ & မှတ်စု',
    '③ ဝါကျ',
    '④ စာဖတ်',
    '⑤ နားထောင်',
    '⑥ ခန်းဂျိ',
  ];

  @override
  void initState() {
    super.initState();
    final lesson = widget.appState.findLessonById(widget.stub.lessonId);
    if (lesson != null) {
      for (final lst in lesson.listening) {
        if (lst.imageFile.isNotEmpty) {
          widget.appState.ensureMediaCachedCheck(lst.imageFile).then((f) {
            if (f != null && mounted) setState(() {});
          });
        }
        if (lst.audioFile.isNotEmpty) {
          widget.appState.ensureMediaCachedCheck(lst.audioFile).then((f) {
            if (f != null && mounted) setState(() {});
          });
        }
      }
    }
  }

  @override
  void dispose() {
    widget.appState.audio.stopAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final lesson = appState.findLessonById(widget.stub.lessonId);
        final done = appState.completedLessons.contains(widget.stub.lessonId);
        final p = appState.themeStyle.palette;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: p.bg,
            foregroundColor: p.text,
            elevation: 0,
            title: Text(
              widget.stub.themeTag.isEmpty
                  ? 'Lesson Detail'
                  : widget.stub.themeTag,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            actions: [
              IconButton(
                onPressed: () => showDisplaySyncSheet(context, appState),
                icon: const Icon(Icons.tune_rounded),
                tooltip: 'Display & Audio',
              ),
              TextButton.icon(
                onPressed: () =>
                    appState.toggleLessonCompleted(widget.stub.lessonId),
                icon: Icon(
                  done ? Icons.check_circle : Icons.check_circle_outline,
                  color: done ? const Color(0xFF15803D) : p.textMuted,
                  size: 18,
                ),
                label: Text(
                  done ? 'Done' : 'Complete',
                  style: TextStyle(
                    color: done ? const Color(0xFF15803D) : p.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          body: lesson == null
              ? _buildComingSoonBody(appState)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FuriganaText(
                              lesson.title.jp,
                              showFurigana: appState.showFurigana,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: p.text,
                              ),
                            ),
                            TranslationBlock(
                              appState: appState,
                              en: lesson.title.en,
                              mm: lesson.title.mm,
                              compact: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: _stepLabels.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final active = _stepIndex == idx;
                          return ChoiceChip(
                            label: Text(
                              _stepLabels[idx],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: active ? Colors.white : p.textMuted,
                              ),
                            ),
                            selected: active,
                            showCheckmark: false,
                            selectedColor: p.accent,
                            backgroundColor: p.surface,
                            side: BorderSide(color: p.border),
                            onSelected: (_) {
                              appState.audio.stopAll();
                              setState(() {
                                _stepIndex = idx;
                                _isPlayingAudio = false;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(child: _buildStepBody(appState, lesson)),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildComingSoonBody(AppState appState) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FuriganaText(
                widget.stub.titleJp,
                showFurigana: appState.showFurigana,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TranslationBlock(
                appState: appState,
                en: widget.stub.titleEn,
                mm: widget.stub.titleMm,
              ),
              const SizedBox(height: 16),
              const Text(
                'ဤအခန်းသည် သင်ရိုးစာရင်းထဲတွင် ပါဝင်ပြီး Remote Content မှတစ်ဆင့် Sync လုပ်ယူနိုင်မည် ဖြစ်ပါသည်။',
                style: TextStyle(fontSize: 13.5, color: Color(0xFF52525B)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepBody(AppState appState, LessonItem lesson) {
    switch (_stepIndex) {
      case 0:
        return _buildVocabStep(appState, lesson);
      case 1:
        return _buildGrammarStep(appState, lesson);
      case 2:
        return _buildSentencesStep(appState, lesson);
      case 3:
        return _buildReadingStep(appState, lesson);
      case 4:
        return _buildListeningStep(appState, lesson);
      default:
        return _buildKanjiStep(appState, lesson);
    }
  }

  Widget _buildVocabStep(AppState appState, LessonItem lesson) {
    final list = appState.vocab
        .where(
          (v) =>
              v.lessonId == lesson.lessonId || lesson.vocabIds.contains(v.id),
        )
        .toList();

    if (list.isEmpty) {
      return const Center(child: Text('No vocabulary added for this chapter.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            ChoiceChip(
              label: const Text('List'),
              selected: !_vocabCardMode,
              onSelected: (_) => setState(() => _vocabCardMode = false),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Flip Cards'),
              selected: _vocabCardMode,
              onSelected: (_) => setState(() {
                _vocabCardMode = true;
                _cardIdx = 0;
                _cardFlipped = false;
              }),
            ),
            const Spacer(),
            if (!_vocabCardMode)
              FilterChip(
                label: Text(_blurRecall ? 'Reveal All' : 'Self-Test Hide'),
                selected: _blurRecall,
                onSelected: (val) => setState(() {
                  _blurRecall = val;
                  _revealedIds.clear();
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_vocabCardMode)
          _buildFlipCard(appState, list)
        else
          ...list.map((v) {
            final hidden = _blurRecall && !_revealedIds.contains(v.id);
            final saved = appState.bookmarks.contains(v.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: hidden
                    ? () => setState(() => _revealedIds.add(v.id))
                    : null,
                borderRadius: BorderRadius.circular(20),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${v.pos} • ${v.romaji}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF71717A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  FuriganaText(
                                    v.furigana,
                                    showFurigana: appState.showFurigana,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => appState.audio.speakJapanese(
                                v.reading.isEmpty ? v.word : v.reading,
                                slow: appState.slowAudio,
                              ),
                              icon: const Icon(
                                Icons.volume_up_rounded,
                                color: Color(0xFF1E3A5F),
                              ),
                            ),
                            IconButton(
                              onPressed: () => appState.toggleBookmark(v.id),
                              icon: Icon(
                                saved
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: saved
                                    ? const Color(0xFFD97706)
                                    : const Color(0xFFA1A1AA),
                              ),
                            ),
                          ],
                        ),
                        if (hidden)
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Tap to reveal meaning',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF9A3412),
                              ),
                            ),
                          )
                        else ...[
                          TranslationBlock(
                            appState: appState,
                            en: v.en,
                            mm: v.mm,
                            compact: true,
                          ),
                          if (v.noteMm.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                v.noteMm,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9A3412),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildFlipCard(AppState appState, List<VocabItem> list) {
    final safeIdx = _cardIdx % list.length;
    final card = list[safeIdx];
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _cardFlipped = !_cardFlipped),
          child: Card(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 240),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${safeIdx + 1} / ${list.length} • ${card.pos}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF71717A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FuriganaText(
                    card.furigana,
                    showFurigana: appState.showFurigana,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    card.romaji,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  if (_cardFlipped) ...[
                    const Divider(height: 28),
                    TranslationBlock(
                      appState: appState,
                      en: card.en,
                      mm: card.mm,
                      compact: true,
                    ),
                  ] else ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Tap card to reveal meaning',
                      style: TextStyle(fontSize: 12, color: Color(0xFF71717A)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton(
              onPressed: () => setState(() {
                _cardIdx = (safeIdx - 1 + list.length) % list.length;
                _cardFlipped = false;
              }),
              child: const Text('Previous'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => appState.audio.speakJapanese(
                card.reading.isEmpty ? card.word : card.reading,
                slow: appState.slowAudio,
              ),
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Listen'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A5F),
              ),
              onPressed: () => setState(() {
                _cardIdx = (safeIdx + 1) % list.length;
                _cardFlipped = false;
              }),
              child: const Text('Next'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGrammarStep(AppState appState, LessonItem lesson) {
    final rules = appState.grammar
        .where(
          (g) =>
              g.lessonId == lesson.lessonId || lesson.grammarIds.contains(g.id),
        )
        .toList();
    final tips = appState.tipsForLesson(lesson.lessonId);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...rules.map(
          (g) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.tag,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E3A5F),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      g.pattern,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F0EA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        g.formation,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    TranslationBlock(
                      appState: appState,
                      en: g.textbookEn,
                      mm: g.textbookMm,
                    ),
                    const SizedBox(height: 12),
                    TeacherNoteCard(
                      appState: appState,
                      title: g.teacherTitle,
                      en: g.teacherEn,
                      mm: g.teacherMm,
                      source: g.teacherSource,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FuriganaText(
                                g.example.jp,
                                showFurigana: appState.showFurigana,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TranslationBlock(
                                appState: appState,
                                en: g.example.en,
                                mm: g.example.mm,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => appState.audio.speakJapanese(
                            g.example.jp,
                            slow: appState.slowAudio,
                          ),
                          icon: const Icon(
                            Icons.volume_up_rounded,
                            color: Color(0xFF1E3A5F),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        ...tips.map(
          (t) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TeacherNoteCard(
              appState: appState,
              title: t.title,
              en: t.en,
              mm: t.mm,
              source: t.source,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSentencesStep(AppState appState, LessonItem lesson) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F0EA),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Can-do Goal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E3A5F),
                ),
              ),
              TranslationBlock(
                appState: appState,
                en: lesson.canDoEn,
                mm: lesson.canDoMm,
                compact: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...lesson.sentences.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: FuriganaText(
                            s.furigana,
                            showFurigana: appState.showFurigana,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => appState.audio.speakJapanese(
                            s.jp,
                            slow: appState.slowAudio,
                          ),
                          icon: const Icon(
                            Icons.volume_up_rounded,
                            color: Color(0xFF1E3A5F),
                          ),
                        ),
                      ],
                    ),
                    TranslationBlock(
                      appState: appState,
                      en: s.en,
                      mm: s.mm,
                      compact: true,
                    ),
                    if (s.nuanceEn.isNotEmpty || s.nuanceMm.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      TeacherNoteCard(
                        appState: appState,
                        title: 'Nuance Note',
                        en: s.nuanceEn,
                        mm: s.nuanceMm,
                        source: '',
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadingStep(AppState appState, LessonItem lesson) {
    if (lesson.reading.isEmpty) {
      return const Center(
        child: Text('No reading passage for this chapter yet.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: lesson.reading.map((rd) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rd.topicTag,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E3A5F),
                                ),
                              ),
                              const SizedBox(height: 4),
                              FuriganaText(
                                rd.title.jp,
                                showFurigana: appState.showFurigana,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () => appState.audio.speakJapanese(
                            rd.passageJp,
                            slow: appState.slowAudio,
                          ),
                          icon: const Icon(Icons.volume_up_rounded),
                        ),
                      ],
                    ),
                    TranslationBlock(
                      appState: appState,
                      en: rd.title.en,
                      mm: rd.title.mm,
                      compact: true,
                    ),
                    const Divider(height: 24),
                    FuriganaText(
                      rd.passageFurigana,
                      showFurigana: appState.showFurigana,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        height: 1.7,
                      ),
                    ),
                    TranslationBlock(
                      appState: appState,
                      en: rd.passageEn,
                      mm: rd.passageMm,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            ..._buildQuizWidgets(appState, rd.quiz),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildListeningStep(AppState appState, LessonItem lesson) {
    if (lesson.listening.isEmpty) {
      return const Center(
        child: Text('No listening dialogue for this chapter yet.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: lesson.listening.map((lst) {
        final p = appState.themeStyle.palette;
        final cachedImg = appState.cachedMediaFiles[lst.imageFile];
        final cachedAudio = appState.cachedMediaFiles[lst.audioFile];
        final isCached = (cachedImg != null && cachedImg.existsSync()) ||
            (cachedAudio != null && cachedAudio.existsSync());
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (cachedImg != null && cachedImg.existsSync())
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          cachedImg,
                          height: 170,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.surfaceAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lst.setting,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p.accentText,
                              ),
                            ),
                            TranslationBlock(
                              appState: appState,
                              en: lst.visualDescEn,
                              mm: lst.visualDescMm,
                              compact: true,
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    FuriganaText(
                      lst.title.jp,
                      showFurigana: appState.showFurigana,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: p.accent,
                            ),
                            onPressed: () async {
                              if (_isPlayingAudio) {
                                await appState.audio.stopAll();
                                if (mounted) {
                                  setState(() => _isPlayingAudio = false);
                                }
                                return;
                              }
                              setState(() => _isPlayingAudio = true);
                              final audioFile = await appState
                                  .ensureMediaCachedCheck(lst.audioFile);
                              final remoteAudioUrl = lst.audioFile.isNotEmpty
                                  ? '${ContentRepository.remoteBaseUrl}/listening_media/${lst.audioFile}'
                                  : null;
                              final playedMp3 =
                                  await appState.audio.playListeningAudio(
                                cachedFile: audioFile,
                                remoteUrl: remoteAudioUrl,
                                speed: appState.slowAudio ? 0.85 : 1.0,
                              );
                              if (playedMp3) {
                                if (mounted) {
                                  setState(() => _isPlayingAudio = false);
                                }
                              } else {
                                await appState.audio.speakDialogueScript(
                                  lst.script,
                                  slow: appState.slowAudio,
                                  onDone: () {
                                    if (mounted) {
                                      setState(() => _isPlayingAudio = false);
                                    }
                                  },
                                );
                              }
                            },
                            icon: Icon(
                              _isPlayingAudio
                                  ? Icons.stop_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(_isPlayingAudio ? 'Stop' : 'Play'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => appState.toggleSlowAudio(),
                          child: Text(appState.slowAudio ? '0.85x' : '1.0x'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: _isDownloading
                              ? null
                              : () async {
                                  setState(() => _isDownloading = true);
                                  final messenger =
                                      ScaffoldMessenger.of(context);
                                  final ok = await appState
                                      .downloadListeningMedia(lst);
                                  if (!mounted) return;
                                  setState(() => _isDownloading = false);
                                  messenger.showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: p.accent,
                                      content: Text(
                                        ok
                                            ? 'နားထောင်ခန်း Audio နှင့် ပုံကို Offline သိမ်းပြီးပါပြီ'
                                            : 'Remote Server တွင် မီဒီယာဖိုင် မတင်ရသေးပါ (TTS ဖြင့် နားထောင်နိုင်ပါသည်)',
                                      ),
                                    ),
                                  );
                                },
                          icon: _isDownloading
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  isCached
                                      ? Icons.cloud_done_rounded
                                      : Icons.download_for_offline_rounded,
                                  size: 18,
                                ),
                          label: Text(isCached ? 'Offline ပြီး' : 'Offline'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...lst.script.map((turn) {
              final p = appState.themeStyle.palette;
              final isFemale = turn.voiceGender == 'female';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  margin: EdgeInsets.zero,
                  color: isFemale ? p.surface : p.surfaceAlt,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${isFemale ? '♀' : '♂'} ${turn.speaker}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p.accentText,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () => appState.audio.speakJapanese(
                                turn.jp,
                                slow: appState.slowAudio,
                                voiceGender: turn.voiceGender,
                              ),
                              icon: Icon(
                                Icons.volume_up_rounded,
                                size: 20,
                                color: p.accentText,
                              ),
                            ),
                          ],
                        ),
                        FuriganaText(
                          turn.furigana,
                          showFurigana: appState.showFurigana,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TranslationBlock(
                          appState: appState,
                          en: turn.en,
                          mm: turn.mm,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            ..._buildQuizWidgets(appState, lst.quiz),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildKanjiStep(AppState appState, LessonItem lesson) {
    final p = appState.themeStyle.palette;
    final list = appState.kanji
        .where(
          (k) =>
              k.lessonId == lesson.lessonId || lesson.kanjiIds.contains(k.id),
        )
        .toList();

    if (list.isEmpty) {
      return const Center(child: Text('No Kanji linked to this chapter yet.'));
    }

    final active = list.firstWhere(
      (k) => k.id == _selectedKanjiId,
      orElse: () => appState.kanji.firstWhere(
        (k) => k.id == _selectedKanjiId,
        orElse: () => list.first,
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: list.map((k) {
            final selected = active.id == k.id;
            return ChoiceChip(
              label: Text(
                '${k.kanji} (${k.en})',
                style: TextStyle(
                  color: selected ? Colors.white : p.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              selected: selected,
              showCheckmark: false,
              selectedColor: p.accent,
              backgroundColor: p.surface,
              onSelected: (_) => setState(() => _selectedKanjiId = k.id),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.bg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.border),
                      ),
                      child: Text(
                        active.kanji,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          color: p.accentText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${active.strokes} Strokes • ${active.groupTag}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF71717A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '音: ${active.onyomi.join('、')}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E3A5F),
                            ),
                          ),
                          Text(
                            '訓: ${active.kunyomi.join('、')}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TranslationBlock(
                            appState: appState,
                            en: active.en,
                            mm: active.mm,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TeacherNoteCard(
                  appState: appState,
                  title: 'Memory Aid • မှတ်သားနည်း',
                  en: active.noteEn,
                  mm: active.noteMm,
                  source: '',
                ),
                const SizedBox(height: 14),
                const Text(
                  'Related Words • ဆက်စပ် စကားလုံးများ',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...active.examples.map(
                  (ex) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FuriganaText(
                                ex.furigana,
                                showFurigana: appState.showFurigana,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (appState.langMode.showMm)
                                Text(
                                  ex.meaningMm,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF52525B),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => appState.audio.speakJapanese(
                            ex.word,
                            slow: appState.slowAudio,
                          ),
                          icon: const Icon(
                            Icons.volume_up_rounded,
                            color: Color(0xFF1E3A5F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (active.similarIds.isNotEmpty ||
                    active.antonymIds.isNotEmpty) ...[
                  const Divider(height: 24),
                  ...active.similarIds.map((simId) {
                    final match = appState.kanji.where((k) => k.id == simId);
                    if (match.isEmpty) return const SizedBox.shrink();
                    final rel = match.first;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () => setState(() => _selectedKanjiId = rel.id),
                      leading: Text(
                        rel.kanji,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E3A5F),
                        ),
                      ),
                      title: const Text(
                        'ရေးသားပုံတူ • Similar Shape',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E3A5F),
                        ),
                      ),
                      subtitle: Text('${rel.en} / ${rel.mm}'),
                      trailing: const Icon(Icons.chevron_right),
                    );
                  }),
                  ...active.antonymIds.map((antId) {
                    final match = appState.kanji.where((k) => k.id == antId);
                    if (match.isEmpty) return const SizedBox.shrink();
                    final rel = match.first;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () => setState(() => _selectedKanjiId = rel.id),
                      leading: Text(
                        rel.kanji,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC2410C),
                        ),
                      ),
                      title: const Text(
                        'ဆန့်ကျင်ဘက် • Antonym',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC2410C),
                        ),
                      ),
                      subtitle: Text('${rel.en} / ${rel.mm}'),
                      trailing: const Icon(Icons.chevron_right),
                    );
                  }),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildQuizWidgets(AppState appState, List<QuizItem> quizList) {
    final p = appState.themeStyle.palette;
    return quizList.map((q) {
      final picked = _quizAnswers[q.quizId];
      final answered = picked != null;
      final isRight = picked == q.correctIndex;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FuriganaText(
                  q.questionFurigana,
                  showFurigana: appState.showFurigana,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TranslationBlock(
                  appState: appState,
                  en: q.questionEn,
                  mm: q.questionMm,
                  compact: true,
                ),
                const SizedBox(height: 10),
                ...List.generate(q.options.length, (idx) {
                  final opt = q.options[idx];
                  final chosen = picked == idx;
                  final correctOpt = idx == q.correctIndex;
                  Color bg = p.bg;
                  Color border = p.border;
                  if (answered) {
                    if (correctOpt) {
                      bg = p.isDark
                          ? const Color(0xFF11261C)
                          : const Color(0xFFF0FDF4);
                      border = p.isDark
                          ? const Color(0xFF22543D)
                          : const Color(0xFF86EFAC);
                    } else if (chosen) {
                      bg = p.isDark
                          ? const Color(0xFF2B1518)
                          : const Color(0xFFFEF2F2);
                      border = p.isDark
                          ? const Color(0xFF7F1D1D)
                          : const Color(0xFFFCA5A5);
                    }
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => setState(() => _quizAnswers[q.quizId] = idx),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FuriganaText(
                              opt.furigana,
                              showFurigana: appState.showFurigana,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (appState.langMode.showMm)
                              Text(
                                opt.mm,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (answered)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isRight
                          ? (p.isDark
                              ? const Color(0xFF11261C)
                              : const Color(0xFFF0FDF4))
                          : p.noteBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      q.explanationMm,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isRight
                            ? (p.isDark
                                ? const Color(0xFFBBF7D0)
                                : const Color(0xFF166534))
                            : p.noteBody,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }
}
