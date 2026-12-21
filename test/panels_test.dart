import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_sort/main.dart';
import 'package:water_sort/design.dart';
import 'package:water_sort/dialogs.dart';
import 'package:water_sort/progress.dart';

void main() {
  testWidgets('Menu kecil, pengaturan, bantuan, toko, dan level terkunci',
      (t) async {
    t.view.physicalSize = const Size(320, 600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    Future<void> press(Finder f) async {
      await t.ensureVisible(f.first);
      await t.tap(f.first);
      await t.pumpAndSettle();
    }

    Future<void> close() async {
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
    }

    await t.pumpWidget(WaterSort(prefs));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await press(find.byTooltip('Mulai'));
    expect(find.byType(LevelGift), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(29));
    final gift = t.getCenter(find.byType(LevelGift));
    final lock = t.getCenter(find.byIcon(Icons.lock_rounded).last);
    expect((lock - gift).distance, greaterThan(20));
    final number = t.getCenter(find.text('30'));
    expect(gift.dx, lessThan(number.dx));
    expect(lock.dx, greaterThan(number.dx));
    expect(gift.dy, lessThan(number.dy));
    expect(t.getTopLeft(find.byType(LevelGift)).dy,
        greaterThan(t.getBottomLeft(find.text('25')).dy));
    await press(find.text('30'));
    expect(prefs.getInt('last'), isNull);
    await press(find.byTooltip('Pengaturan'));
    expect(find.text('Pratinjau hadiah Coin'), findsNothing);
    await press(find.text('Tonton Iklan  +150 Coin'));
    expect(find.text('Iklan belum tersedia.'), findsOneWidget);
    await press(find.text('Kembali'));
    expect(Progress(prefs).coins, 0);
    await press(find.text('Musik'));
    await press(find.text('Sound Effect'));
    await prefs.reload();
    final p = Progress(prefs);
    expect(p.music, false);
    expect(p.effects, false);
    await press(find.byTooltip('Bantuan'));
    expect(find.text('Cara bermain'), findsOneWidget);
    await close();
    await press(find.byTooltip('Store'));
    for (final product in products) {
      await press(find.text(product.name));
      expect(find.byType(FoamPanel), findsOneWidget);
      expect(find.text('Penukaran belum tersedia.'), findsOneWidget);
      expect(
          t
              .widget<FilledButton>(find.widgetWithText(FilledButton, 'Kirim'))
              .onPressed,
          isNull);
      await close();
    }
    expect(p.coins, 0);
    await close();
    await close();
    expect(find.byTooltip('Leaderboard'), findsNothing);
    await press(find.text('2'));
    expect(find.byType(LevelGift), findsOneWidget);
    await close();
    expect(find.byTooltip('Mulai'), findsOneWidget);
  });
  testWidgets('Level 30 dan pemulihan game', (t) async {
    t.view.physicalSize = const Size(360, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(
        {for (int i = 1; i < 30; i++) 'level${i}Stars': 3});
    final prefs = await SharedPreferences.getInstance();
    final p = Progress(prefs);
    await p.save(p.open(30)..pour(0, 7));
    await t.pumpWidget(WaterSort(prefs));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await t.tap(find.text('Lanjutkan • 30'));
    await t.pumpAndSettle();
    expect(find.text('Level 30'), findsOneWidget);
    expect(find.byKey(const ValueKey('tube8')), findsOneWidget);
    await t.tap(find.byTooltip('Undo'));
    await t.pumpAndSettle();
    expect(p.saved(30), isEmpty);
  });
}
