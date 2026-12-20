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

  @override
  Future<bool> earnHint() => request('hint');
  @override
  Future<bool> interstitial() => request('inter');
  @override
  Widget menuBanner() => const SizedBox(
      width: 320, height: 50, child: AndroidView(viewType: 'water/banner'));
}
