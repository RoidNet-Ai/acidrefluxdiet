// Store screenshot frames, six screens in English and Arabic. Each frame is
// written twice: the 1290x2796 PNG that goes to the store, into
// build/store_shots/<lang>/<n>.png, and a golden in test/goldens/<lang>/<n>.png
// that flutter test compares on every run, so a frame that rots fails.
// The golden is captured at logical size, so it guards the layout rather than
// the store resolution. To re-record deliberately: flutter test
// --update-goldens, then open every frame before committing it.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:acidrefluxdiet/app.dart';
import 'package:acidrefluxdiet/core/data.dart';
import 'package:acidrefluxdiet/l10n/strings.dart';

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(p).readAsBytesSync())),
    );
  }
  await loader.load();
}

void main() {
  testWidgets(
    'store screenshots',
    (tester) async {
      // Fonts are bundled in test/fonts so this runs on any machine. DejaVu
      // stands in for Roboto, which the test engine does not ship; its metrics
      // differ from the device font, so these frames are not pixel-identical to
      // what a phone draws.
      await _font('MaterialIcons', [
        'test/fonts/MaterialIcons-Regular.otf',
      ]);
      await _font('Roboto', [
        'test/fonts/DejaVuSans.ttf',
        'test/fonts/DejaVuSans-Bold.ttf',
      ]);

      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      // Fixed, not DateTime.now(): the log dates are baked into the frames, so a
      // moving clock would fail the goldens every midnight.
      final now = DateTime(2026, 12, 20, 12).millisecondsSinceEpoch;
      final rows = jsonDecode('[[0, ["coffee", "fries"], "", 2], [0, ["pep_tea"], "", 0], [1, ["orange_juice", "coffee"], "", 1], [1, ["tomato_sauce"], "", 2], [2, ["dark_choc"], "", 2], [2, ["coffee"], "", 1], [3, ["fries", "burger"], "", 3], [3, ["pep_tea"], "", 0], [4, ["coffee"], "", 1], [4, ["tomato_sauce", "pizza"], "", 2], [5, ["dark_choc"], "", 1], [5, ["fries"], "", 2], [6, ["pep_tea"], "", 0], [6, ["orange"], "", 0], [7, ["coffee"], "", 0], [8, ["dark_choc"], "", 0], [8, ["fries"], "", 1], [9, ["tomato_sauce"], "", 0], [9, ["orange"], "", 1], [10, ["orange_juice"], "", 0]]') as List;
      final log = [
        for (final r in rows)
          {'d': now - (r[0] as int) * 86400000 - (r[0] as int) * 1000, 'f': r[1], 't': r[2], 's': r[3]}
      ];
      SharedPreferences.setMockInitialValues({
        'rf_log': jsonEncode(log),
        'is_premium': true,
      });

      await tester.runAsync(() async {
        await Data.foods();
        await Data.sections();
      });
      final key = GlobalKey();
      await tester.pumpWidget(
          RepaintBoundary(key: key, child: const AcidRefluxDietApp()));

      Future<void> settle([int pumps = 6]) async {
        for (var i = 0; i < pumps; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      var n = 0;
      var lang = 'en';
      Future<void> shoot() async {
        n++;
        await settle();
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 3);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('build/store_shots/$lang/$n.png')
            ..createSync(recursive: true);
          file.writeAsBytesSync(bytes!.buffer.asUint8List());
        });
        await expectLater(
          find.byKey(key),
          matchesGoldenFile('goldens/$lang/$n.png'),
        );
      }

      Future<void> tour() async {
        await tester.tap(find.byIcon(Icons.restaurant));
        await shoot(); // 1 foods
        await tester.tap(find.byKey(const Key('cat_caffeine')));
        await shoot(); // 2 filtered
        await tester.tap(find.byIcon(Icons.edit_note));
        await shoot(); // 3 log
        await tester.tap(find.byIcon(Icons.insights));
        await shoot(); // 4 patterns
        await tester.tap(find.byIcon(Icons.bedtime));
        await shoot(); // 5 timing
        await tester.tap(find.byIcon(Icons.settings));
        await settle(2);
        await tester.tap(find.byKey(const Key('open_guide')));
        await shoot(); // 6 guide
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await settle(2);
      }

      await tour();
      await tester.tap(find.text(S.t('language')));
      await settle(2);
      expect(S.lang, 'ar');
      lang = 'ar';
      n = 0;
      await tour();
    },
  );
}
