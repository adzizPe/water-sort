import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'ad_slots.dart';

class AndroidAds implements AdProvider {
  static const channel = MethodChannel('water/ads');
  Future<bool> request(String slot) async {
    try {
      return await channel.invokeMethod<bool>(slot) ?? false;
    } on PlatformException {
      return false;
    }
  }

  String message = 'Iklan belum tersedia.';
  bool _waiting = false;

  Future<bool> reward(String slot, {bool Function()? visible}) async {
    if (_waiting) return false;
    _waiting = true;
    message = 'Iklan belum siap.';
    try {
      final timer = Stopwatch()..start();
      while (timer.elapsedMilliseconds < 6000) {
        if (visible?.call() == false) return false;
        final status = await channel.invokeMethod<String>('status', slot);
        if (visible?.call() == false) return false;
        if (status == 'ready') {
          final earned = await request(slot);
          if (!earned) message = 'Hadiah belum diperoleh.';
          return earned;
        }
        if (status != 'loading') {
          message = switch (status) {
            'network' => 'Periksa koneksi internet.',
            'empty' => 'AdMob belum mengirim iklan. Coba lagi nanti.',
            'consent' => 'Izin iklan belum siap.',
            _ => 'Coba lagi nanti.'
          };
          return false;
        }
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      return false;
    } on PlatformException {
      return false;
    } finally {
      _waiting = false;
    }
  }

  @override
  Future<bool> earnHint() => reward('hint');
  @override
  Future<bool> interstitial() => request('inter');
  @override
  Widget menuBanner() => const SizedBox(
      width: 320, height: 50, child: AndroidView(viewType: 'water/banner'));
}
