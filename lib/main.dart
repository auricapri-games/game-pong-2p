import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ds/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GamePong2pApp());
}

class GamePong2pApp extends StatelessWidget {
  const GamePong2pApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pong Local',
      theme: AppTheme.light(),
      debugShowCheckedModeBanner: false,
      supportedLocales: const <Locale>[
        Locale('pt'),
        Locale('en'),
        Locale('es'),
      ],
      localizationsDelegates: const <LocalizationsDelegate<Object?>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
    );
  }
}
