import 'package:flutter/material.dart';

import '../game/board.dart';
import '../theme.dart';

/// Peça do jogo. Vermelho tem um anel por dentro; amarelo tem um ponto.
/// Assim as duas se distinguem mesmo sem enxergar cores.
class DiscView extends StatelessWidget {
  const DiscView({
    super.key,
    required this.player,
    required this.size,
    this.ghost = false,
    this.highlight = false,
  });

  final Player player;
  final double size;
  final bool ghost; // contorno sem preenchimento: prévia da jogada
  final bool highlight; // peça que fechou os quatro em linha

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final isOne = player == Player.one;
    final fill = isOne ? p.discOne : p.discTwo;
    final mark = ghost ? fill : (isOne ? p.markOne : p.markTwo);
    final borderColor = ghost ? fill : (highlight ? p.winEdge : p.discEdge);
    final borderWidth = highlight ? size * 0.09 : (size > 30 ? 2.5 : 2.0);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ghost ? null : fill,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Center(
        child: isOne
            ? Container(
                width: size * 0.5,
                height: size * 0.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: mark, width: size * 0.07),
                ),
              )
            : Container(
                width: size * 0.22,
                height: size * 0.22,
                decoration: BoxDecoration(shape: BoxShape.circle, color: mark),
              ),
      ),
    );
  }
}
