import 'package:flutter_test/flutter_test.dart';
import 'package:water_sort/game.dart';

void main() {
  const a = Water.blue, b = Water.pink;
  test('Level 1, larangan, dan Undo berulang', () {
    final g = Puzzle();
    expect(g.board, [
      [a, b, a],
      [b, a, b],
      []
    ]);
    expect(g.pour(2, 0), false);
    expect(g.pour(0, 0), false);
    expect(g.pour(0, 1), false);
    expect(g.pour(0, 2), true);
    expect(g.pour(0, 2), true);
    expect(g.board[2], [a, b]);
    expect(Puzzle.restore(1, g.record).board, g.board);
    g.undo();
    expect(g.steps, 1);
    g.pour(1, 0);
    expect(g.board, [
      [a, b, b],
      [b, a],
      [a]
    ]);
    g.undo();
    expect(g.board, [
      [a, b],
      [b, a, b],
      [a]
    ]);
    g.undo();
    g.undo();
    expect(g.board, Puzzle.start);
    expect(g.steps, 0);
  });
  test('Tuang seluruh kelompok teratas sesuai ruang tersisa', () {
    expect(
        Puzzle.amount([
          [a, b, b],
          []
        ], 0, 1),
        2);
    expect(
        Puzzle.amount([
          [a, b, b],
          [b, b]
        ], 0, 1),
        1);
    expect(
        Puzzle.amount([
          [a, b, b],
          [b, b, b]
        ], 0, 1),
        0);
    expect(
        Puzzle.amount([
          [a, b, b],
          [a]
        ], 0, 1),
        2);
  });
  test('Penuh sewarna, parsial, campur, dan kosong', () {
    expect(Puzzle.complete([a, a, a]), true);
    expect(Puzzle.complete([a, a]), false);
    expect(Puzzle.complete([a]), false);
    expect(Puzzle.complete([a, b, a]), false);
    expect(Puzzle.complete([]), false);
    expect(
        Puzzle.solved([
          [a, a],
          [a],
          [b, b, b]
        ]),
        false);
    expect(
        Puzzle.solved([
          [a, a, a],
          [],
          [b, b, b]
        ]),
        true);
    expect(
        Puzzle.solved([
          [a, b],
          [a],
          [b, b, a]
        ]),
        false);
  });
  test('Solusi dan reset menghapus riwayat', () {
    final g = Puzzle()
      ..pour(0, 2)
      ..pour(1, 0)
      ..pour(1, 2)
      ..pour(0, 1);
    expect(g.won, false);
    expect(g.stars, 0);
    expect(Puzzle.hint(g.board), isNotNull);
    expect(g.pour(0, 2), true);
    expect(g.won, true);
    expect(g.stars, 3);
    expect(g.board, [
      [],
      [b, b, b],
      [a, a, a]
    ]);
    g.reset();
    g.undo();
    expect(g.won, false);
    expect(g.steps, 0);
    expect(g.board, Puzzle.start);
  });
  test('Tidak ada solusi yang lebih pendek dari 5 langkah', () {
    final g = Puzzle();
    bool possible(int remaining) {
      if (g.won) return true;
      if (remaining == 0) return false;
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          if (!g.pour(i, j)) continue;
          final result = possible(remaining - 1);
          g.undo();
          if (result) return true;
        }
      }
      return false;
    }

    expect(possible(4), false);
    expect(possible(5), true);
  });
}
