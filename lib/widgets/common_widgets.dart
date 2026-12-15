import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../models/content_models.dart';

class TranslationBlock extends StatelessWidget {
  final AppState appState;
  final String en;
  final String mm;
  final bool compact;

  const TranslationBlock({
    super.key,
    required this.appState,
    required this.en,
    required this.mm,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final showEn = appState.langMode.showEn && en.isNotEmpty;
    final showMm = appState.langMode.showMm && mm.isNotEmpty;
    if (!showEn && !showMm) return const SizedBox.shrink();

    final p = appState.themeStyle.palette;
    return Padding(
      padding: EdgeInsets.only(top: compact ? 6 : 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showEn)
            Text(
              en,
              style: TextStyle(
                fontSize: 13.5,
                color: p.text,
                height: 1.4,
              ),
            ),
          if (showEn && showMm) const SizedBox(height: 4),
          if (showMm)
            Text(
              mm,
              style: TextStyle(
                fontSize: 13.5,
                color: p.textMuted,
                height: 1.55,
              ),
            ),
        ],
      ),
    );
  }
}

class TeacherNoteCard extends StatelessWidget {
  final AppState appState;
  final String title;
  final String en;
  final String mm;
  final String source;

  const TeacherNoteCard({
    super.key,
    required this.appState,
    required this.title,
    required this.en,
    required this.mm,
    required this.source,
  });

  @override
  Widget build(BuildContext context) {
    final p = appState.themeStyle.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.noteBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.noteBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 16,
                color: p.noteTitle,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: p.noteTitle,
                  ),
                ),
              ),
              if (source.isNotEmpty)
                Text(
                  source,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: p.noteTitle,
                  ),
                ),
            ],
          ),
          if (appState.langMode.showEn && en.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              en,
              style: TextStyle(
                fontSize: 12.5,
                color: p.noteBody,
                height: 1.4,
              ),
            ),
          ],
          if (appState.langMode.showMm && mm.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              mm,
              style: TextStyle(
                fontSize: 12.5,
                color: p.noteBody,
                height: 1.55,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> showAppUpdateDialog(
  BuildContext context,
  AppState appState,
  AppUpdateInfo info,
) async {
  final p = appState.themeStyle.palette;
  await showDialog<void>(
    context: context,
    barrierDismissible: !info.forceUpdate,
    builder: (dialogCtx) {
      return PopScope(
        canPop: !info.forceUpdate,
        child: AlertDialog(
          backgroundColor: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: p.border),
          ),
          title: Row(
            children: [
              Icon(Icons.system_update_rounded, color: p.accentText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'App Update အသစ်ရှိပါသည်',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'v${info.latestVersion} (Build ${info.latestBuild})',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.accentText,
                ),
              ),
              if (info.changelogMm.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  info.changelogMm,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: p.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            if (!info.forceUpdate)
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: Text(
                  'နောက်မှ',
                  style: TextStyle(color: p.textMuted),
                ),
              ),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: p.accent),
              onPressed: () async {
                final uri = Uri.tryParse(info.apkDownloadUrl);
                if (uri == null) return;
                try {
                  final ok = await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text('Download link ကို ဖွင့်၍မရပါ'),
                      ),
                    );
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text('Download link ကို ဖွင့်၍မရပါ'),
                      ),
                    );
                  }
                }
                if (!info.forceUpdate && dialogCtx.mounted) {
                  Navigator.pop(dialogCtx);
                }
              },
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Update ယူပြီး Install လုပ်ရန်'),
            ),
          ],
        ),
      );
    },
  );
}

void showDisplaySyncSheet(BuildContext context, AppState appState) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      return AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          final p = appState.themeStyle.palette;
          return Container(
            color: p.surface,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.border,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Theme, Audio & Content Sync',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: p.text,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: p.surfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: AppThemeStyle.values.map((style) {
                        final active = appState.themeStyle == style;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => appState.setThemeStyle(style),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active ? p.surface : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                style.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: active ? p.accentText : p.textMuted,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: p.surfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: DisplayLangMode.values.map((mode) {
                        final active = appState.langMode == mode;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => appState.setLangMode(mode),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active ? p.surface : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                mode.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: active ? p.accentText : p.textMuted,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: Text(
                            'Furigana Reading Aid',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: p.text,
                            ),
                          ),
                          subtitle: Text(
                            'Kanji အပေါ်တွင် အသံထွက်ပြခြင်း',
                            style: TextStyle(fontSize: 12, color: p.textMuted),
                          ),
                          value: appState.showFurigana,
                          onChanged: (_) => appState.toggleFurigana(),
                        ),
                        Divider(height: 1, color: p.border),
                        SwitchListTile(
                          title: Text(
                            'Slow Audio (0.85x)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: p.text,
                            ),
                          ),
                          subtitle: Text(
                            'အသံထွက်ကို နှေးနှေးကြည်ကြည် နားထောင်ရန်',
                            style: TextStyle(fontSize: 12, color: p.textMuted),
                          ),
                          value: appState.slowAudio,
                          onChanged: (_) => appState.toggleSlowAudio(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => appState.audio.speakJapanese(
                            'おはようございます。ヤミンです。',
                            slow: appState.slowAudio,
                            voiceGender: 'female',
                          ),
                          icon: const Icon(Icons.record_voice_over, size: 16),
                          label: const Text('♀ Female Voice'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => appState.audio.speakJapanese(
                            'おはようございます。ケンです。',
                            slow: appState.slowAudio,
                            voiceGender: 'male',
                          ),
                          icon: const Icon(Icons.record_voice_over, size: 16),
                          label: const Text('♂ Male Voice'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'App v${appState.appVersionLabel} • Content v${appState.meta?.contentVersion ?? '1.0'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: p.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: appState.isSyncing
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final res = await appState.checkForUpdates();
                              final appUpdate =
                                  appState.consumePendingAppUpdate();
                              if (!sheetCtx.mounted) return;
                              Navigator.pop(sheetCtx);
                              if (res.updated || appUpdate == null) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: p.accent,
                                    content: Text(
                                      res.updated
                                          ? 'သင်ခန်းစာအသစ်များ Update လုပ်ပြီးပါပြီ'
                                          : (res.success
                                              ? 'နောက်ဆုံးရ Update များ ရှိပြီးသားဖြစ်ပါသည်'
                                              : 'အင်တာနက်ချိတ်ဆက်မှု စစ်ဆေးပါ'),
                                    ),
                                  ),
                                );
                              }
                              if (appUpdate != null && context.mounted) {
                                showAppUpdateDialog(
                                  context,
                                  appState,
                                  appUpdate,
                                );
                              }
                            },
                      icon: appState.isSyncing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.refresh_rounded),
                      label: const Text(
                        'သင်ခန်းစာနှင့် App Update စစ်ဆေးရန်',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
