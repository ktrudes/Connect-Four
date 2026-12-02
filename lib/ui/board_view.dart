import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/board.dart';
import '../game/game_controller.dart';
import '../theme.dart';
import 'disc_view.dart';

const _digitKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
];

/// Tabuleiro. Cada coluna é um botão: toque ou clique solta a peça; no
/// teclado, Tab ou setas escolhem a coluna, Enter ou Espaço soltam, e as
/// teclas 1 a 7 soltam direto.
class BoardView extends StatelessWidget {
  const BoardView({super.key, required this.game});

  final GameController game;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      const pad = 8.0;
      final cell = (constraints.maxWidth - pad * 2) / Board.cols;
      return Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Tabuleiro de Ligue 4, 7 colunas por 6 linhas',
        child: CallbackShortcuts(
          bindings: {
            for (var i = 0; i < Board.cols; i++)
              SingleActivator(_digitKeys[i]): () => game.drop(i),
          },
          child: Container(
            padding: const EdgeInsets.all(pad),
            decoration: BoxDecoration(
              color: p.board,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.edge, width: 2),
            ),
            child: Row(
              children: [
                for (var c = 0; c < Board.cols; c++)
                  SizedBox(
                    width: cell,
                    child: _ColumnView(col: c, cell: cell, game: game),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _ColumnView extends StatefulWidget {
  const _ColumnView({required this.col, required this.cell, required this.game});

  final int col;
  final double cell;
  final GameController game;

  @override
  State<_ColumnView> createState() => _ColumnViewState();
}

class _ColumnViewState extends State<_ColumnView> {
  bool _hover = false;
  bool _focus = false;

  String _label(GameController g) {
    final free = g.board.freeCells(widget.col);
    final top = [
      for (var r = 0; r < Board.rows; r++) g.board.cells[r][widget.col]
    ].firstWhere((v) => v != null, orElse: () => null);
    final topText = top == null
        ? ''
        : (top == Player.one ? ', última peça vermelha' : ', última peça amarela');
    final freeText = free == 0
        ? 'coluna cheia'
        : (free == 1 ? '1 casa livre' : '$free casas livres');
    return 'Coluna ${widget.col + 1}, $freeText$topText';
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final p = Palette.of(context);
    final cell = widget.cell;
    final canPlay = !g.isOver && !g.isCpuTurn;
    final showPreview =
        (_hover || _focus) && canPlay && g.board.canDrop(widget.col);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      enabled: canPlay,
      label: _label(g),
      onTap: canPlay ? () => g.drop(widget.col) : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: canPlay,
        autofocus: widget.col == 3,
        mouseCursor:
            canPlay ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              g.drop(widget.col);
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => g.drop(widget.col),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _focus ? p.focusBoard : Colors.transparent,
                width: 3,
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: cell,
                  child: Center(
                    child: showPreview
                        ? DiscView(
                            player: g.current,
                            size: cell * 0.7,
                            ghost: true,
                          )
                        : null,
                  ),
                ),
                for (var r = 0; r < Board.rows; r++)
                  SizedBox(
                    height: cell,
                    child: _CellView(
                      row: r,
                      col: widget.col,
                      cell: cell,
                      game: g,
                      animate: !reduceMotion,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CellView extends StatelessWidget {
  const _CellView({
    required this.row,
    required this.col,
    required this.cell,
    required this.game,
    required this.animate,
  });

  final int row, col;
  final double cell;
  final GameController game;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final v = game.board.cells[row][col];
    final d = cell * 0.82;
    final isLast = game.lastMove == (row, col);
    final isWin = game.winLine.contains((row, col));

    Widget? disc;
    if (v != null) {
      disc = DiscView(player: v, size: d, highlight: isWin);
      if (isLast && animate) {
        disc = TweenAnimationBuilder<double>(
          tween: Tween(begin: -(row + 1.0) * cell, end: 0),
          duration: Duration(milliseconds: 140 + 70 * (row + 1)),
          curve: Curves.easeIn,
          builder: (_, dy, child) =>
              Transform.translate(offset: Offset(0, dy), child: child),
          child: disc,
        );
      }
    }

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          width: d,
          height: d,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: p.paper,
            border: Border.all(color: p.edge, width: 2),
          ),
        ),
        if (disc != null) disc,
      ],
    );
  }
}
