import 'package:shared_preferences/shared_preferences.dart';

class HintQuota {
  HintQuota(this.prefs, {this.clock = DateTime.now});
  final SharedPreferences prefs;
  final DateTime Function() clock;
  static const limit = 3;
  static const cooldown = Duration(minutes: 10);
  static const _key = 'hintQuota.v1';

  // One atomic value: 0..2 hints spent, otherwise refill timestamp.
  int get _state => prefs.getInt(_key) ?? 0;
  int get seconds {
    if (_state < limit) return 0;
    final ms = _state - clock().millisecondsSinceEpoch;
    return ms <= 0 ? 0 : (ms + 999) ~/ 1000;
  }

  int get left => _state < limit
      ? limit - _state
      : seconds == 0
          ? limit
          : 0;
  String get label => left > 0
      ? 'Hint $left'
      : '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  Future<bool> spend() async {
    final n = left;
    if (n == 0) return false;
    return prefs.setInt(_key,
        n == 1 ? clock().add(cooldown).millisecondsSinceEpoch : limit - n + 1);
  }
}
