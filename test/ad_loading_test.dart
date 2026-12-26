import 'package:flutter_test/flutter_test.dart';
import 'package:water_sort/android_ads.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(AndroidAds.channel, null));

  testWidgets('Coin menunggu iklan siap dan tidak tampil dua kali', (t) async {
    final ads = AndroidAds();
    int checks = 0, shown = 0;
    messenger.setMockMethodCallHandler(AndroidAds.channel, (call) async {
      if (call.method == 'status') return ++checks == 1 ? 'loading' : 'ready';
      if (call.method == 'coin') shown++;
      return true;
    });
    final first = ads.reward('coin');
    expect(await ads.reward('coin'), false);
    await t.pump();
    expect(shown, 0);
    await t.pump(const Duration(milliseconds: 300));
    final ok = await first;
    expect(ok, true, reason: 'checks=$checks shown=$shown ${ads.message}');
    expect(shown, 1);
  });

  testWidgets('Tidak ada inventaris dan dialog tertutup tidak memberi hadiah',
      (t) async {
    final ads = AndroidAds();
    bool visible = true;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(AndroidAds.channel, (call) async {
      calls.add(call.method);
      if (call.arguments == 'hint') return 'empty';
      visible = false;
      return 'ready';
    });
    expect(await ads.earnHint(), false);
    expect(ads.message, contains('AdMob'));
    expect(await ads.reward('coin', visible: () => visible), false);
    expect(calls, ['status', 'status']);
  });
}
