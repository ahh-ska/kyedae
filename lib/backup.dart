import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_database.dart';
import 'device.dart';

/// A parsed backup file.
typedef Snapshot = ({String code, List<CardProgressData> cards});

/// Review history as a JSON file in Downloads.
abstract final class Backup {
  static String _key(String code) => 'backup_saved_$code';

  static Future<DateTime?> savedAt(String code) async {
    final prefs = await SharedPreferences.getInstance();
    return DateTime.tryParse(prefs.getString(_key(code)) ?? '');
  }

  /// Returns the file name, or null if the person cancelled.
  static Future<String?> export(AppDatabase db, String code) async {
    final rows = await (db.select(db.cardProgress)
          ..where((t) => t.langCode.equals(code)))
        .get();
    final now = DateTime.now();
    String two(int n) => '$n'.padLeft(2, '0');
    final name = 'kyedae-$code-${now.year}-${two(now.month)}-${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}.json';
    final saved = await Device.saveToDownloads(
        name,
        jsonEncode({
          'app': 'kyedae',
          'format': 1,
          'language': code,
          'savedAt': now.toIso8601String(),
          'cards': [for (final r in rows) r.toJson()],
        }));
    if (saved == null) return null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(code), now.toIso8601String());
    return name;
  }

  /// Throws [FormatException] if the text is not a Kyedae backup.
  static Snapshot parse(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      if (json['app'] != 'kyedae' || json['format'] != 1) {
        throw const FormatException();
      }
      final code = json['language'] as String;
      final cards = [
        for (final r in json['cards'] as List)
          CardProgressData.fromJson(r as Map<String, dynamic>)
      ];
      if (cards.any((r) => r.langCode != code)) throw const FormatException();
      return (code: code, cards: cards);
    } catch (_) {
      throw const FormatException('That file is not a Kyedae backup.');
    }
  }

  /// Replaces this language's progress with the snapshot.
  static Future<void> restore(AppDatabase db, Snapshot snapshot) =>
      db.transaction(() async {
        await (db.delete(db.cardProgress)
              ..where((t) => t.langCode.equals(snapshot.code)))
            .go();
        for (final r in snapshot.cards) {
          await db.into(db.cardProgress).insert(r);
        }
      });
}
