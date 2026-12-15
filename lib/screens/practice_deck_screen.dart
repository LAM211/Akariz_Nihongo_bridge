import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/furigana_text.dart';
import '../widgets/common_widgets.dart';

class PracticeDeckScreen extends StatefulWidget {
  final AppState appState;
  const PracticeDeckScreen({super.key, required this.appState});

  @override
  State<PracticeDeckScreen> createState() => _PracticeDeckScreenState();
}

class _PracticeDeckScreenState extends State<PracticeDeckScreen> {
  int _idx = 0;
  bool _flipped = false;

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final list = appState.filteredVocab;
    if (list.isEmpty) {
      return const Center(
        child: Text('No flashcards available for this level yet.'),
      );
    }

    final safeIdx = _idx % list.length;
    final card = list[safeIdx];
    final saved = appState.bookmarks.contains(card.id);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${appState.level.shortLabel} Flashcards • ${safeIdx + 1} / ${list.length}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E3A5F),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => setState(() => _flipped = !_flipped),
          child: Card(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 260),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${card.chapterLabel} • ${card.pos}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF71717A),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FuriganaText(
                    card.furigana,
                    showFurigana: appState.showFurigana,
                    style: const TextStyle(
                      fontSize: 32,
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
                  if (_flipped) ...[
                    const Divider(height: 28),
                    TranslationBlock(
                      appState: appState,
                      en: card.en,
                      mm: card.mm,
                      compact: true,
                    ),
                    if (card.noteMm.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          card.noteMm,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9A3412),
                          ),
                        ),
                      ),
                    ],
                  ] else ...[
                    const SizedBox(height: 18),
                    const Text(
                      'Tap card to flip',
                      style: TextStyle(fontSize: 12, color: Color(0xFF71717A)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton(
              onPressed: () => setState(() {
                _idx = (safeIdx - 1 + list.length) % list.length;
                _flipped = false;
              }),
              child: const Text('Previous'),
            ),
            IconButton.filledTonal(
              onPressed: () => appState.audio.speakJapanese(
                card.reading.isEmpty ? card.word : card.reading,
                slow: appState.slowAudio,
              ),
              icon: const Icon(Icons.volume_up_rounded),
            ),
            IconButton(
              onPressed: () => appState.toggleBookmark(card.id),
              icon: Icon(
                saved ? Icons.star_rounded : Icons.star_outline_rounded,
                color: saved
                    ? const Color(0xFFD97706)
                    : const Color(0xFFA1A1AA),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A5F),
              ),
              onPressed: () => setState(() {
                _idx = (safeIdx + 1) % list.length;
                _flipped = false;
              }),
              child: const Text('Next'),
            ),
          ],
        ),
      ],
    );
  }
}
