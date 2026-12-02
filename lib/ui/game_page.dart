import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/board.dart';
import '../game/game_controller.dart';
import '../theme.dart';
import 'board_view.dart';
import 'disc_view.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final game = GameController();

  @override
  void dispose() {
    game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: game,
          builder: (context, _) => LayoutBuilder(builder: (context, c) {
            final side = <Widget>[
              const _Title(),
              const SizedBox(height: 16),
              _Status(game: game),
              const SizedBox(height: 20),
              _Controls(game: game),
              const SizedBox(height: 24),
              _Score(game: game),
              const SizedBox(height: 24),
              const _Rules(),
            ];

            if (c.maxWidth >= 880) {
              final boardW = math
                  .min(620.0, math.min(c.maxWidth - 64 - 40 - 340, c.maxHeight - 64))
                  .clamp(320.0, 620.0);
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: boardW, child: BoardView(game: game)),
                      const SizedBox(width: 40),
                      SizedBox(
                        width: 340,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: side,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Celular e telas estreitas: título, estado da partida e tabuleiro
            // primeiro; o resto vem logo abaixo.
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Title(),
                      const SizedBox(height: 12),
                      _Status(game: game),
                      const SizedBox(height: 16),
                      BoardView(game: game),
                      const SizedBox(height: 20),
                      _Controls(game: game),
                      const SizedBox(height: 24),
                      _Score(game: game),
                      const SizedBox(height: 24),
                      const _Rules(),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: p.muted,
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Ligue 4',
            style: TextStyle(
              fontSize: 40,
              height: 1.05,
              fontWeight: FontWeight.w800,
              color: p.ink,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Connect Four para dois jogadores ou contra o computador.',
          style: TextStyle(fontSize: 16, height: 1.35, color: p.muted),
        ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.game});
  final GameController game;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: p.ink, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Heading('PARTIDA'),
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(
              game.notice.isEmpty
                  ? game.statusText
                  : '${game.statusText} ${game.notice}',
              style: TextStyle(
                fontSize: 20,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.game});
  final GameController game;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading('OPÇÕES'),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<GameMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: GameMode.twoPlayers,
                label: Text('Dois jogadores', textAlign: TextAlign.center),
              ),
              ButtonSegment(
                value: GameMode.vsCpu,
                label: Text('Contra o computador', textAlign: TextAlign.center),
              ),
            ],
            selected: {game.mode},
            onSelectionChanged: (s) => game.setMode(s.first),
          ),
        ),
        if (game.mode == GameMode.vsCpu) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<Difficulty>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: Difficulty.easy, label: Text('Fácil')),
                ButtonSegment(value: Difficulty.hard, label: Text('Difícil')),
              ],
              selected: {game.difficulty},
              onSelectionChanged: (s) => game.setDifficulty(s.first),
            ),
          ),
        ],
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: game.newGame,
            child: Text(game.isOver ? 'Jogar de novo' : 'Reiniciar partida'),
          ),
        ),
      ],
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.game});
  final GameController game;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget item(Widget? lead, String label, int value) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lead != null) ...[lead, const SizedBox(width: 8)],
            Text(
              '$label  ',
              style: TextStyle(fontSize: 16, color: p.ink),
            ),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: p.ink,
              ),
            ),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading('PLACAR'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 20,
          runSpacing: 8,
          children: [
            item(
              const ExcludeSemantics(child: DiscView(player: Player.one, size: 24)),
              game.nameOf(Player.one),
              game.winsOne,
            ),
            item(
              const ExcludeSemantics(child: DiscView(player: Player.two, size: 24)),
              game.nameOf(Player.two),
              game.winsTwo,
            ),
            item(null, 'Empates', game.draws),
          ],
        ),
      ],
    );
  }
}

class _Rules extends StatelessWidget {
  const _Rules();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final style = TextStyle(fontSize: 16, height: 1.45, color: p.ink);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading('COMO JOGAR'),
        const SizedBox(height: 8),
        Text(
          'Os jogadores se revezam soltando uma peça numa das sete colunas. '
          'A peça cai até a casa livre mais baixa.',
          style: style,
        ),
        const SizedBox(height: 8),
        Text(
          'Vence quem alinhar quatro peças da sua cor na horizontal, na '
          'vertical ou na diagonal. Se o tabuleiro encher sem ninguém '
          'conseguir, é empate. A cada partida concluída, quem começa muda.',
          style: style,
        ),
        const SizedBox(height: 8),
        Text(
          'Teclado: Tab ou setas escolhem a coluna, Enter ou Espaço soltam a '
          'peça, e as teclas 1 a 7 soltam direto na coluna.',
          style: style,
        ),
      ],
    );
  }
}
