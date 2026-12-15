import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/furigana_text.dart';
import '../models/content_models.dart';
import '../widgets/common_widgets.dart';
import 'kanji_kana_screen.dart';
import 'lesson_detail_screen.dart';
import 'practice_deck_screen.dart';

class _MtFujiWatermarkPainter extends CustomPainter {
  final Color color;
  const _MtFujiWatermarkPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final mountain = Path()
      ..moveTo(w * 0.08, h * 0.90)
      ..cubicTo(w * 0.28, h * 0.80, w * 0.38, h * 0.45, w * 0.46, h * 0.22)
      ..lineTo(w * 0.56, h * 0.22)
      ..cubicTo(w * 0.64, h * 0.45, w * 0.74, h * 0.80, w * 0.94, h * 0.90);
    canvas.drawPath(mountain, stroke);

    canvas.drawCircle(
      Offset(w * 0.76, h * 0.28),
      w * 0.07,
      Paint()..color = color.withValues(alpha: 0.09),
    );
  }

  @override
  bool shouldRepaint(covariant _MtFujiWatermarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class HomeShell extends StatefulWidget {
  final AppState appState;
  const HomeShell({super.key, required this.appState});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _groupIdx = 0;

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final p = appState.themeStyle.palette;
    final updateMsg = appState.consumeUpdateBanner();
    final pendingAppUpdate = appState.consumePendingAppUpdate();
    if (updateMsg != null || pendingAppUpdate != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        if (updateMsg != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: p.accent,
              content: Text(updateMsg),
            ),
          );
        }
        if (pendingAppUpdate != null) {
          showAppUpdateDialog(context, appState, pendingAppUpdate);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.bg,
        foregroundColor: p.text,
        elevation: 0,
        title: Text(
          'Akariz Nihongo',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: p.accentText,
          ),
        ),
        actions: [
          PopupMenuButton<StudyLevel>(
            initialValue: appState.level,
            onSelected: (lvl) {
              setState(() => _groupIdx = 0);
              appState.setLevel(lvl);
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: p.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    appState.level.shortLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: p.accentText,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, size: 18),
                ],
              ),
            ),
            itemBuilder: (_) => StudyLevel.values
                .map(
                  (lvl) => PopupMenuItem(
                    value: lvl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lvl.shortLabel,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          lvl.subtitle,
                          style: TextStyle(
                            fontSize: 11,
                            color: p.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          IconButton(
            onPressed: () => showDisplaySyncSheet(context, appState),
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Theme, Display & Sync',
          ),
        ],
      ),
      body: IndexedStack(
        index: appState.activeNavIndex,
        children: [
          _buildStudyPath(context),
          PracticeDeckScreen(appState: appState),
          KanjiKanaScreen(appState: appState),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: p.surface,
        selectedIndex: appState.activeNavIndex,
        onDestinationSelected: appState.setNavIndex,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Lessons',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style_rounded),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.translate_outlined),
            selectedIcon: Icon(Icons.translate_rounded),
            label: 'Kanji',
          ),
        ],
      ),
    );
  }

  Widget _buildStudyPath(BuildContext context) {
    final appState = widget.appState;
    final p = appState.themeStyle.palette;
    final chapters = appState.levelSyllabus;
    if (chapters.isEmpty) {
      return const Center(child: Text('No lessons found for this level.'));
    }

    final doneCount = chapters
        .where((c) => appState.completedLessons.contains(c.lessonId))
        .length;
    final progress = doneCount / chapters.length;
    final nextStub = chapters.firstWhere(
      (c) => !appState.completedLessons.contains(c.lessonId),
      orElse: () => chapters.first,
    );

    final groups = <List<LessonIndexItem>>[];
    for (int i = 0; i < chapters.length; i += 5) {
      groups.add(
        chapters.sublist(i, i + 5 > chapters.length ? chapters.length : i + 5),
      );
    }
    final safeIdx = _groupIdx < groups.length ? _groupIdx : 0;
    final visibleChapters = groups[safeIdx];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  LessonDetailScreen(appState: appState, stub: nextStub),
            ),
          ),
          borderRadius: BorderRadius.circular(22),
          child: Card(
            margin: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Positioned(
                    right: -8,
                    bottom: 0,
                    child: CustomPaint(
                      size: const Size(160, 88),
                      painter: _MtFujiWatermarkPainter(p.accentText),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Continue Study • ${nextStub.themeTag}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: p.accentText,
                              ),
                            ),
                            Text(
                              '${(progress * 100).round()}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        FuriganaText(
                          nextStub.titleJp,
                          showFurigana: appState.showFurigana,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: p.text,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          appState.langMode.showMm
                              ? nextStub.titleMm
                              : nextStub.titleEn,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5, color: p.textMuted),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: progress < 0.04 ? 0.04 : progress,
                            minHeight: 5,
                            backgroundColor: p.surfaceAlt,
                            color: p.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Lessons',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
            ),
            Text(
              '$doneCount / ${chapters.length} Completed',
              style: TextStyle(fontSize: 12, color: p.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: List.generate(groups.length, (i) {
                final grp = groups[i];
                final label = grp.first.order == grp.last.order
                    ? '${grp.first.order}'
                    : '${grp.first.order}-${grp.last.order}';
                final active = i == safeIdx;
                return GestureDetector(
                  onTap: () => setState(() => _groupIdx = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: active ? p.surface : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active ? p.accentText : p.textMuted,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: List.generate(visibleChapters.length, (idx) {
              final stub = visibleChapters[idx];
              final done = appState.completedLessons.contains(stub.lessonId);
              final sub = appState.langMode.showMm
                  ? stub.titleMm
                  : (appState.langMode.showEn ? stub.titleEn : '');

              return Column(
                children: [
                  if (idx > 0) Divider(height: 1, color: p.border),
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            LessonDetailScreen(appState: appState, stub: stub),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 30,
                            child: Text(
                              stub.order.toString().padLeft(2, '0'),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: p.accentText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FuriganaText(
                                  stub.titleJp,
                                  showFurigana: appState.showFurigana,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: p.text,
                                  ),
                                ),
                                if (sub.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    sub,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: p.textMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (done)
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 20,
                              color: Color(0xFF15803D),
                            )
                          else
                            Icon(
                              Icons.chevron_right_rounded,
                              color: p.textMuted,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}
