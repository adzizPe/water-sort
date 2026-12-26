import 'dart:collection';
import 'dart:math';
import 'levels.dart';

enum Water { blue, pink, yellow, green, violet, orange, red }

typedef Board = List<List<Water>>;
typedef StepPair = ({int from, int to});

int timeLimit(int level) =>
    level > 30 && level % 10 == 0 ? 120 - ((level - 40) ~/ 40) * 15 : 0;
int prize(int level, int stars) => stars == 0
    ? 0
    : levels[level - 1].reward + (level > 30 && stars == 3 ? 10 : 0);

class Puzzle {
  static const capacity = 3;
  static const Board start = [
    [Water.blue, Water.pink, Water.blue],
    [Water.pink, Water.blue, Water.pink],
    []
  ];
  final int level;
  final List<Board> _history;
  final List<int> _moves = [];
  Puzzle([this.level = 1]) : _history = [decode(levels[level - 1].tubes)];
  static Board decode(String data) => [
        for (final tube in data.split('|'))
          [for (final c in tube.codeUnits) Water.values[c - 48]]
      ];
  Board get board => _history.last;
  int get steps => _moves.length;
  int get target => levels[level - 1].target;
  String get record => String.fromCharCodes(_moves.map((i) => i + 33));
  static Puzzle restore(int level, String record) {
    final g = Puzzle(level);
    for (final code in record.codeUnits) {
      final n = code - 33;
      if (n < 0 ||
          n >= g.board.length * 10 ||
          n % 10 >= g.board.length ||
          !g.pour(n ~/ 10, n % 10) ||
          g.won) {
        return Puzzle(level);
      }
    }
    return g;
  }

  static bool complete(List<Water> tube) =>
      tube.length == capacity && tube.every((layer) => layer == tube.first);
  static bool solved(Board state) =>
      state.every((tube) => tube.isEmpty || complete(tube));
  bool get won => solved(board);
  int get stars => !won
      ? 0
      : steps <= target
          ? 3
          : steps <= target + 2
              ? 2
              : 1;

  static int amount(Board state, int from, int to) {
    final a = state[from], b = state[to];
    if (from == to || a.isEmpty || b.length >= capacity) return 0;
    return min(capacity - b.length,
        a.reversed.takeWhile((layer) => layer == a.last).length);
  }

  static Board _next(Board state, int from, int to, int n) {
    final next = [...state];
    next[from] = state[from].sublist(0, state[from].length - n);
    next[to] = [...state[to], ...List.filled(n, state[from].last)];
    return next;
  }

  bool pour(int from, int to) {
    final n = amount(board, from, to);
    if (won || n == 0) return false;
    _history.add(_next(board, from, to, n));
    _moves.add(from * 10 + to);
    return true;
  }

  void undo() {
    if (steps == 0) return;
    _history.removeLast();
    _moves.removeLast();
  }

  void reset() {
    _history.length = 1;
    _moves.clear();
  }

  // Equivalent tube permutations share one key. Preserve actual indices in the queue.
  static String _key(Board b) => String.fromCharCodes([
        for (final tube in b) tube.fold<int>(0, (a, w) => 8 * a + w.index + 1)
      ]..sort());
  static StepPair? hint(Board initial) {
    if (solved(initial)) return null;
    // Prefer matching colours to keep large boards fast. Allow mixing for recovery.
    return _search(initial, false) ?? _search(initial, true);
  }

  static StepPair? _search(Board initial, bool mix) {
    final seen = {_key(initial)};
    final q = Queue<(Board, StepPair?)>()..add((initial, null));
    while (q.isNotEmpty && (!mix || seen.length < 12000)) {
      final (state, first) = q.removeFirst();
      for (int i = 0; i < state.length; i++) {
        if (state[i].isEmpty) continue;
        var triedEmpty = false;
        for (int j = 0; j < state.length; j++) {
          if (state[j].isEmpty) {
            if (triedEmpty) continue;
            triedEmpty = true;
          }
          if (!mix && state[j].isNotEmpty && state[i].last != state[j].last) {
            continue;
          }
          final n = amount(state, i, j);
          if (n == 0) continue;
          final next = _next(state, i, j, n);
          if (!seen.add(_key(next))) continue;
          final step = first ?? (from: i, to: j);
          if (solved(next)) return step;
          q.add((next, step));
        }
      }
    }
    return null;
  }
}
