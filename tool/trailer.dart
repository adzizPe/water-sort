// flutter test tool/trailer.dart --dart-define=PREVIEW_FONT=...
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_sort/main.dart';
import 'package:water_sort/design.dart';

void main() {
  testWidgets('Pratinjau layar tanpa menyentuh progres HP', (t) async {
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    const font = String.fromEnvironment('PREVIEW_FONT');
    final key = GlobalKey();
    // This standalone widget test renders the trailer with simulated progress.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(
        {for (int i = 1; i < 30; i++) 'level${i}Stars': 3});
    final prefs = await SharedPreferences.getInstance();
    await t.runAsync(() async {
      if (font.isNotEmpty) {
        for (final family in ['Roboto', 'Ahem']) {
          await (FontLoader(family)
                ..addFont(Future.value(
                    ByteData.sublistView(File(font).readAsBytesSync()))))
              .load();
        }
      }
      await (FontLoader('MaterialIcons')
            ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
          .load();
    });
    await t.pumpWidget(RepaintBoundary(key: key, child: WaterSort(prefs)));
    await t.runAsync(() async {
      for (final s in Sheet.values) {
        await precacheImage(AssetImage(s.path), t.element(find.byType(Home)));
      }
    });
    await t.pump(const Duration(milliseconds: 300));
    Future<void> snap(String name) async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await t.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('build/trailer/$name.png');
        file.parent.createSync(recursive: true);
        file.writeAsBytesSync(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> tap(Finder f) async {
      await t.ensureVisible(f.first);
      await t.tap(f.first);
      await t.pumpAndSettle();
    }

    int frame = 0;
    final list = StringBuffer();
    Future<void> shot(int hold, {int animate = 0, String? name}) async {
      for (int i = 0; i <= animate; i++) {
        if (i > 0) await t.pump(const Duration(microseconds: 33334));
        final id = 'f${frame++}';
        await snap(id);
        if (name != null && i == animate) {
          File('build/trailer/$id.png').copySync('Play-Store/ponsel/$name.png');
        }
        for (int j = 0; j < (i == animate ? hold : 1); j++) {
          list.writeln("file '$id.png'");
        }
      }
    }

    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await tap(find.byTooltip('Mulai'));
    await tap(find.text('30'));
    await shot(40, name: '01-level-30');
    Future<void> pour(int a, int b, {String? name}) async {
      await t.tap(find.byKey(ValueKey('tube$a')));
      await t.pump();
      await shot(8, animate: 4);
      await t.tap(find.byKey(ValueKey('tube$b')));
      await t.pump();
      await shot(1, animate: 8, name: name);
      await shot(12, animate: 9);
    }

    await pour(0, 7, name: '02-tuang');
    await tap(find.byTooltip('Kembali'));
    await shot(44, name: '05-pilih-level');
    await tap(find.text('1'));
    await shot(28);
    await pour(0, 2);
    await pour(1, 0, name: '03-warna-sama');
    await pour(1, 2);
    await pour(0, 1);
    await shot(15, animate: 9, name: '04-confetti');
    await t.pumpAndSettle();
    await pour(0, 2);
    await shot(1, animate: 43);
    await t.pumpAndSettle();
    expect(find.text('LEVEL COMPLETED'), findsOneWidget);
    await shot(45, name: '06-menang');
    await tap(find.text('Pilih level'));
    await tap(find.byTooltip('Kembali'));
    await shot(55);
    File('build/trailer/list.txt').writeAsStringSync(list.toString());
  });
}
