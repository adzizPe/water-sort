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
  int get bonus => prefs.getInt('bonusCoins') ?? 0;
  Future<bool> spendBonus() async {
    if (bonus < 150) return false;
    return prefs.setInt('bonusCoins', bonus - 150);
  }

  Future<bool> addBonus() => prefs.setInt('bonusCoins', bonus + 150);
  int get coins => [
        for (int i = 0; i < levels.length; i++)
          if (best(i + 1) > 0) levels[i].reward
      ].fold(0, (a, b) => a + b);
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
      prefs.remove('moves$l')
    ]);
  }
}
