import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Review history: active days for the streak, and words reviewed per day.
abstract final class Streak {
  static const _daysKey = 'review_days';
  static const _wordsKey = 'review_words';

  static String day(DateTime d) => '${d.year}-${d.month}-${d.day}';

  static DateTime daysAgo(int n) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - n);
  }

  static Future<void> recordToday(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final today = day(DateTime.now());
    final days = prefs.getStringList(_daysKey) ?? [];
    if (!days.contains(today)) {
      await prefs.setStringList(_daysKey, [...days, today]);
    }
    final log = _decode(prefs.getString(_wordsKey));
    log[today] = {...?log[today], uid};
    // Kept for every day, so a deleted language can be taken out again.
    await _saveWords(prefs, log);
  }

  static Future<void> _saveWords(
          SharedPreferences prefs, Map<String, Set<String>> log) =>
      prefs.setString(_wordsKey,
          jsonEncode({for (final e in log.entries) e.key: e.value.toList()}));

  /// Drops activity for words that no longer have progress, such as those of
  /// a deleted language, and any day left with nothing.
  static Future<void> keepOnly(Set<String> studied) async {
    final prefs = await SharedPreferences.getInstance();
    if (studied.isEmpty) {
      await prefs.remove(_daysKey);
      await prefs.remove(_wordsKey);
      return;
    }
    final log = _decode(prefs.getString(_wordsKey));
    final emptied = <String>{};
    for (final e in log.entries) {
      e.value.removeWhere((uid) => !studied.contains(uid));
      if (e.value.isEmpty) emptied.add(e.key);
    }
    log.removeWhere((d, _) => emptied.contains(d));
    await _saveWords(prefs, log);
    final days = prefs.getStringList(_daysKey) ?? [];
    await prefs.setStringList(
        _daysKey, [for (final d in days) if (!emptied.contains(d)) d]);
  }

  static Map<String, Set<String>> _decode(String? json) => json == null
      ? {}
      : {
          for (final e in (jsonDecode(json) as Map<String, dynamic>).entries)
            e.key: {...(e.value as List).cast<String>()}
        };

  static Future<Map<String, Set<String>>> words() async {
    final prefs = await SharedPreferences.getInstance();
    return _decode(prefs.getString(_wordsKey));
  }

  static Future<Set<String>> activeDays() async {
    final prefs = await SharedPreferences.getInstance();
    return {...?prefs.getStringList(_daysKey)};
  }

  /// Consecutive days ending today, or yesterday if today is still open.
  static Future<int> current() async {
    final days = await activeDays();
    var back = days.contains(day(daysAgo(0))) ? 0 : 1;
    var count = 0;
    while (days.contains(day(daysAgo(back)))) {
      count++;
      back++;
    }
    return count;
  }

  static Future<int> best() async {
    // UTC, so that clock changes never break a run.
    final dates = [
      for (final d in await activeDays())
        () {
          final p = d.split('-').map(int.parse).toList();
          return DateTime.utc(p[0], p[1], p[2]);
        }()
    ]..sort();
    var best = 0, run = 0;
    for (var i = 0; i < dates.length; i++) {
      run = i > 0 && dates[i].difference(dates[i - 1]).inDays == 1 ? run + 1 : 1;
      if (run > best) best = run;
    }
    return best;
  }
}
