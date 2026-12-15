import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import '../core/furigana_text.dart';
import '../models/content_models.dart';

class AudioService {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();

  bool _ttsInitialized = false;
  bool _isPlayingDialogueTts = false;

  Map<String, String>? _femaleVoice;
  Map<String, String>? _maleVoice;

  AudioPlayer get player => _player;
  bool get isPlayingDialogueTts => _isPlayingDialogueTts;

  Future<void> _initTts() async {
    if (_ttsInitialized) return;
    await _tts.setLanguage('ja-JP');
    await _tts.awaitSpeakCompletion(true);

    try {
      final rawVoices = await _tts.getVoices;
      if (rawVoices is List) {
        final jaVoices = <Map<String, String>>[];
        for (final v in rawVoices) {
          if (v is Map) {
            final name = (v['name'] ?? '').toString();
            final locale = (v['locale'] ?? '').toString();
            if (locale.toLowerCase().startsWith('ja')) {
              jaVoices.add({'name': name, 'locale': locale});
            }
          }
        }

        for (final v in jaVoices) {
          final n = (v['name'] ?? '').toLowerCase();
          if (_femaleVoice == null &&
              (n.contains('female') ||
                  n.contains('kyoko') ||
                  n.contains('nanami') ||
                  n.contains('haruka') ||
                  n.contains('sayaka') ||
                  n.contains('jpa') ||
                  n.contains('jpb'))) {
            _femaleVoice = v;
          }
          if (_maleVoice == null &&
              (n.contains('male') ||
                  n.contains('otoya') ||
                  n.contains('keita') ||
                  n.contains('ichiro') ||
                  n.contains('jpc') ||
                  n.contains('jpe'))) {
            _maleVoice = v;
          }
        }
      }
    } catch (e) {
      debugPrint('Voice discovery skipped: $e');
    }

    _ttsInitialized = true;
  }

  Future<void> _applyVoiceGender(String voiceGender) async {
    final g = voiceGender.toLowerCase();
    if (g == 'female') {
      if (_femaleVoice != null) {
        await _tts.setVoice(_femaleVoice!);
      }
      await _tts.setPitch(1.12);
    } else if (g == 'male') {
      if (_maleVoice != null) {
        await _tts.setVoice(_maleVoice!);
      }
      await _tts.setPitch(0.80);
    } else {
      await _tts.setPitch(1.0);
    }
  }

  Future<void> speakJapanese(
    String text, {
    bool slow = false,
    String voiceGender = 'neutral',
  }) async {
    await stopAll();
    await _initTts();
    await _applyVoiceGender(voiceGender);
    await _tts.setSpeechRate(slow ? 0.35 : 0.48);
    final clean = FuriganaText.stripFurigana(text);
    await _tts.speak(clean);
  }

  Future<bool> playListeningAudio({
    File? cachedFile,
    String? remoteUrl,
    double speed = 1.0,
  }) async {
    await stopAll();
    try {
      if (cachedFile != null && await cachedFile.exists()) {
        await _player.setFilePath(cachedFile.path);
      } else if (remoteUrl != null && remoteUrl.isNotEmpty) {
        await _player.setUrl(remoteUrl);
      } else {
        return false;
      }
      await _player.setSpeed(speed);
      await _player.play();
      return true;
    } catch (e) {
      debugPrint('Audio fallback to TTS: $e');
      return false;
    }
  }

  Future<void> speakDialogueScript(
    List<DialogueTurn> turns, {
    bool slow = false,
    VoidCallback? onDone,
  }) async {
    await stopAll();
    await _initTts();
    _isPlayingDialogueTts = true;
    await _tts.setSpeechRate(slow ? 0.36 : 0.48);

    for (final turn in turns) {
      if (!_isPlayingDialogueTts) break;
      await _applyVoiceGender(turn.voiceGender);
      final clean = FuriganaText.stripFurigana(turn.jp);
      await _tts.speak(clean);
    }

    _isPlayingDialogueTts = false;
    onDone?.call();
  }

  Future<void> stopAll() async {
    _isPlayingDialogueTts = false;
    await _tts.stop();
    if (_player.playing) {
      await _player.stop();
    }
  }

  void dispose() {
    _tts.stop();
    _player.dispose();
  }
}
