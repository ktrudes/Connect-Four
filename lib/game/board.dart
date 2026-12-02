/// Regras do Connect Four: grade de 7 colunas por 6 linhas, a peça cai até a
/// casa livre mais baixa e vence quem alinhar quatro peças na horizontal,
/// vertical ou diagonal. Tabuleiro cheio sem vencedor é empate.
enum Player { one, two }

extension PlayerX on Player {
  Player get other => this == Player.one ? Player.two : Player.one;
}

typedef Cell = (int, int); // (linha, coluna); linha 0 é o topo.

class Board {
  static const rows = 6;
  static const cols = 7;
  static const _dirs = [(0, 1), (1, 0), (1, 1), (1, -1)];

  final List<List<Player?>> cells;

  Board()
      : cells = List.generate(
          rows,
          (_) => List<Player?>.filled(cols, null),
        );

  Board.copy(Board other)
      : cells = [for (final r in other.cells) List<Player?>.of(r)];

  bool canDrop(int col) => col >= 0 && col < cols && cells[0][col] == null;

  bool get isFull {
    for (var c = 0; c < cols; c++) {
      if (canDrop(c)) return false;
    }
    return true;
  }

  int freeCells(int col) {
    var n = 0;
    for (var r = 0; r < rows; r++) {
      if (cells[r][col] == null) n++;
    }
    return n;
  }

  /// Solta uma peça na coluna. Devolve a linha onde ela parou, ou null se a
  /// coluna estiver cheia.
  int? drop(int col, Player player) {
    if (!canDrop(col)) return null;
    for (var r = rows - 1; r >= 0; r--) {
      if (cells[r][col] == null) {
        cells[r][col] = player;
        return r;
      }
    }
    return null;
  }

  /// Procura quatro peças iguais em linha. Devolve as quatro casas ou null.
  List<Cell>? findWin() {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final p = cells[r][c];
        if (p == null) continue;
        for (final (dr, dc) in _dirs) {
          final er = r + 3 * dr;
          final ec = c + 3 * dc;
          if (er < 0 || er >= rows || ec < 0 || ec >= cols) continue;
          var ok = true;
          for (var k = 1; k <= 3; k++) {
            if (cells[r + k * dr][c + k * dc] != p) {
              ok = false;
              break;
            }
          }
          if (ok) return [for (var k = 0; k < 4; k++) (r + k * dr, c + k * dc)];
        }
      }
    }
    return null;
  }
}
