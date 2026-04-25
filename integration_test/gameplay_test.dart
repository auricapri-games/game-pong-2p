// Real gameplay integration test — drives the live app with no mocks.
//
// Flow:
//   pumpWidget -> advance simulated time past the splash auto-nav ->
//   tap PLAY on home -> verify GameplayScreen mounted ->
//   advance Ticker frames -> drag paddle -> assert ball + paddle moved.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:game_pong_2p/main.dart';
import 'package:game_pong_2p/screens/gameplay_screen.dart';

Future<void> _settleSafely(WidgetTester tester, {int frames = 6}) async {
  // Avoids pumpAndSettle: the gameplay Ticker never goes idle, so settling
  // would deadlock. Pump a small fixed number of frames instead.
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 30));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home -> play -> paddle and ball respond', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'auricapri_consent_status': 'granted',
    });

    await tester.pumpWidget(const GamePong2pApp());

    // Splash auto-navigates after ~1700ms via a real Timer.
    await tester.pump(const Duration(milliseconds: 1800));
    await _settleSafely(tester);
    // Drain the home post-frame callbacks (best-score load, consent check).
    await tester.pump(const Duration(milliseconds: 100));
    await _settleSafely(tester);

    expect(find.text('JOGAR'), findsOneWidget,
        reason: 'home screen should render the play CTA');

    await tester.tap(find.byKey(const ValueKey<String>('play_cta')));
    // Navigation runs over a few frames.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }

    expect(find.byType(GameplayScreen), findsOneWidget);

    final ballFinder = find.byKey(const ValueKey<String>('ball'));
    final paddleFinder =
        find.byKey(const ValueKey<String>('player_paddle'));
    expect(ballFinder, findsOneWidget);
    expect(paddleFinder, findsOneWidget);

    final ballRect0 = tester.getRect(ballFinder);
    final paddleRect0 = tester.getRect(paddleFinder);

    // Advance physics via real ticker steps.
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    await tester.dragFrom(paddleRect0.center, const Offset(-90, 0));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    final ballRect1 = tester.getRect(ballFinder);
    final paddleRect1 = tester.getRect(paddleFinder);

    expect(
      paddleRect1.left,
      lessThan(paddleRect0.left),
      reason: 'paddle should move left after a leftward drag',
    );
    expect(
      ballRect1.center == ballRect0.center,
      isFalse,
      reason: 'ball should move while ticker is running',
    );

    expect(find.text('VOCE'), findsOneWidget);
    expect(find.text('CPU'), findsOneWidget);

    // Replace the tree so the controller and its Ticker are disposed.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
