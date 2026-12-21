import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_sort/ad_slots.dart';
import 'package:water_sort/hints.dart';
import 'package:water_sort/main.dart';

class TestAds implements AdProvider {
  bool loaded = false;
  int requests = 0;
  @override
  Widget menuBanner() => const Text('Test banner');
  @override
  Future<bool> earnHint() async => loaded;
  @override
  Future<bool> interstitial() async {
    requests++;
    return loaded;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late DateTime now;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    now = DateTime(2026);
  });

  test('Jatah Hint bertahan saat dibuka kembali dan pulih pada detik 600',
      () async {
    final q = HintQuota(prefs, clock: () => now);
    for (int n = 3; n > 0; n--) {
      expect(q.left, n);
      expect(await q.spend(), isTrue);
    }
    expect(q.label, '10:00');
    await prefs.reload();
    final restored = HintQuota(prefs, clock: () => now);
    now = now.add(const Duration(seconds: 599));
    expect(restored.label, '0:01');
    expect(await restored.spend(), isFalse);
    now = now.add(const Duration(seconds: 1));
    expect(restored.left, 3);
    await restored.spend();
    expect(restored.left, 2);
  });

  test('Iklan gagal tidak memicu jeda, tayangan sukses dijeda 30 detik',
      () async {
    final provider = TestAds();
    AdSlots slots() => AdSlots(prefs, provider: provider, clock: () => now);
    expect(await slots().afterWin(), isFalse);
    provider.loaded = true;
    expect(await slots().afterWin(), isTrue);
    now = now.add(const Duration(seconds: 29));
    expect(await slots().afterWin(), isFalse);
    expect(provider.requests, 2);
    now = now.add(const Duration(seconds: 1));
    expect(await slots().afterWin(), isTrue);
  });

  testWidgets('Splash hening, banner hanya menu, iklan memberi satu petunjuk',
      (t) async {
    final provider = TestAds()..loaded = true;
    final calls = <MethodCall>[];
    const channel = MethodChannel('water_sort/audio');
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    bool music() =>
        calls.lastWhere((c) => c.method == 'music').arguments == true;
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await t.pumpWidget(WaterSort(prefs, adProvider: provider));
    await t.pump(const Duration(milliseconds: 1750));
    expect(music(), isFalse);
    expect(find.text('Test banner'), findsNothing);
    await t.pump(const Duration(milliseconds: 250));
    await t.pumpAndSettle();
    expect(music(), isTrue);
    expect(find.text('Test banner'), findsOneWidget);
    final play = find.byTooltip('Mulai');
    await t.ensureVisible(play);
    final touch = await t.startGesture(t.getCenter(play));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    final scale = t.widget<ScaleTransition>(
        find.descendant(of: play, matching: find.byType(ScaleTransition)));
    expect(scale.scale.value, closeTo(.96, .001));
    expect(calls.where((c) => c.method == 'tap'), hasLength(1));
    await touch.up();
    await t.pumpAndSettle();
    expect(find.text('Test banner'), findsNothing);
    await tap(find.text('1'));
    expect(calls.where((c) => c.method == 'tap'), hasLength(2));
    for (int n = 0; n < 4; n++) {
      await tap(find.byTooltip('Hint'));
    }
    final deadline = prefs.getInt('hintQuota.v1');
    await tap(find.text('Tonton Iklan +1 Hint'));
    expect(find.text('1 → 3'), findsOneWidget);
    expect(prefs.getInt('hintQuota.v1'), deadline);
    await tap(find.byTooltip('Hint'));
    expect(find.text('Tonton Iklan +1 Hint'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    for (final i in [2, 1, 0, 1, 2, 0, 1]) {
      await tap(find.byKey(ValueKey('tube$i')));
    }
    expect(calls.where((c) => c.method == 'complete'), hasLength(1));
    await t.pumpWidget(const SizedBox());
  });
}
