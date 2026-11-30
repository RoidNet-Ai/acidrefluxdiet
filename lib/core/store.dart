import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

/// One log entry: foods or drinks (ids from the food list and/or free text)
/// and the worst symptom afterwards (0 none, 1 mild, 2 moderate, 3 severe).
class LogEntry {
  LogEntry(this.date, this.foods, this.free, this.severity);
  final DateTime date;
  final List<String> foods;
  final String free;
  final int severity;

  Map<String, dynamic> toJson() =>
      {'d': date.millisecondsSinceEpoch, 'f': foods, 't': free, 's': severity};
  static LogEntry fromJson(Map<String, dynamic> m) => LogEntry(
      DateTime.fromMillisecondsSinceEpoch(m['d'] as int),
      (m['f'] as List).cast<String>(),
      m['t'] as String,
      m['s'] as int);
}

class LogStore {
  LogStore._();
  static const _key = 'rf_log';
  static const freeLimit = 14;

  /// Null when nothing was chosen or typed, or severity is out of range.
  static LogEntry? build(List<String> foods, String free, int severity, DateTime now) {
    final t = free.trim();
    if ((foods.isEmpty && t.isEmpty) || severity < 0 || severity > 3) return null;
    return LogEntry(now, List.of(foods), t.length > 80 ? t.substring(0, 80) : t, severity);
  }

  /// Newest first.
  static Future<List<LogEntry>> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return [];
    final l = [for (final m in jsonDecode(raw) as List) LogEntry.fromJson(m as Map<String, dynamic>)];
    l.sort((a, b) => b.date.compareTo(a.date));
    return l;
  }

  static Future<void> _save(List<LogEntry> l) async => (await SharedPreferences.getInstance())
      .setString(_key, jsonEncode([for (final e in l) e.toJson()]));

  static Future<void> add(LogEntry e) async => _save([e, ...await load()]);

  static Future<void> removeAt(int i) async {
    final l = await load();
    if (i >= 0 && i < l.length) l.removeAt(i);
    await _save(l);
  }

  static Future<void> clear() async => (await SharedPreferences.getInstance()).remove(_key);

  static List<LogEntry> visible(List<LogEntry> all, bool pro) =>
      pro ? all : all.take(freeLimit).toList();
}

class Stat {
  Stat(this.key, this.total, this.withSymptoms);
  final String key;
  final int total, withSymptoms;
  double get rate => total == 0 ? 0 : withSymptoms / total;
}

/// Counts from the user's own log. Items with fewer than [minEntries] are left out.
class Patterns {
  Patterns._();
  static const minEntries = 3;

  static List<Stat> _rank(Map<String, List<int>> m) {
    final l = [
      for (final e in m.entries)
        if (e.value[0] >= minEntries) Stat(e.key, e.value[0], e.value[1])
    ];
    l.sort((a, b) {
      final c = b.rate.compareTo(a.rate);
      return c != 0 ? c : b.total.compareTo(a.total);
    });
    return l;
  }

  static List<Stat> byFood(List<LogEntry> log) {
    final m = <String, List<int>>{};
    for (final e in log) {
      for (final f in e.foods.toSet()) {
        final v = m.putIfAbsent(f, () => [0, 0]);
        v[0]++;
        if (e.severity > 0) v[1]++;
      }
    }
    return _rank(m);
  }

  static List<Stat> byCat(List<LogEntry> log, List<Food> foods) {
    final cat = {for (final f in foods) f.id: f.cats};
    final m = <String, List<int>>{};
    for (final e in log) {
      final cs = <String>{for (final f in e.foods) ...?cat[f]};
      for (final c in cs) {
        final v = m.putIfAbsent(c, () => [0, 0]);
        v[0]++;
        if (e.severity > 0) v[1]++;
      }
    }
    return _rank(m);
  }
}

/// Meal timing from the NIDDK 3-hour guidance. Times are minutes after midnight.
class Timing {
  Timing._();
  static const gapMinutes = 180;

  /// Earliest lie-down time; [nextDay] is true when it passes midnight.
  static (int minutes, bool nextDay) earliestLieDown(int lastMeal) =>
      ((lastMeal + gapMinutes) % 1440, lastMeal + gapMinutes >= 1440);

  /// Latest time to finish the last meal; [prevDay] is true when it is before midnight of the same day.
  static (int minutes, bool prevDay) latestLastMeal(int bedtime) =>
      ((bedtime - gapMinutes) % 1440, bedtime - gapMinutes < 0);
}
