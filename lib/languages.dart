import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pack_manager.dart';

/// Language names. The built-in list works offline; new languages added to
/// manifest.json are picked up and cached without an app update.
abstract final class Languages {
  static const _key = 'language_names';
  static final Map<String, String> _names = {
    'de': 'German', 'nl': 'Dutch', 'es': 'Spanish', 'ru': 'Russian',
    'fr': 'French', 'it': 'Italian', 'sv': 'Swedish', 'ko': 'Korean',
    'zh': 'Chinese', 'ja': 'Japanese',
  };

  static String name(String code) => _names[code] ?? code.toUpperCase();

  static Future<void> loadCached() async {
    final prefs = await SharedPreferences.getInstance();
    _merge(prefs.getString(_key));
  }

  /// Safe to call offline: failures keep the cached names.
  static Future<void> refresh() async {
    try {
      final res = await Dio().get<String>(PackManager.manifestUrl);
      final packs = (jsonDecode(res.data!) as Map)['packs'] as List;
      final fresh = jsonEncode({
        for (final p in packs)
          if (p['name'] != null) p['code']: p['name'],
      });
      _merge(fresh);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, fresh);
    } catch (_) {}
  }

  static void _merge(String? json) {
    if (json == null) return;
    _names.addAll(Map<String, String>.from(jsonDecode(json) as Map));
  }
}
