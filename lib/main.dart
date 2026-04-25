import 'package:flutter/material.dart';

import 'ds/app_colors.dart';

void main() {
  runApp(const GamePong2pApp());
}

class GamePong2pApp extends StatelessWidget {
  const GamePong2pApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pong Local',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text(
            'Pong Local — building...',
            style: TextStyle(color: AppColors.text, fontSize: 22),
          ),
        ),
      ),
    );
  }
}
