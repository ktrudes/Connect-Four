import 'package:flutter/material.dart';

/// Paleta do jogo. Texto e formas importantes têm contraste de pelo menos
/// 4,5:1 (texto) ou 3:1 (peças e anéis de foco). As duas peças também se
/// distinguem pela marca interna (anel x ponto), não só pela cor.
class Palette {
  const Palette({
    required this.paper,
    required this.ink,
    required this.muted,
    required this.board,
    required this.edge,
    required this.discOne,
    required this.discTwo,
    required this.markOne,
    required this.markTwo,
    required this.discEdge,
    required this.winEdge,
    required this.focusRing,
    required this.focusBoard,
  });

  final Color paper, ink, muted, board, edge;
  final Color discOne, discTwo, markOne, markTwo, discEdge, winEdge;
  final Color focusRing, focusBoard;

  static const light = Palette(
    paper: Color(0xFFF4EFE6),
    ink: Color(0xFF1B1B1F),
    muted: Color(0xFF55555C),
    board: Color(0xFF1F2A44),
    edge: Color(0xFF111827),
    discOne: Color(0xFFE0503A),
    discTwo: Color(0xFFF2B705),
    markOne: Color(0xFFF4EFE6),
    markTwo: Color(0xFF1B1B1F),
    discEdge: Color(0xFF1B1B1F),
    winEdge: Color(0xFFF4EFE6),
    focusRing: Color(0xFF0B5FFF),
    focusBoard: Color(0xFFF2B705),
  );

  static const dark = Palette(
    paper: Color(0xFF14151A),
    ink: Color(0xFFF1ECE2),
    muted: Color(0xFFB8B3A8),
    board: Color(0xFF2A3B66),
    edge: Color(0xFF6B7BA8),
    discOne: Color(0xFFFF6B52),
    discTwo: Color(0xFFF2B705),
    markOne: Color(0xFF14151A),
    markTwo: Color(0xFF14151A),
    discEdge: Color(0xFF14151A),
    winEdge: Color(0xFFF4EFE6),
    focusRing: Color(0xFFFFD23F),
    focusBoard: Color(0xFFF2B705),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.dark : Palette.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.ink,
    onPrimary: p.paper,
    secondary: p.board,
    onSecondary: p.paper,
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    surface: p.paper,
    onSurface: p.ink,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.paper,
    focusColor: p.focusRing,
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? BorderSide(color: p.focusRing, width: 3)
              : null,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.paper : p.ink,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.ink : Colors.transparent,
        ),
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? BorderSide(color: p.focusRing, width: 3)
              : BorderSide(color: p.ink, width: 1.5),
        ),
      ),
    ),
  );
}
