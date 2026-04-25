import 'package:flutter_test/flutter_test.dart';
import 'package:game_pong_2p/config/pong_params.dart';

void main() {
  group('PongParams.fromPhase', () {
    test('phase floor is 1', () {
      final p = PongParams.fromPhase(0);
      expect(p.phase, equals(1));
    });

    test('paddle gets narrower as phase increases', () {
      final easy = PongParams.fromPhase(1);
      final hard = PongParams.fromPhase(15);
      expect(hard.paddleWidth, lessThan(easy.paddleWidth));
      expect(hard.paddleWidth, greaterThanOrEqualTo(60));
    });

    test('ball speeds up with phase but is capped', () {
      final easy = PongParams.fromPhase(1);
      final mid = PongParams.fromPhase(8);
      final cap = PongParams.fromPhase(99);
      expect(mid.ballBaseSpeed, greaterThan(easy.ballBaseSpeed));
      expect(cap.ballBaseSpeed, lessThanOrEqualTo(540));
    });

    test('ai speed factor stays under 1.0', () {
      for (var p = 1; p <= 50; p++) {
        expect(PongParams.fromPhase(p).aiSpeedFactor, lessThan(1.0));
      }
    });

    test('explicit seed overrides the default', () {
      final a = PongParams.fromPhase(3);
      final b = PongParams.fromPhase(3, seed: 99);
      expect(a.seed, isNot(equals(b.seed)));
    });

    test('equality and hashCode honour all fields', () {
      final a = PongParams.fromPhase(2);
      final b = PongParams.fromPhase(2);
      final c = PongParams.fromPhase(3);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a, isNot(equals('not params')));
    });
  });
}
