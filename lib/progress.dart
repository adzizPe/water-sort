import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'game.dart';
import 'levels.dart';

class Progress {
  final SharedPreferences prefs;
  Progress(this.prefs);
  bool get music => prefs.getBool('music') ?? true;
  bool get effects => prefs.getBool('effects') ?? true;
  int get last => (prefs.getInt('last') ?? 1).clamp(1, levels.length);
  int best(int level) => (prefs.getInt('level${level}Stars') ?? 0).clamp(0, 3);
  int wins(int level) =>
      prefs.getInt('wins$level') ?? (best(level) > 0 ? 1 : 0);
  int get unlocked {
    for (int l = 1; l <= levels.length; l++) {
      if (best(l) == 0) return l;
    }
    return levels.length;
  }

  int get total =>
      List.generate(levels.length, (i) => best(i + 1)).fold(0, (a, b) => a + b);
  static const adReward = 150;
  static const hintCost = 150;

  // Stars already record first wins. Only store the net adjustment for
  // ads and purchases, falling back to the old unspent bonus until first write.
  int get _adjustment =>
      prefs.getInt('coinAdjustment') ?? prefs.getInt('bonusCoins') ?? 0;
  static const dailyReward = 150;
  List<String> get dates => prefs.getStringList('attendance.v1') ?? [];
  int get attendance => dates.length;
  Future<bool> checkIn(DateTime now) async {
    final day = now.toLocal().toIso8601String().split('T').first;
    final days = dates;
    if (days.length >= 14 ||
        (days.isNotEmpty && days.last.compareTo(day) >= 0)) {
      return false;
    }
    return prefs.setStringList('attendance.v1', [...days, day]);
  }

  int get coins =>
      (attendance == 14 ? dailyReward : 0) +
      _adjustment +
      [for (int i = 0; i < levels.length; i++) prize(i + 1, best(i + 1))]
          .fold<int>(0, (a, b) => a + b);

  Future<bool> buyHint() async {
    if (coins < hintCost) return false;
    return prefs.setInt('coinAdjustment', _adjustment - hintCost);
  }

  Future<bool> addAdReward() =>
      prefs.setInt('coinAdjustment', _adjustment + adReward);

  String saved(int level) => prefs.getString('moves$level') ?? '';
  Puzzle open(int level) {
    if (level < 1 || level > unlocked) {
      throw RangeError.range(level, 1, unlocked);
    }
    prefs.setInt('last', level);
    return Puzzle.restore(level, saved(level));
  }

  Future<void> save(Puzzle g) async {
    final l = g.level;
    if (!g.won) {
      await prefs.setString('moves$l', g.record);
      return;
    }
    await Future.wait([
      prefs.setInt('wins$l', wins(l) + 1),
      prefs.setInt('level${l}Stars', max(best(l), g.stars)),
      if (timeLimit(l) > 0) prefs.remove('seconds$l'),
      prefs.remove('moves$l')
    ]);
  }
}
