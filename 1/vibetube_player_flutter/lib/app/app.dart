import 'package:flutter/material.dart';

import '../features/player/player_screen.dart';
import 'app_config.dart';

class VibeTubePlayerApp extends StatelessWidget {
  const VibeTubePlayerApp({required this.config, super.key});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VibeTube Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        colorScheme: const ColorScheme.dark(
          surface: Colors.black,
          primary: Colors.white,
          secondary: Colors.white70,
        ),
      ),
      home: PlayerScreen(config: config),
    );
  }
}
