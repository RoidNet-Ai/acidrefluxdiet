import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../l10n/strings.dart';

/// The seven groups NIDDK names as commonly linked to GERD symptoms.
const kCats = ['acidic', 'alcohol', 'chocolate', 'caffeine', 'highfat', 'mint', 'spicy'];

class Food {
  Food(Map<String, dynamic> m)
      : id = m['id'] as String,
        en = m['en'] as String,
        ar = m['ar'] as String,
        cats = (m['cats'] as List).cast<String>();
  final String id, en, ar;
  final List<String> cats;
  String get name => S.lang == 'ar' ? ar : en;
}

class Section {
  Section(Map<String, dynamic> m)
      : id = m['id'] as String,
        src = m['src'] as String,
        _title = (m['title'] as Map).cast<String, String>(),
        _body = (m['body'] as Map).cast<String, String>();
  final String id, src;
  final Map<String, String> _title, _body;
  String get title => _title[S.lang] ?? _title['en']!;
  String get body => _body[S.lang] ?? _body['en']!;
  Map<String, String> get titles => _title;
  Map<String, String> get bodies => _body;
}

class Data {
  Data._();

  static List<Food> parseFoods(String raw) =>
      [for (final m in jsonDecode(raw) as List) Food(m as Map<String, dynamic>)];
  static List<Section> parseSections(String raw) =>
      [for (final m in jsonDecode(raw) as List) Section(m as Map<String, dynamic>)];

  static List<Food>? _f;
  static List<Section>? _s;
  static Future<List<Food>> foods() async =>
      _f ??= parseFoods(await rootBundle.loadString('assets/reflux/foods.json'));
  static Future<List<Section>> sections() async =>
      _s ??= parseSections(await rootBundle.loadString('assets/reflux/guide.json'));

  static String fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static String fmtTime(int minutes) {
    final m = minutes % 1440;
    return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
  }
}
