// flutter test test/preview_test.dart --dart-define=PREVIEW_FONT=...
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_sort/main.dart';
import 'package:water_sort/design.dart';
import 'package:water_sort/dialogs.dart';

void main() {
  testWidgets('Pratinjau layar tanpa menyentuh progres HP', (t) async {
    t.view.physicalSize = const Size(360, 616);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    const font = String.fromEnvironment('PREVIEW_FONT');
    final key = GlobalKey();
    SharedPreferences.setMockInitialValues({});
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
        final image = await boundary.toImage(pixelRatio: 1);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('build/screens/$name.png');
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

    Future<void> close() async {
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
    }

    await snap('splash');
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await snap('menu');
    await tap(find.byTooltip('Mulai'));
    await snap('levels');
    await tap(find.byTooltip('Pengaturan'));
    await snap('settings');
    await tap(find.text(adLabel));
    await snap('reward');
    await close();
    for (final label in ['Bantuan', 'Keluar', 'Store']) {
      await tap(find.byTooltip(label));
      await snap(label);
      if (label == 'Store') {
        for (int i = 0; i < products.length; i++) {
          await tap(find.text(products[i].name));
          await snap('product$i');
          await close();
        }
      }
      await close();
    }
    await close();
    await tap(find.text('1'));
    await snap('play');
    for (var i = 0; i < 4; i++) {
      await tap(find.byTooltip('Hint'));
    }
    await snap('hint');
    await tap(find.text('Tonton Iklan +1 Hint'));
    expect(find.text('Iklan belum tersedia.'), findsOneWidget);
    expect(prefs.getInt('hintQuota.v1'), greaterThan(3));
    await tap(find.byTooltip('Reset'));
    await snap('reset');
    await close();
    for (final i in [0, 2, 1]) {
      await tap(find.byKey(ValueKey('tube$i')));
    }
    await t.tap(find.byKey(const ValueKey('tube0')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 285));
    await snap('pourLeft');
    await t.pumpAndSettle();
    for (final i in [1, 2, 0, 1]) {
      await tap(find.byKey(ValueKey('tube$i')));
    }
    await tap(find.byKey(const ValueKey('tube0')));
    await t.tap(find.byKey(const ValueKey('tube2')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 580));
    await t.pump(const Duration(milliseconds: 70));
    expect(find.byKey(const ValueKey('burst2')), findsOneWidget);
    await snap('confetti');
    await t.pumpAndSettle();
    expect(find.text('LEVEL COMPLETED'), findsOneWidget);
    await snap('win');
    await tap(find.text('Lanjutkan'));
    expect(find.text('Level 2'), findsOneWidget);
    await tap(find.byTooltip('Kembali'));
    for (int i = 1; i < 30; i++) {
      await prefs.setInt('level${i}Stars', 3);
    }
    await prefs.setInt('bonusCoins', 300);
    await tap(find.byTooltip('Kembali'));
    await snap('wallet');
    expect(find.text('515 Coin'), findsOneWidget);
    expect(find.textContaining('Bonus'), findsNothing);
    await tap(find.byTooltip('Mulai'));
    await tap(find.byTooltip('Pengaturan'));
    expect(find.textContaining('150 Coin ='), findsNothing);
    await tap(find.byTooltip('Store'));
    expect(find.text('515 Coin'), findsOneWidget);
    expect(find.textContaining('Bonus'), findsNothing);
    await snap('walletStore');
    await close();
    await close();
    for (final level in [11, 15, 21, 30]) {
      await tap(find.text('$level'));
      await snap('stage$level');
      final target = level == 11
          ? 4
          : level == 30
              ? 7
              : level == 21
                  ? 6
                  : 5;
      await tap(find.byKey(const ValueKey('tube0')));
      await t.tap(find.byKey(ValueKey('tube$target')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 280));
      await snap('pour$level');
      await t.pumpAndSettle();
      expect(prefs.getString('moves$level'), isNotEmpty);
      await tap(find.byTooltip('Undo'));
      await tap(find.byTooltip('Kembali'));
    }
    for (int i = 30; i < 200; i++) {
      await prefs.setInt('level${i}Stars', 3);
    }
    expect(find.text('Laguna'), findsNothing);
    expect(find.text('Kanan'), findsNothing);
    await t.drag(find.text('13'), const Offset(-180, 0));
    await t.pumpAndSettle();
    expect(find.text('Level 31 - 60'), findsOneWidget);
    await t.drag(find.text('43'), const Offset(180, 0));
    await t.pumpAndSettle();
    expect(find.text('Level 1 - 30'), findsOneWidget);
    await tap(find.byIcon(Icons.chevron_right_rounded));
    expect(find.text('31'), findsOneWidget);
    await tap(find.byIcon(Icons.chevron_left_rounded));
    await tap(find.byIcon(Icons.chevron_left_rounded));
    await snap('galaksi');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await prefs.setInt('seconds200', 60);
    await tap(find.text('200'));
    await snap('challenge');
    for (int i = 0; i < 61; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await t.pumpAndSettle();
    expect(find.text('GAME OVER'), findsOneWidget);
    await snap('gameover');
    await tap(find.text('Coba lagi'));
    expect(find.text('1:00  '), findsOneWidget);
    await tap(find.byTooltip('Kembali'));
    expect(find.text('200'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await prefs.clear();
    const channel = MethodChannel('water/updates');
    bool required = false;
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => required);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await t.pumpWidget(
        RepaintBoundary(key: key, child: WaterSort(prefs, reminders: true)));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.text('Hari ke-1 dari 14'), findsOneWidget);
    await snap('absen');
    await tap(find.text('Lanjutkan'));
    required = true;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('Update sekarang'), findsOneWidget);
    await snap('update');
    required = false;
    await tap(find.text('Cek ulang'));
    expect(find.text('Update sekarang'), findsNothing);
    expect(find.text('Hari ke-1 dari 14'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}
