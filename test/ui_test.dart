import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_sort/main.dart';

void main() {
  testWidgets('Kembali, confetti sekali per transisi, Undo dan Reset',
      (t) async {
    t.view.physicalSize = const Size(360, 616);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(
        {'level1Stars': 3, 'effects': false});
    final prefs = await SharedPreferences.getInstance();
    final burst = find.byKey(const ValueKey('burst1'));
    Finder glass(int i) => find.byKey(ValueKey('tube$i'));
    Future<void> press(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> finishTube() async {
      await press(glass(0));
      await t.tap(glass(1));
      await t.pump();
      await t.pump(const Duration(milliseconds: 820));
      await t.pump(const Duration(milliseconds: 180));
      expect(burst, findsOneWidget);
      expect(find.text('LEVEL COMPLETED'), findsNothing);
    }

    await t.pumpWidget(WaterSort(prefs));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await press(find.byTooltip('Mulai'));
    await press(find.byTooltip('Kembali'));
    expect(find.byTooltip('Mulai'), findsOneWidget);
    await press(find.byTooltip('Mulai'));
    await press(find.text('1'));
    await press(find.byTooltip('Kembali'));
    expect(find.text('30'), findsOneWidget);
    await press(find.text('1'));
    for (final i in [0, 2, 1, 0, 1, 2]) {
      await press(glass(i));
      expect(burst, findsNothing);
    }
    await finishTube();
    await t.pumpAndSettle();
    expect(burst, findsNothing);
    await press(glass(0));
    await press(glass(0));
    expect(burst, findsNothing);
    await press(find.byTooltip('Undo'));
    await finishTube();
    await t.tap(find.byTooltip('Undo'));
    await t.pumpAndSettle();
    expect(burst, findsNothing);
    expect(find.byTooltip('3 langkah • Target 5'), findsOneWidget);
    await finishTube();
    await t.pumpAndSettle();
    await press(find.byTooltip('Kembali'));
    await press(find.text('1'));
    expect(burst, findsNothing);
    expect(find.byTooltip('4 langkah • Target 5'), findsOneWidget);
    await press(find.byTooltip('Reset'));
    await press(find.text('Ya'));
    expect(find.byTooltip('0 langkah • Target 5'), findsOneWidget);
    expect(prefs.getInt('level1Stars'), 3);
  });
  testWidgets('HP kecil, Undo, konfirmasi reset, menang dan buka kembali',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    Future<void> press(String label) async {
      final f = ['Mulai', 'Undo', 'Reset'].contains(label)
          ? find.byTooltip(label)
          : find.text(label);
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> tube(int i) async {
      await tester.tap(find.byKey(ValueKey('tube$i')));
      await tester.pumpAndSettle();
    }

    Future<void> start() async {
      await tester.pumpWidget(WaterSort(prefs));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await press('Mulai');
    }

    await start();
    await press('1');
    await tube(0);
    await tube(1);
    expect(find.text('Tabung tujuan penuh.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tube2')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tube(1);
    final nextTube = tester.widget<Semantics>(find.ancestor(
        of: find.byKey(const ValueKey('tube1')),
        matching: find.byWidgetPredicate((w) =>
            w is Semantics &&
            w.properties.label?.startsWith('Tabung 2,') == true)));
    expect(nextTube.properties.selected, isTrue);
    expect(find.byTooltip('1 langkah • Target 5'), findsOneWidget);
    await press('Undo');
    expect(find.byTooltip('0 langkah • Target 5'), findsOneWidget);
    await tube(0);
    await tube(2);
    await press('Reset');
    await press('Batal');
    expect(find.byTooltip('1 langkah • Target 5'), findsOneWidget);
    await press('Reset');
    await press('Ya');
    expect(find.byTooltip('0 langkah • Target 5'), findsOneWidget);
    for (final i in [0, 2, 1, 0, 1, 2, 0, 1]) {
      await tube(i);
    }
    expect(find.text('LEVEL COMPLETED'), findsNothing);
    await tube(0);
    await tester.tap(find.byKey(const ValueKey('tube2')));
    await tester.pump();
    // Simulate 800 ms at 50 fps, including the final pour and confetti.
    for (var frame = 0; frame < 40; frame++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.text('LEVEL COMPLETED'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(prefs.getInt('level1Stars'), 3);
    expect(find.text('+5 Coin'), findsOneWidget);
    await press('Main lagi');
    expect(find.byTooltip('0 langkah • Target 5'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await prefs.reload();
    await start();
    expect(prefs.getInt('level1Stars'), 3);
  });
}
