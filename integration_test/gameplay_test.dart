// Integration test for Pong Local — drives the actual app from splash
// through home into a live gameplay session and asserts the simulation
// reacts to player input.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:game_pong_2p/main.dart';
import 'package:game_pong_2p/screens/gameplay_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'auricapri_consent_status': 'granted',
    });
  });

  Future<void> _bootToGameplay(WidgetTester tester) async {
    await tester.pumpWidget(const GamePong2pApp());
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    final Finder play = find.byKey(const ValueKey<String>('play_cta'));
    expect(play, findsOneWidget,
        reason: 'PLAY CTA must be visible on Home');
    await tester.tap(play);
    // GameplayScreen owns a Ticker, so pumpAndSettle would never settle —
    // use explicit pumps to advance through the route push.
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(GameplayScreen), findsOneWidget);
  }

  testWidgets('home -> gameplay: ball ticks and paddle follows the drag',
      (WidgetTester tester) async {
    await _bootToGameplay(tester);

    final Finder ball = find.byKey(const ValueKey<String>('ball'));
    final Finder playerPaddle =
        find.byKey(const ValueKey<String>('player_paddle'));
    expect(ball, findsOneWidget);
    expect(playerPaddle, findsOneWidget);

    final Rect ballBefore = tester.getRect(ball);
    final Rect paddleBefore = tester.getRect(playerPaddle);

    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 32));
    }
    final Rect ballAfter = tester.getRect(ball);
    expect(ballAfter != ballBefore, isTrue,
        reason: 'Ball must move once the ticker is running');

    final Offset center = tester.getCenter(playerPaddle);
    await tester.dragFrom(center, const Offset(140, 0));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    final Rect paddleAfter = tester.getRect(playerPaddle);
    expect(
      (paddleAfter.center.dx - paddleBefore.center.dx).abs() > 20,
      isTrue,
      reason: 'Paddle must follow the drag',
    );
  });

  testWidgets('tutorial hint fades out after first paddle drag',
      (WidgetTester tester) async {
    await _bootToGameplay(tester);

    // Tutorial hint may render in pt-BR or en — both are valid.
    expect(
      find.byWidgetPredicate((Widget w) =>
          w is Text &&
          (w.data == 'Arraste para mover a raquete' ||
              w.data == 'Drag to move the paddle' ||
              w.data == 'Arrastra para mover la pala')),
      findsOneWidget,
      reason: 'Tutorial hint must show on first frame',
    );

    final Finder paddle =
        find.byKey(const ValueKey<String>('player_paddle'));
    final Offset c = tester.getCenter(paddle);
    await tester.dragFrom(c, const Offset(60, 0));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));

    final Iterable<AnimatedOpacity> opacities = tester
        .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity));
    final bool anyZero =
        opacities.any((AnimatedOpacity o) => o.opacity == 0.0);
    expect(anyZero, isTrue,
        reason: 'Tutorial AnimatedOpacity must drop to 0 after first drag');
  });
}
