import 'board.dart';

const _order = [3, 2, 4, 1, 5, 0, 6]; // do centro para as bordas
const _inf = 1 << 30;

/// Escolhe uma coluna para [me] com minimax e poda alfa-beta.
int chooseMove(Board board, Player me, {required int depth}) {
  var bestCol = -1;
  var best = -_inf;
  for (final c in _order) {
    if (!board.canDrop(c)) continue;
    final b = Board.copy(board)..drop(c, me);
    final s = _search(b, depth - 1, -_inf, _inf, false, me);
    if (s > best) {
      best = s;
      bestCol = c;
    }
  }
  return bestCol;
}

int _search(Board b, int depth, int alpha, int beta, bool maximizing, Player me) {
  final w = b.findWin();
  if (w != null) {
    final who = b.cells[w.first.$1][w.first.$2];
    return who == me ? 100000 + depth : -100000 - depth;
  }
  if (b.isFull) return 0;
  if (depth == 0) return _heuristic(b, me);

  final turn = maximizing ? me : me.other;
  if (maximizing) {
    var v = -_inf;
    for (final c in _order) {
      if (!b.canDrop(c)) continue;
      final n = Board.copy(b)..drop(c, turn);
      final s = _search(n, depth - 1, alpha, beta, false, me);
      if (s > v) v = s;
      if (v > alpha) alpha = v;
      if (alpha >= beta) break;
    }
    return v;
  } else {
    var v = _inf;
    for (final c in _order) {
      if (!b.canDrop(c)) continue;
      final n = Board.copy(b)..drop(c, turn);
      final s = _search(n, depth - 1, alpha, beta, true, me);
      if (s < v) v = s;
      if (v < beta) beta = v;
      if (alpha >= beta) break;
    }
    return v;
  }
}

int _heuristic(Board b, Player me) {
  var score = 0;
  for (var r = 0; r < Board.rows; r++) {
    final p = b.cells[r][3];
    if (p == me) score += 3;
    if (p == me.other) score -= 3;
  }
  const dirs = [(0, 1), (1, 0), (1, 1), (1, -1)];
  for (var r = 0; r < Board.rows; r++) {
    for (var c = 0; c < Board.cols; c++) {
      for (final (dr, dc) in dirs) {
        final er = r + 3 * dr;
        final ec = c + 3 * dc;
        if (er < 0 || er >= Board.rows || ec < 0 || ec >= Board.cols) continue;
        var mine = 0;
        var theirs = 0;
        for (var k = 0; k < 4; k++) {
          final p = b.cells[r + k * dr][c + k * dc];
          if (p == me) mine++;
          if (p == me.other) theirs++;
        }
        if (mine > 0 && theirs > 0) continue;
        if (mine == 3) score += 5;
        if (mine == 2) score += 2;
        if (theirs == 3) score -= 6;
        if (theirs == 2) score -= 2;
      }
    }
  }
  return score;
}
