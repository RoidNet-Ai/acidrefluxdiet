import 'dart:io';

import 'package:acidrefluxdiet/app.dart';
import 'package:acidrefluxdiet/core/data.dart';
import 'package:acidrefluxdiet/core/store.dart';
import 'package:acidrefluxdiet/l10n/strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final foods = Data.parseFoods(File('assets/reflux/foods.json').readAsStringSync());
  final guide = Data.parseSections(File('assets/reflux/guide.json').readAsStringSync());

  test('45 foods, every NIDDK group covered, names in both languages', () {
    expect(foods.length, 45);
    expect({for (final f in foods) f.id}.length, 45);
    for (final c in kCats) {
      expect(foods.where((f) => f.cats.contains(c)).length, greaterThanOrEqualTo(3), reason: c);
      expect(S.has('cat_$c', 'ar'), isTrue);
    }
    for (final f in foods) {
      expect(f.en.isNotEmpty && f.ar.isNotEmpty, isTrue, reason: f.id);
      expect(f.cats.every(kCats.contains), isTrue, reason: f.id);
    }
  });

  test('guide has bilingual sections with known sources and no ad-free or cure claims', () {
    expect(guide.length, 11);
    for (final s in guide) {
      expect(S.has('src_${s.src}', 'en') && S.has('src_${s.src}', 'ar'), isTrue, reason: s.id);
      expect(s.titles['ar']!.isNotEmpty && s.bodies['ar']!.isNotEmpty, isTrue);
      final all = (s.bodies['en']! + s.titles['en']!).toLowerCase();
      expect(all.contains('cure'), isFalse);
    }
  });

  test('meal timing uses 3 hours and wraps past midnight', () {
    expect(Timing.earliestLieDown(19 * 60 + 30), (22 * 60 + 30, false));
    expect(Timing.earliestLieDown(22 * 60), (60, true));
    expect(Timing.latestLastMeal(23 * 60), (20 * 60, false));
    expect(Timing.latestLastMeal(60), (22 * 60, true));
    expect(Data.fmtTime(60), '01:00');
  });

  test('log entry validation', () {
    final now = DateTime(2026, 1, 1);
    expect(LogStore.build([], '  ', 0, now), isNull);
    expect(LogStore.build(['coffee'], '', 4, now), isNull);
    expect(LogStore.build([], 'soup', 1, now)!.free, 'soup');
    expect(LogStore.build(['coffee'], 'x' * 200, 0, now)!.free.length, 80);
  });

  test('patterns count only items with 3 or more entries', () {
    final d = DateTime(2026, 1, 1);
    final log = [
      LogEntry(d, ['coffee'], '', 2),
      LogEntry(d, ['coffee', 'fries'], '', 0),
      LogEntry(d, ['coffee'], '', 1),
      LogEntry(d, ['fries'], '', 3),
      LogEntry(d, ['pep_tea'], '', 0),
      LogEntry(d, ['pep_tea'], '', 0),
      LogEntry(d, ['pep_tea'], '', 0),
    ];
    final f = Patterns.byFood(log);
    expect(f.map((s) => s.key), ['coffee', 'pep_tea']);
    expect((f[0].total, f[0].withSymptoms), (3, 2));
    expect(f[1].rate, 0);
    final c = Patterns.byCat(log, foods);
    expect(c.map((s) => s.key), ['caffeine', 'mint']);
    expect(Patterns.byCat([], foods), isEmpty);
  });

  test('free log limit', () {
    final l = [for (var i = 0; i < 20; i++) LogEntry(DateTime(2026, 1, 1), ['coffee'], '', 0)];
    expect(LogStore.visible(l, false).length, LogStore.freeLimit);
    expect(LogStore.visible(l, true).length, 20);
  });

  testWidgets('add an entry in the log and see it in patterns', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() async {
      await Data.foods();
      await Data.sections();
    });
    await t.pumpWidget(const AcidRefluxDietApp());
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.edit_note));
    await t.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(const Key('log_add')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('log_save')));
      await t.pumpAndSettle();
      expect(find.text(S.t('errLog')), findsOneWidget);
      await t.ensureVisible(find.byKey(const Key('pick_coffee')));
      await t.tap(find.byKey(const Key('pick_coffee')));
      await t.ensureVisible(find.byKey(const Key('sev_2')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('sev_2')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('log_save')));
      await t.pumpAndSettle();
    }
    expect((await LogStore.load()).length, 3);
    await t.tap(find.byIcon(Icons.insights));
    await t.pumpAndSettle();
    expect(find.text('3/3'), findsWidgets);
    expect(find.text('Coffee'), findsOneWidget);
  });
}
