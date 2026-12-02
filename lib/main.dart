import 'package:flutter/material.dart';

import 'theme.dart';
import 'ui/game_page.dart';

void main() => runApp(const ConnectFourApp());

class ConnectFourApp extends StatelessWidget {
  const ConnectFourApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ligue 4',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const GamePage(),
    );
  }
}
