import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

// No provider by default. A future adapter must resolve after dismissal,
// and return true only for an SDK-confirmed reward.
abstract interface class AdProvider {
  Widget menuBanner();
  Future<bool> earnHint();
  Future<bool> interstitial();
}

class AdSlots {
  AdSlots(this.prefs, {this.provider, this.clock = DateTime.now});
  final SharedPreferences prefs;
  final AdProvider? provider;
  final DateTime Function() clock;
  static const _last = 'lastInterstitial';
  static const interval = Duration(seconds: 30);
  bool _showing = false;

  Future<bool> afterWin() async {
    final ads = provider;
    if (ads == null || _showing) return false;
    final previous = prefs.getInt(_last);
    if (previous != null &&
        clock().millisecondsSinceEpoch - previous < interval.inMilliseconds) {
      return false;
    }
    _showing = true;
    try {
      if (!await ads.interstitial()) return false;
      await prefs.setInt(_last, clock().millisecondsSinceEpoch);
      return true;
    } catch (_) {
      return false;
    } finally {
      _showing = false;
    }
  }
}
