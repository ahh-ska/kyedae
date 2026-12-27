import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

/// Represents a single entry in manifest.json.
class PackInfo {
  final String code;
  final int version;
  final String url;
  final String sha256;
  final int? sizeBytes;

  const PackInfo({
    required this.code,
    required this.version,
    required this.url,
    required this.sha256,
    this.sizeBytes,
  });

  factory PackInfo.fromJson(String code, Map<String, dynamic> json) {
    return PackInfo(
      code: code,
      version: (json['version'] as num?)?.toInt() ?? 1,
      url: json['url'] as String,
      sha256: (json['sha256'] as String).toLowerCase(),
      sizeBytes: (json['size_bytes'] as num?)?.toInt(),
    );
  }
}

class PackManager {
  /// Raw GitHub URL pointing to manifest.json in your kyedae-packs repo.
  static const String manifestUrl =
      'https://raw.githubusercontent.com/kyedaeapp/kyedae-packs/main/manifest.json';

  final AppDatabase db;
  final Dio _dio;

  PackManager(this.db, {Dio? dio}) : _dio = dio ?? Dio();

  /// Fetches manifest.json and returns available language packs keyed by code.
Future<Map<String, PackInfo>> fetchManifest() async {
  final response = await _dio
      .get<String>(manifestUrl)
      .timeout(const Duration(seconds: 15));
  final raw = response.data;
  if (raw == null || raw.isEmpty) {
    throw Exception('manifest.json was empty.');
  }

  final dynamic decoded = jsonDecode(raw);
  final dynamic packsRaw = decoded is Map<String, dynamic>
      ? (decoded['packs'] ?? decoded)
      : decoded;

  final result = <String, PackInfo>{};

  if (packsRaw is List) {
    for (final item in packsRaw) {
      if (item is Map<String, dynamic>) {
        final code = item['code'];
        if (code is String) {
          result[code] = PackInfo.fromJson(code, item);
        }
      }
    }
  } else if (packsRaw is Map<String, dynamic>) {
    packsRaw.forEach((code, value) {
      if (value is Map<String, dynamic>) {
        result[code] = PackInfo.fromJson(code, value);
      }
    });
  } else {
    throw Exception('Unexpected manifest format.');
  }

  return result;
}

  /// How many installed packs have a newer version in [manifest].
  Future<int> updateCount(Map<String, PackInfo> manifest) async {
    final installed = await db.getInstalledPacks();
    return installed
        .where((i) => (manifest[i.code]?.version ?? 0) > i.version)
        .length;
  }

  /// Downloads, verifies SHA-256, unzips in an Isolate, and imports into Drift.
  Future<void> installPack(
    PackInfo pack, {
    void Function(double progress)? onProgress,
    void Function(String status)? onStatus,
    CancelToken? cancelToken,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final tempDir = await getTemporaryDirectory();
    final zipPath = p.join(tempDir.path, '${pack.code}-v${pack.version}.zip');
    final extractDir = p.join(docsDir.path, 'packs', pack.code);

    // 1. Download .zip with progress
    onStatus?.call('Downloading ${pack.code} pack...');
    await _dio.download(
      pack.url,
      zipPath,
      cancelToken: cancelToken,
      onReceiveProgress: (received, total) {
        if (total > 0) {
          onProgress?.call(received / total);
        }
      },
    );

    // 2. Verify SHA-256 checksum
    onStatus?.call('Verifying checksum...');
    final zipFile = File(zipPath);
    final digest = await sha256.bind(zipFile.openRead()).first;
    final actualHash = digest.toString().toLowerCase();

    if (actualHash != pack.sha256) {
      await zipFile.delete();
      throw Exception(
        'SHA-256 mismatch for ${pack.code}. '
        'Expected ${pack.sha256}, got $actualHash.',
      );
    }

    // 3. Unzip inside a background Isolate so the UI stays smooth
    onStatus?.call('Extracting audio & vocabulary...');
    await _extractZipInIsolate(zipPath, extractDir);

    // Clean up temporary .zip
    await zipFile.delete();

    // 4. Parse <lang>.json and bulk-insert into Drift
    onStatus?.call('Importing words into database...');
    final jsonFile = File(p.join(extractDir, '${pack.code}.json'));
    if (!await jsonFile.exists()) {
      throw Exception('Missing ${pack.code}.json inside extracted pack.');
    }

    final rawJson = await jsonFile.readAsString();
    final List<dynamic> list = jsonDecode(rawJson) as List<dynamic>;

    final entries = list.map((item) {
      final m = item as Map<String, dynamic>;
      final wordId = (m['id'] as num).toInt();
      return VocabEntriesCompanion.insert(
        uid: '${pack.code}_$wordId',
        langCode: pack.code,
        wordId: wordId,
        tier: (m['tier'] as num).toInt(),
        lesson: (m['lesson'] as num).toInt(),
        word: m['word'] as String,
        meaning: m['meaning'] as String,
        reading: Value(m['reading'] as String?),
        kana: Value(m['kana'] as String?),
        example: m['example'] as String,
        exampleReading: Value(m['example_reading'] as String?),
        exampleEn: m['example_en'] as String,
      );
    }).toList();

    await db.insertPackWords(entries);
    await db.upsertPack(
      code: pack.code,
      version: pack.version,
      sha256: pack.sha256,
    );

    onStatus?.call('Installed ${pack.code} (${entries.length} words).');
  }

  /// Runs the zip extraction in an isolate without capturing
  /// installPack's callbacks/UI context.
  static Future<void> _extractZipInIsolate(
    String zipPath,
    String extractDir,
  ) {
    return Isolate.run(() => _extractZip(zipPath, extractDir));
  }
  
  /// Removes a pack's words, files and review progress.
  Future<void> uninstallPack(String code) async {
    await db.transaction(() async {
      await (db.delete(db.cardProgress)..where((t) => t.langCode.equals(code)))
          .go();
      await (db.delete(db.vocabEntries)..where((t) => t.langCode.equals(code)))
          .go();
      await (db.delete(db.installedPacks)..where((t) => t.code.equals(code)))
          .go();
    });
    final docsDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docsDir.path, 'packs', code));
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  /// Disk space used by an installed pack.
  Future<int> installedBytes(String code) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docsDir.path, 'packs', code));
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final f in dir.list(recursive: true)) {
      if (f is File) total += await f.length();
    }
    return total;
  }

  /// Returns the local path to an extracted word's .opus audio file.
  Future<String> getAudioPath(String langCode, int wordId) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final fileName = '${wordId.toString().padLeft(4, '0')}.opus';
    return p.join(docsDir.path, 'packs', langCode, 'audio', fileName);
  }
}

/// Top-level helper run inside Isolate.run()
void _extractZip(String zipPath, String outDirPath) {
  final outDir = Directory(outDirPath);
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }

  final bytes = File(zipPath).readAsBytesSync();
  final archive = ZipDecoder().decodeBytes(bytes);

  for (final file in archive) {
    final targetPath = p.join(outDirPath, file.name);
    if (file.isFile) {
      final outFile = File(targetPath);
      outFile.parent.createSync(recursive: true);
      outFile.writeAsBytesSync(file.content as List<int>);
    } else {
      Directory(targetPath).createSync(recursive: true);
    }
  }
}