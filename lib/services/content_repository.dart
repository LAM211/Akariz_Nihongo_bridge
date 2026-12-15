import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_config.dart';
import '../models/content_models.dart';

class LoadedDataset {
  final MetaInfo meta;
  final List<LessonItem> lessons;
  final List<VocabItem> vocab;
  final List<KanjiItem> kanji;
  final List<GrammarItem> grammar;
  final List<TeacherTipItem> tips;
  final ReferenceData references;

  const LoadedDataset({
    required this.meta,
    required this.lessons,
    required this.vocab,
    required this.kanji,
    required this.grammar,
    required this.tips,
    required this.references,
  });
}

class SyncResult {
  final bool success;
  final bool updated;
  final String version;
  final String message;

  const SyncResult({
    required this.success,
    required this.updated,
    required this.version,
    required this.message,
  });
}

class ContentRepository {
  static const String _prefFileVersionsKey = 'cached_file_versions_v2';

  static const String remoteBaseUrl = AppConfig.contentBaseUrl;

  Future<Directory> _getCacheDataDir() async {
    final docDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${docDir.path}/akariz_cache/data');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> _getCacheMediaDir() async {
    final docDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${docDir.path}/akariz_cache/media');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Map<String, dynamic>?> _tryReadAssetJson(String relPath) async {
    try {
      final raw = await rootBundle.loadString('assets/data/$relPath');
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _tryReadCachedJson(String relPath) async {
    try {
      final cacheDir = await _getCacheDataDir();
      final cachedFile = File('${cacheDir.path}/$relPath');
      if (await cachedFile.exists()) {
        final raw = await cachedFile.readAsString();
        return jsonDecode(raw) as Map<String, dynamic>;
      }
    } catch (_) {
      // Ignore corrupt cache safely
    }
    return null;
  }

  Future<Map<String, dynamic>?> _readJsonHybrid(
    String relPath, {
    bool preferAsset = false,
  }) async {
    if (preferAsset) {
      return (await _tryReadAssetJson(relPath)) ??
          (await _tryReadCachedJson(relPath));
    }
    return (await _tryReadCachedJson(relPath)) ??
        (await _tryReadAssetJson(relPath));
  }

  Future<LoadedDataset> loadDataset() async {
    final assetMetaRaw = await _tryReadAssetJson('meta.json');
    final cachedMetaRaw = await _tryReadCachedJson('meta.json');
    final assetMeta =
        assetMetaRaw != null ? MetaInfo.fromJson(assetMetaRaw) : null;
    final cachedMeta =
        cachedMetaRaw != null ? MetaInfo.fromJson(cachedMetaRaw) : null;

    bool preferAsset = false;
    late final MetaInfo activeMeta;
    if (cachedMeta != null && assetMeta != null) {
      if (assetMeta.contentVersion.compareTo(cachedMeta.contentVersion) > 0) {
        preferAsset = true;
        activeMeta = assetMeta;
      } else {
        activeMeta = cachedMeta;
      }
    } else {
      activeMeta = cachedMeta ??
          assetMeta ??
          const MetaInfo(
            schemaVersion: '2.0.0',
            contentVersion: '1.0',
            files: {},
            lessonIndex: [],
          );
    }

    final lessons = <LessonItem>[];
    final vocab = <VocabItem>[];
    final kanji = <KanjiItem>[];
    final grammar = <GrammarItem>[];
    final tips = <TeacherTipItem>[];
    ReferenceData references = const ReferenceData(
      kanaPreview: [],
      curriculumTracks: [],
      studyTables: [],
    );

    for (final relPath in activeMeta.filePaths) {
      final data = await _readJsonHybrid(relPath, preferAsset: preferAsset);
      if (data == null) continue;

      if (relPath == 'references.json') {
        references = ReferenceData.fromJson(data);
      } else if (relPath.startsWith('lessons/')) {
        if (data.containsKey('lessons')) {
          for (final item in (data['lessons'] as List<dynamic>? ?? [])) {
            lessons.add(LessonItem.fromJson(Map<String, dynamic>.from(item)));
          }
        } else if (data.containsKey('lesson_id')) {
          lessons.add(LessonItem.fromJson(data));
        }
      } else if (relPath.startsWith('vocab/')) {
        for (final item in (data['vocab'] as List<dynamic>? ?? [])) {
          vocab.add(VocabItem.fromJson(Map<String, dynamic>.from(item)));
        }
      } else if (relPath.startsWith('kanji/')) {
        for (final item in (data['kanji'] as List<dynamic>? ?? [])) {
          kanji.add(KanjiItem.fromJson(Map<String, dynamic>.from(item)));
        }
      } else if (relPath.startsWith('grammar/')) {
        for (final item in (data['grammar'] as List<dynamic>? ?? [])) {
          grammar.add(GrammarItem.fromJson(Map<String, dynamic>.from(item)));
        }
      } else if (relPath.startsWith('tips/')) {
        for (final item in (data['tips'] as List<dynamic>? ?? [])) {
          tips.add(TeacherTipItem.fromJson(Map<String, dynamic>.from(item)));
        }
      } else if (relPath.startsWith('kanji_grammar/')) {
        for (final item in (data['kanji'] as List<dynamic>? ?? [])) {
          kanji.add(KanjiItem.fromJson(Map<String, dynamic>.from(item)));
        }
        for (final item in (data['grammar'] as List<dynamic>? ?? [])) {
          grammar.add(GrammarItem.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return LoadedDataset(
      meta: activeMeta,
      lessons: lessons,
      vocab: vocab,
      kanji: kanji,
      grammar: grammar,
      tips: tips,
      references: references,
    );
  }

  Future<Map<String, int>> _getLocalFileVersions(MetaInfo localMeta) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefFileVersionsKey);
    final result = Map<String, int>.from(localMeta.files);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          final ver = v is int ? v : int.tryParse('$v') ?? 0;
          if ((result[k] ?? 0) < ver) {
            result[k] = ver;
          }
        });
      } catch (_) {}
    }
    return result;
  }

  Future<SyncResult> syncFromRemote({required MetaInfo localMeta}) async {
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final metaRes = await http
          .get(Uri.parse('$remoteBaseUrl/meta.json?t=$ts'))
          .timeout(const Duration(seconds: 10));
      if (metaRes.statusCode != 200) {
        return SyncResult(
          success: false,
          updated: false,
          version: localMeta.contentVersion,
          message: 'Remote unavailable',
        );
      }

      final remoteMetaMap = jsonDecode(metaRes.body) as Map<String, dynamic>;
      final remoteMeta = MetaInfo.fromJson(remoteMetaMap);
      final localVersions = await _getLocalFileVersions(localMeta);

      final changedFiles = <String>[];
      remoteMeta.files.forEach((path, remoteVer) {
        final localVer = localVersions[path] ?? 0;
        if (remoteVer > localVer) {
          changedFiles.add(path);
        }
      });

      if (changedFiles.isEmpty &&
          remoteMeta.contentVersion == localMeta.contentVersion) {
        return SyncResult(
          success: true,
          updated: false,
          version: localMeta.contentVersion,
          message: 'Up to date',
        );
      }

      final cacheDir = await _getCacheDataDir();
      bool anyFileUpdated = false;
      for (final relPath in changedFiles) {
        try {
          final res = await http
              .get(Uri.parse('$remoteBaseUrl/$relPath?t=$ts'))
              .timeout(const Duration(seconds: 12));
          if (res.statusCode == 200) {
            // Validate JSON before saving so corrupt remote JSON never crashes app
            jsonDecode(res.body);
            final target = File('${cacheDir.path}/$relPath');
            await target.parent.create(recursive: true);
            await target.writeAsString(res.body);
            localVersions[relPath] = remoteMeta.files[relPath] ?? 1;
            anyFileUpdated = true;
          }
        } catch (_) {
          // Skip invalid file and keep existing safe version
        }
      }

      if (anyFileUpdated ||
          remoteMeta.contentVersion != localMeta.contentVersion) {
        final metaFile = File('${cacheDir.path}/meta.json');
        await metaFile.parent.create(recursive: true);
        await metaFile.writeAsString(metaRes.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          _prefFileVersionsKey,
          jsonEncode(localVersions),
        );
      }

      return SyncResult(
        success: true,
        updated: anyFileUpdated,
        version: remoteMeta.contentVersion,
        message: anyFileUpdated ? 'Updated' : 'Up to date',
      );
    } catch (_) {
      return SyncResult(
        success: false,
        updated: false,
        version: localMeta.contentVersion,
        message: 'Offline',
      );
    }
  }

  Future<File?> getCachedMediaFile(String relPath) async {
    if (relPath.isEmpty) return null;
    final mediaDir = await _getCacheMediaDir();
    final file = File('${mediaDir.path}/$relPath');
    if (await file.exists()) return file;
    return null;
  }

  Future<File?> downloadMedia(String relPath) async {
    if (relPath.isEmpty) return null;
    try {
      final res = await http
          .get(Uri.parse('$remoteBaseUrl/listening_media/$relPath'))
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return null;
      final mediaDir = await _getCacheMediaDir();
      final file = File('${mediaDir.path}/$relPath');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(res.bodyBytes);
      return file;
    } catch (_) {
      return null;
    }
  }

  Future<AppUpdateInfo?> checkAppUpdate() async {
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final res = await http
          .get(Uri.parse('$remoteBaseUrl/app_version.json?t=$ts'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final info = AppUpdateInfo.fromJson(decoded);
      if (info.isNewerThan(AppConfig.currentBuildNumber)) {
        return info;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
