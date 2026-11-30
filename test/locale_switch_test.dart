import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:acidrefluxdiet/core/data.dart';
import 'package:acidrefluxdiet/app.dart';
import 'package:acidrefluxdiet/l10n/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('language switch relocalizes the app', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() async { await Data.foods(); await Data.sections(); });
    await t.pumpWidget(const AcidRefluxDietApp());
    await t.pumpAndSettle();
    expect(S.lang, 'en');
    await t.tap(find.byIcon(Icons.settings));
    await t.pumpAndSettle();
    await t.tap(find.text(S.t('language')));
    await t.pumpAndSettle();
    expect(S.lang, 'ar');
    await t.tap(find.byIcon(Icons.restaurant));
    await t.pumpAndSettle();
    expect(find.text('الأطعمة والمشروبات'), findsWidgets);
  });
}
