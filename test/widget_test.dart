import 'package:connect_four/game/ai.dart';
import 'package:connect_four/game/board.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a peça cai até a casa livre mais baixa', () {
    final b = Board();
    expect(b.drop(2, Player.one), 5);
    expect(b.drop(2, Player.two), 4);
  });

  test('coluna cheia recusa nova peça', () {
    final b = Board();
    for (var i = 0; i < Board.rows; i++) {
      b.drop(0, i.isEven ? Player.one : Player.two);
    }
    expect(b.canDrop(0), isFalse);
    expect(b.drop(0, Player.one), isNull);
  });

  test('vitória na horizontal', () {
    final b = Board();
    for (var c = 0; c < 4; c++) {
      b.drop(c, Player.one);
    }
    expect(b.findWin(), isNotNull);
  });

  test('vitória na vertical', () {
    final b = Board();
    for (var i = 0; i < 4; i++) {
      b.drop(5, Player.two);
    }
    expect(b.findWin(), isNotNull);
  });

  test('vitória na diagonal nos dois sentidos', () {
    final up = Board();
    // diagonal subindo para a direita
    up.drop(0, Player.one);
    up.drop(1, Player.two);
    up.drop(1, Player.one);
    up.drop(2, Player.two);
    up.drop(2, Player.two);
    up.drop(2, Player.one);
    up.drop(3, Player.two);
    up.drop(3, Player.two);
    up.drop(3, Player.two);
    up.drop(3, Player.one);
    expect(up.findWin(), isNotNull);

    final down = Board();
    // diagonal descendo para a direita
    down.drop(3, Player.one);
    down.drop(2, Player.two);
    down.drop(2, Player.one);
    down.drop(1, Player.two);
    down.drop(1, Player.two);
    down.drop(1, Player.one);
    down.drop(0, Player.two);
    down.drop(0, Player.two);
    down.drop(0, Player.two);
    down.drop(0, Player.one);
    expect(down.findWin(), isNotNull);
  });

  test('três em linha não é vitória', () {
    final b = Board();
    for (var c = 0; c < 3; c++) {
      b.drop(c, Player.one);
    }
    expect(b.findWin(), isNull);
  });

  test('o computador fecha o próprio quatro em linha', () {
    final b = Board();
    for (var i = 0; i < 3; i++) {
      b.drop(6, Player.two);
    }
    b.drop(0, Player.one);
    b.drop(1, Player.one);
    b.drop(0, Player.one);
    expect(chooseMove(b, Player.two, depth: 4), 6);
  });

  test('o computador bloqueia o quatro em linha do adversário', () {
    final b = Board();
    for (var c = 0; c < 3; c++) {
      b.drop(c, Player.one);
    }
    b.drop(6, Player.two);
    expect(chooseMove(b, Player.two, depth: 4), 3);
  });
}
