import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_sort/game.dart';
import 'package:water_sort/progress.dart';
import 'package:water_sort/levels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Absensi 14 tanggal unik, hadiah sekali dan tetap setelah reload',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final p = Progress(prefs);
    for (int i = 1; i <= 14; i++) {
      final d = DateTime(2026, 12, i * 2);
      expect(await p.checkIn(d), true);
      expect(await p.checkIn(d), false);
      expect(p.coins, i == 14 ? 150 : 0);
    }
    await prefs.reload();
    expect(await Progress(prefs).checkIn(DateTime(2027, 1, 1)), false);
    expect(p.coins, 150);
    expect(await p.buyHint(), true);
    expect(p.coins, 0);
  });
  test('Saldo lama dan hadiah iklan digabung satu kali setelah reload',
      () async {
    SharedPreferences.setMockInitialValues(
        {'level1Stars': 3, 'bonusCoins': 300});
    final prefs = await SharedPreferences.getInstance();
    final p = Progress(prefs);
    expect(p.coins, 305);
    expect(await p.addAdReward(), isTrue);
    await prefs.reload();
    expect(Progress(prefs).coins, 455);
    for (final n in [305, 155, 5]) {
      expect(await p.buyHint(), isTrue);
      await prefs.reload();
      expect(Progress(prefs).coins, n);
    }
    expect(await p.buyHint(), isFalse);
    expect(p.coins, 5);
  });
  test('Coin level saja dapat dipakai untuk Hint tanpa menghapus bintang',
      () async {
    SharedPreferences.setMockInitialValues(
        {for (int i = 1; i < 30; i++) 'level${i}Stars': 3});
    final prefs = await SharedPreferences.getInstance();
    final p = Progress(prefs);
    expect(p.coins, 215);
    expect(await p.buyHint(), isTrue);
    await prefs.reload();
    expect(Progress(prefs).coins, 65);
    expect(p.unlocked, 30);
    expect(p.total, 87);
    expect(await p.buyHint(), isFalse);
    await p.addAdReward();
    expect(p.coins, 215);
  });
  test('Satu bintang untuk rute panjang, Hint berhenti saat buntu', () {
    final run = Puzzle(3);
    expect(run.pour(0, 2), true);
    for (int i = 0; i < 2; i++) {
      expect(run.pour(2, 3), true);
      expect(run.pour(3, 2), true);
    }
    while (!run.won && run.steps < 10) {
      final next = Puzzle.hint(run.board)!;
      expect(run.pour(next.from, next.to), true);
    }
    expect(run.stars, 1);
    expect(Puzzle.hint(Puzzle.decode('01|01|10')), isNotNull);
    expect(Puzzle.hint(Puzzle.decode('01|12|20')), isNull);
  });
  test('Bonus bintang tidak berulang dan level lama tetap sama', () async {
    SharedPreferences.setMockInitialValues(
        {'level30Stars': 3, 'level40Stars': 2});
    final prefs = await SharedPreferences.getInstance();
    final p = Progress(prefs);
    expect(p.coins, 50);
    await prefs.setInt('level40Stars', 3);
    expect(p.coins, 60);
    await prefs.reload();
    expect(p.coins, 60);
    expect(timeLimit(30), 0);
    expect(timeLimit(40), 120);
    expect(timeLimit(200), 60);
  });
  test('200 level unik, hint legal hingga menang sesuai target', () {
    expect(levels.length, 200);
    expect(levels.map((e) => e.tubes).toSet().length, 200);
    for (int i = 1; i <= levels.length; i++) {
      final g = Puzzle(i);
      expect(g.won, false);
      final initial = g.board.expand((e) => e).length;
      while (!g.won && g.steps < g.target) {
        final move = Puzzle.hint(g.board);
        expect(move, isNotNull, reason: 'Level $i');
        expect(g.pour(move!.from, move.to), true);
        expect(g.board.expand((e) => e).length, initial);
        expect(g.board.every((t) => t.length <= 3), true);
      }
      expect(g.won, true, reason: 'Level $i');
      expect(
          g.board.every((tube) => tube.isEmpty || Puzzle.complete(tube)), true);
      expect(g.steps, g.target);
      expect(g.stars, 3);
      expect(Puzzle.hint(g.board), isNull);
    }
  });
  test('Batas skor, simpan langkah, Undo, unlock, hadiah satu kali', () async {
    SharedPreferences.setMockInitialValues({});
    final p = Progress(await SharedPreferences.getInstance());
    expect(() => p.open(2), throwsRangeError);
    final g = p.open(1)
      ..pour(0, 2)
      ..pour(1, 0);
    await p.save(g);
    await p.prefs.reload();
    final restored = p.open(p.last);
    expect(restored.board, g.board);
    restored.undo();
    expect(restored.steps, 1);
    restored.reset();
    await p.save(restored);
    expect(p.open(1).steps, 0);
    for (int i = 0; i < 2; i++) {
      final run = p.open(1);
      run
        ..pour(0, 2)
        ..pour(1, 0);
      if (i == 0) {
        run
          ..pour(1, 2)
          ..pour(0, 1);
      } else {
        run
          ..pour(2, 1)
          ..pour(0, 2)
          ..pour(1, 0);
      }
      expect(run.pour(i, 2), true);
      expect(run.stars, 3 - i);
      await p.save(run);
      expect(p.total, 3);
      expect(p.wins(1), i + 1);
      expect(p.coins, 5);
      expect(p.unlocked, 2);
    }
    final next = p.open(2)..pour(1, 2);
    await p.save(next);
    expect(p.last, 2);
    expect(p.open(1).board, Puzzle.start);
    expect(p.open(2).steps, 1);
    expect(Puzzle.restore(1, 'invalid').steps, 0);
  });
}
