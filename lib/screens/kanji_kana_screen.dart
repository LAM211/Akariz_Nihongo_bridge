import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/furigana_text.dart';
import '../widgets/common_widgets.dart';

class _KanjiWatermarkPainter extends CustomPainter {
  final String kanji;
  final Color color;

  const _KanjiWatermarkPainter({required this.kanji, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    if (kanji == '山' || kanji == '出') {
      final path = Path()
        ..moveTo(w * 0.08, h * 0.86)
        ..lineTo(w * 0.34, h * 0.34)
        ..lineTo(w * 0.50, h * 0.64)
        ..lineTo(w * 0.66, h * 0.24)
        ..lineTo(w * 0.92, h * 0.86)
        ..close();
      canvas.drawPath(path, fillPaint);
      final ridge = Path()
        ..moveTo(w * 0.14, h * 0.86)
        ..lineTo(w * 0.42, h * 0.38)
        ..lineTo(w * 0.60, h * 0.68)
        ..lineTo(w * 0.76, h * 0.32)
        ..lineTo(w * 0.92, h * 0.86);
      canvas.drawPath(ridge, strokePaint);
    } else if (kanji == '入') {
      canvas.drawLine(
        Offset(w * 0.24, h * 0.25),
        Offset(w * 0.76, h * 0.25),
        strokePaint,
      );
      canvas.drawLine(
        Offset(w * 0.34, h * 0.25),
        Offset(w * 0.32, h * 0.84),
        strokePaint,
      );
      canvas.drawLine(
        Offset(w * 0.66, h * 0.25),
        Offset(w * 0.68, h * 0.84),
        strokePaint,
      );
      canvas.drawCircle(Offset(w * 0.50, h * 0.56), w * 0.16, fillPaint);
    } else if (kanji == '私') {
      canvas.drawCircle(Offset(w * 0.54, h * 0.50), w * 0.22, fillPaint);
      final stalk = Path()
        ..moveTo(w * 0.32, h * 0.85)
        ..quadraticBezierTo(w * 0.34, h * 0.50, w * 0.44, h * 0.24);
      canvas.drawPath(stalk, strokePaint);
    } else if (kanji == '先') {
      canvas.drawCircle(Offset(w * 0.50, h * 0.44), w * 0.16, fillPaint);
      canvas.drawLine(
        Offset(w * 0.16, h * 0.64),
        Offset(w * 0.84, h * 0.64),
        strokePaint,
      );
    } else if (kanji == '和') {
      canvas.drawCircle(
        Offset(w * 0.50, h * 0.50),
        w * 0.26,
        Paint()
          ..color = color.withValues(alpha: 0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );
    } else if (kanji == '本' || kanji == '休') {
      canvas.drawCircle(Offset(w * 0.56, h * 0.38), w * 0.18, fillPaint);
      canvas.drawLine(
        Offset(w * 0.56, h * 0.38),
        Offset(w * 0.56, h * 0.78),
        strokePaint,
      );
      canvas.drawLine(
        Offset(w * 0.20, h * 0.82),
        Offset(w * 0.82, h * 0.82),
        strokePaint,
      );
    } else {
      canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.23, fillPaint);
      final wave = Path()
        ..moveTo(w * 0.16, h * 0.72)
        ..quadraticBezierTo(w * 0.34, h * 0.62, w * 0.50, h * 0.72)
        ..quadraticBezierTo(w * 0.66, h * 0.82, w * 0.84, h * 0.72);
      canvas.drawPath(wave, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _KanjiWatermarkPainter oldDelegate) =>
      oldDelegate.kanji != kanji || oldDelegate.color != color;
}

class KanjiKanaScreen extends StatefulWidget {
  final AppState appState;
  const KanjiKanaScreen({super.key, required this.appState});

  @override
  State<KanjiKanaScreen> createState() => _KanjiKanaScreenState();
}

class _KanjiKanaScreenState extends State<KanjiKanaScreen> {
  bool _showKana = false;
  String? _selectedKanjiId;

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final p = appState.themeStyle.palette;
    final kanjiList = appState.kanji;
    final kanaList = appState.references?.kanaPreview ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kanji & Kana Studio',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: p.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _showKana = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: !_showKana ? p.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        'Kanji',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: !_showKana ? p.accentText : p.textMuted,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _showKana = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _showKana ? p.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        '46 Kana',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _showKana ? p.accentText : p.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_showKana)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.95,
            ),
            itemCount: kanaList.length,
            itemBuilder: (_, idx) {
              final pair = kanaList[idx];
              return InkWell(
                onTap: () => appState.audio.speakJapanese(
                  pair.display.split(' / ').first,
                  slow: appState.slowAudio,
                ),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        pair.display,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        pair.romaji,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: p.accentText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          )
        else if (kanjiList.isEmpty)
          const Center(child: Text('No Kanji entries loaded yet.'))
        else ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: kanjiList.map((k) {
                final active =
                    (_selectedKanjiId ?? kanjiList.first.id) == k.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      '${k.kanji} ${k.en.split(',').first}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : p.text,
                      ),
                    ),
                    selected: active,
                    showCheckmark: false,
                    selectedColor: p.accent,
                    backgroundColor: p.surface,
                    onSelected: (_) => setState(() => _selectedKanjiId = k.id),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Builder(
            builder: (_) {
              final active = kanjiList.firstWhere(
                (k) => k.id == _selectedKanjiId,
                orElse: () => kanjiList.first,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                active.groupTag,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.textMuted,
                                ),
                              ),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.surfaceAlt,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${active.strokes} strokes',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: p.textMuted,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    onPressed: () =>
                                        appState.audio.speakJapanese(
                                      active.kunyomi.isNotEmpty
                                          ? active.kunyomi.first
                                              .replaceAll('.', '')
                                          : (active.onyomi.isNotEmpty
                                              ? active.onyomi.first
                                              : active.kanji),
                                      slow: appState.slowAudio,
                                    ),
                                    icon: Icon(
                                      Icons.volume_up_rounded,
                                      color: p.accentText,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 164,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(220, 160),
                                  painter: _KanjiWatermarkPainter(
                                    kanji: active.kanji,
                                    color: p.accentText,
                                  ),
                                ),
                                Text(
                                  active.kanji,
                                  style: TextStyle(
                                    fontSize: 78,
                                    fontWeight: FontWeight.w700,
                                    color: p.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            alignment: WrapAlignment.center,
                            children: [
                              if (active.onyomi.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.surfaceAlt,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'On: ${active.onyomi.join('・')}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: p.text,
                                    ),
                                  ),
                                ),
                              if (active.kunyomi.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.surfaceAlt,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Kun: ${active.kunyomi.join('・')}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: p.text,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (appState.langMode.showEn)
                            Text(
                              active.en,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: p.text,
                              ),
                            ),
                          if (appState.langMode.showMm) ...[
                            const SizedBox(height: 4),
                            Text(
                              active.mm,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: p.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (active.similarIds.isNotEmpty ||
                      active.antonymIds.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ...active.similarIds.map((simId) {
                      final match = kanjiList.where((k) => k.id == simId);
                      if (match.isEmpty) return const SizedBox.shrink();
                      final rel = match.first;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            onTap: () =>
                                setState(() => _selectedKanjiId = rel.id),
                            leading: Text(
                              rel.kanji,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: p.accentText,
                              ),
                            ),
                            title: Text(
                              'Similar Shape • ရေးသားပုံတူ',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: p.accentText,
                              ),
                            ),
                            subtitle: Text('${rel.en} / ${rel.mm}'),
                            trailing: const Icon(Icons.chevron_right),
                          ),
                        ),
                      );
                    }),
                    ...active.antonymIds.map((antId) {
                      final match = kanjiList.where((k) => k.id == antId);
                      if (match.isEmpty) return const SizedBox.shrink();
                      final rel = match.first;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            onTap: () =>
                                setState(() => _selectedKanjiId = rel.id),
                            leading: Text(
                              rel.kanji,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: p.noteTitle,
                              ),
                            ),
                            title: Text(
                              'Opposite • ဆန့်ကျင်ဘက်',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: p.noteTitle,
                              ),
                            ),
                            subtitle: Text('${rel.en} / ${rel.mm}'),
                            trailing: const Icon(Icons.chevron_right),
                          ),
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 12),
                  TeacherNoteCard(
                    appState: appState,
                    title: 'Memory Aid • မှတ်သားနည်း',
                    en: active.noteEn,
                    mm: active.noteMm,
                    source: '',
                  ),
                  const SizedBox(height: 12),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Column(
                      children: List.generate(active.examples.length, (i) {
                        final ex = active.examples[i];
                        return Column(
                          children: [
                            if (i > 0) Divider(height: 1, color: p.border),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        FuriganaText(
                                          ex.furigana,
                                          showFurigana: appState.showFurigana,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: p.text,
                                          ),
                                        ),
                                        if (appState.langMode.showMm &&
                                            ex.meaningMm.isNotEmpty)
                                          Text(
                                            ex.meaningMm,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: p.textMuted,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        appState.audio.speakJapanese(
                                      ex.word,
                                      slow: appState.slowAudio,
                                    ),
                                    icon: Icon(
                                      Icons.volume_up_rounded,
                                      color: p.accentText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}
