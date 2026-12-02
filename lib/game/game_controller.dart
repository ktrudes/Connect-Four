import 'dart:async';

import 'package:flutter/foundation.dart';

import 'ai.dart';
import 'board.dart';

enum GameMode { twoPlayers, vsCpu }

enum Difficulty { easy, hard }

class GameController extends ChangeNotifier {
  Board board = Board();
  Player current = Player.one;
  Player starter = Player.one;
  Player? winner;
  List<Cell> winLine = const [];
  Cell? lastMove;

  GameMode mode = GameMode.twoPlayers;
  Difficulty difficulty = Difficulty.hard;
  bool cpuThinking = false;
  String notice = '';

  int winsOne = 0;
  int winsTwo = 0;
  int draws = 0;

  Timer? _timer;

  bool get isDraw => winner == null && board.isFull;
  bool get isOver => winner != null || board.isFull;
  bool get isCpuTurn =>
      mode == GameMode.vsCpu && current == Player.two && !isOver;

  String get statusText {
    final cpu = mode == GameMode.vsCpu;
    if (winner != null) {
      if (cpu) {
        return winner == Player.one
            ? 'Você venceu com quatro em linha.'
            : 'O computador venceu com quatro em linha.';
      }
      return winner == Player.one
          ? 'Vitória do Vermelho com quatro em linha.'
          : 'Vitória do Amarelo com quatro em linha.';
    }
    if (isDraw) return 'Empate. O tabuleiro encheu sem vencedor.';
    if (cpu) {
      return current == Player.one
          ? 'Sua vez, Vermelho.'
          : 'O computador está pensando…';
    }
    return current == Player.one ? 'Vez do Vermelho.' : 'Vez do Amarelo.';
  }

  String nameOf(Player p) {
    if (mode == GameMode.vsCpu) return p == Player.one ? 'Você' : 'Computador';
    return p == Player.one ? 'Vermelho' : 'Amarelo';
  }

  void drop(int col, {bool fromCpu = false}) {
    if (isOver) return;
    if (isCpuTurn && !fromCpu) return;
    final row = board.drop(col, current);
    if (row == null) {
      notice = 'A coluna ${col + 1} está cheia. Escolha outra.';
      notifyListeners();
      return;
    }
    notice = '';
    lastMove = (row, col);
    final line = board.findWin();
    if (line != null) {
      winner = current;
      winLine = line;
      if (winner == Player.one) {
        winsOne++;
      } else {
        winsTwo++;
      }
    } else if (board.isFull) {
      draws++;
    } else {
      current = current.other;
    }
    notifyListeners();
    if (isCpuTurn) _scheduleCpu();
  }

  void _scheduleCpu() {
    cpuThinking = true;
    notifyListeners();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 550), () {
      final col = chooseMove(
        board,
        Player.two,
        depth: difficulty == Difficulty.hard ? 5 : 2,
      );
      cpuThinking = false;
      if (col >= 0) drop(col, fromCpu: true);
    });
  }

  /// Nova partida. O primeiro a jogar alterna a cada partida concluída.
  void newGame() => _start(isOver ? starter.other : starter);

  void setMode(GameMode m) {
    if (m == mode) return;
    mode = m;
    winsOne = winsTwo = draws = 0;
    _start(Player.one);
  }

  void setDifficulty(Difficulty d) {
    if (d == difficulty) return;
    difficulty = d;
    notifyListeners();
  }

  void _start(Player first) {
    _timer?.cancel();
    board = Board();
    starter = first;
    current = first;
    winner = null;
    winLine = const [];
    lastMove = null;
    notice = '';
    cpuThinking = false;
    notifyListeners();
    if (isCpuTurn) _scheduleCpu();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
