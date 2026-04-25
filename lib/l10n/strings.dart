import 'dart:ui';

import 'package:flutter/widgets.dart';

/// Lightweight localized strings holder. Backed by ARB-style maps in
/// `app_pt.arb`, `app_en.arb`, `app_es.arb` (kept in sync with this map).
class Strings {
  const Strings._(this.locale);

  final Locale locale;

  static const Strings _pt = Strings._(Locale('pt'));
  static const Strings _en = Strings._(Locale('en'));
  static const Strings _es = Strings._(Locale('es'));

  static Strings of(BuildContext context) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode ?? 'pt';
    return switch (code) {
      'en' => _en,
      'es' => _es,
      _ => _pt,
    };
  }

  String _t(Map<String, String> map) => map[locale.languageCode] ?? map['pt']!;

  String get appTitle =>
      _t(<String, String>{'pt': 'Pong Local', 'en': 'Pong Local', 'es': 'Pong Local'});
  String get play =>
      _t(<String, String>{'pt': 'JOGAR', 'en': 'PLAY', 'es': 'JUGAR'});
  String get levelSelect => _t(
        <String, String>{'pt': 'Selecionar Fase', 'en': 'Select Level', 'es': 'Seleccionar Fase'},
      );
  String get settings =>
      _t(<String, String>{'pt': 'Ajustes', 'en': 'Settings', 'es': 'Ajustes'});
  String get removeAds => _t(
        <String, String>{'pt': 'Sem Ads', 'en': 'No Ads', 'es': 'Sin Ads'},
      );
  String get legal =>
      _t(<String, String>{'pt': 'Legal', 'en': 'Legal', 'es': 'Legal'});
  String get bestScore => _t(
        <String, String>{'pt': 'RECORDE', 'en': 'BEST', 'es': 'RECORD'},
      );
  String get phase =>
      _t(<String, String>{'pt': 'FASE', 'en': 'LEVEL', 'es': 'FASE'});
  String get you =>
      _t(<String, String>{'pt': 'VOCE', 'en': 'YOU', 'es': 'TU'});
  String get cpu =>
      _t(<String, String>{'pt': 'CPU', 'en': 'CPU', 'es': 'CPU'});
  String get pause =>
      _t(<String, String>{'pt': 'Pausa', 'en': 'Pause', 'es': 'Pausa'});
  String get resume =>
      _t(<String, String>{'pt': 'Continuar', 'en': 'Resume', 'es': 'Reanudar'});
  String get tryAgain => _t(
        <String, String>{'pt': 'Tentar de novo', 'en': 'Try again', 'es': 'Intentar de nuevo'},
      );
  String get backHome => _t(
        <String, String>{'pt': 'Voltar pra Home', 'en': 'Back to Home', 'es': 'Volver al Inicio'},
      );
  String get nextPhase => _t(
        <String, String>{'pt': 'Proxima fase', 'en': 'Next level', 'es': 'Siguiente fase'},
      );
  String get youWin =>
      _t(<String, String>{'pt': 'Voce venceu!', 'en': 'You won!', 'es': 'Ganaste!'});
  String get gameOver => _t(
        <String, String>{'pt': 'Fim de jogo', 'en': 'Game Over', 'es': 'Fin del juego'},
      );
  String get tapToMove => _t(<String, String>{
        'pt': 'Arraste para mover a raquete',
        'en': 'Drag to move the paddle',
        'es': 'Arrastra para mover la pala',
      });
  String get instructions => _t(<String, String>{
        'pt':
            'Arraste o dedo na parte inferior pra mover sua raquete. Faca pontos rebatendo a bola na CPU. Vence quem chegar antes na meta da fase.',
        'en':
            'Drag your finger at the bottom to move your paddle. Score by bouncing the ball past the CPU. First to the level target wins.',
        'es':
            'Arrastra el dedo abajo para mover tu pala. Anota rebotando la bola al CPU. Gana el primero en llegar al objetivo.',
      });
  String get howToPlay => _t(<String, String>{
        'pt': 'Como jogar',
        'en': 'How to play',
        'es': 'Como jugar',
      });
  String get sound =>
      _t(<String, String>{'pt': 'Som', 'en': 'Sound', 'es': 'Sonido'});
  String get vibrations => _t(
        <String, String>{'pt': 'Vibracao', 'en': 'Vibration', 'es': 'Vibracion'},
      );
  String get removeAdsTitle => _t(<String, String>{
        'pt': 'Remover anuncios',
        'en': 'Remove ads',
        'es': 'Eliminar anuncios',
      });
  String get removeAdsBody => _t(<String, String>{
        'pt':
            'A loja oficial estara disponivel em breve. Por enquanto, jogue gratis com anuncios ocasionais.',
        'en':
            'The store will open soon. For now, enjoy the game free with occasional ads.',
        'es':
            'La tienda llegara pronto. Por ahora, juega gratis con anuncios.',
      });
  String get target =>
      _t(<String, String>{'pt': 'META', 'en': 'TARGET', 'es': 'META'});
  String get continueLabel => _t(
        <String, String>{'pt': 'Continuar', 'en': 'Continue', 'es': 'Continuar'},
      );
}
