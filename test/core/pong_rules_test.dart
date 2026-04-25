import 'package:flutter_test/flutter_test.dart';
import 'package:game_pong_2p/config/pong_params.dart';
import 'package:game_pong_2p/core/pong_generator.dart';
import 'package:game_pong_2p/core/pong_move.dart';
import 'package:game_pong_2p/core/pong_rules.dart';

void main() {
  const rules = PongRules();
  const generator = PongGenerator();

  group('PongRules', () {
    test('paddle moves and clamps inside the field', () {
      final s = generator.generate(PongParams.fromPhase(1));
      final moved = rules.applyMove(s, const PongPaddleMove(20));
      expect(moved.playerPaddleX, equals(s.paddleWidth / 2));

      final farRight = rules.applyMove(s, PongPaddleMove(s.fieldWidth + 100));
      expect(
        farRight.playerPaddleX,
        equals(s.fieldWidth - s.paddleWidth / 2),
      );

      final mid = rules.applyMove(s, PongPaddleMove(s.fieldWidth / 2));
      expect(mid.playerPaddleX, closeTo(s.fieldWidth / 2, 1e-9));
    });

    test('tick advances ball position', () {
      final s = generator.generate(PongParams.fromPhase(1));
      final next = rules.applyMove(s, const PongTick(0.05));
      expect(next.ballX, isNot(equals(s.ballX)));
      expect(next.ballY, isNot(equals(s.ballY)));
    });

    test('walls bounce the ball back', () {
      final base = generator.generate(PongParams.fromPhase(1));
      final s = base.copyWith(ballX: 1, ballVx: -200);
      final bounced = rules.applyMove(s, const PongTick(0.05));
      expect(bounced.ballVx, greaterThan(0));
      expect(bounced.ballX, greaterThanOrEqualTo(0));
    });

    test('player paddle bounces ball upward', () {
      final base = generator.generate(PongParams.fromPhase(1));
      final paddleY = base.fieldHeight - base.paddleHeight - 8;
      final s = base.copyWith(
        ballX: base.playerPaddleX,
        ballY: paddleY - 4,
        ballVx: 0,
        ballVy: 200,
      );
      final hit = rules.applyMove(s, const PongTick(0.05));
      expect(hit.ballVy, lessThan(0));
    });

    test('ai paddle bounces ball downward', () {
      final base = generator.generate(PongParams.fromPhase(1));
      final aiY = base.paddleHeight + 8;
      final s = base.copyWith(
        ballX: base.aiPaddleX,
        ballY: aiY + 4,
        ballVx: 0,
        ballVy: -200,
      );
      final hit = rules.applyMove(s, const PongTick(0.05));
      expect(hit.ballVy, greaterThan(0));
    });

    test('ball off bottom: cpu scores and ball is re-served', () {
      final base = generator.generate(PongParams.fromPhase(1));
      final s = base.copyWith(ballY: base.fieldHeight + 100, ballVy: 200);
      final next = rules.applyMove(s, const PongTick(0.001));
      expect(next.aiScore, equals(1));
      expect(next.ballY, closeTo(base.fieldHeight / 2, 1));
    });

    test('ball off top: player scores; reaching target ends the match', () {
      final base = generator.generate(PongParams.fromPhase(1));
      final almostWon = base.copyWith(
        ballY: -100,
        ballVy: -200,
        playerScore: base.targetScore - 1,
      );
      final next = rules.applyMove(almostWon, const PongTick(0.001));
      expect(next.playerScore, equals(base.targetScore));
      expect(next.isOver, isTrue);
      expect(next.isWon, isTrue);
      expect(next.isLost, isFalse);
    });

    test('isOver short-circuits non-reset moves', () {
      final base = generator.generate(PongParams.fromPhase(1));
      final over = base.copyWith(isOver: true);
      final tick = rules.applyMove(over, const PongTick(0.05));
      expect(tick, same(over));
      final move = rules.applyMove(over, const PongPaddleMove(80));
      expect(move, same(over));
    });

    test('reset returns a fresh round', () {
      final base = generator.generate(PongParams.fromPhase(1));
      final dirty = base.copyWith(
        playerScore: 4,
        aiScore: 4,
        isOver: true,
        isWon: false,
      );
      final reset = rules.applyMove(dirty, const PongReset());
      expect(reset.playerScore, equals(0));
      expect(reset.aiScore, equals(0));
      expect(reset.isOver, isFalse);
    });

    test('isLegal is false once the match is over', () {
      final base = generator.generate(PongParams.fromPhase(1));
      expect(rules.isLegal(base, const PongTick(0.05)), isTrue);
      expect(
        rules.isLegal(base.copyWith(isOver: true), const PongTick(0.05)),
        isFalse,
      );
    });

    test('ai paddle tracks the ball over time', () {
      final base = generator.generate(PongParams.fromPhase(1));
      final s = base.copyWith(
        ballX: base.fieldWidth - 10,
        ballY: base.fieldHeight / 2,
      );
      var current = s;
      for (var i = 0; i < 30; i++) {
        current = rules.applyMove(current, const PongTick(0.03));
      }
      expect(current.aiPaddleX, greaterThan(base.aiPaddleX));
    });
  });

  group('PongGenerator', () {
    test('produces a deterministic state for the same seed', () {
      final a = generator.generate(PongParams.fromPhase(3));
      final b = generator.generate(PongParams.fromPhase(3));
      expect(a.ballX, equals(b.ballX));
      expect(a.ballVx, equals(b.ballVx));
      expect(a.targetScore, equals(b.targetScore));
    });

    test('validateSolvable rejects malformed configs', () {
      final s = generator.generate(PongParams.fromPhase(1));
      expect(generator.validateSolvable(s), isTrue);
      expect(
        generator.validateSolvable(s.copyWith(fieldWidth: 0)),
        isFalse,
      );
      expect(
        generator.validateSolvable(s.copyWith(targetScore: 0)),
        isFalse,
      );
    });

    test('1000 phases generate playable states', () {
      for (var phase = 1; phase <= 1000; phase++) {
        final s = generator.generate(PongParams.fromPhase(phase));
        expect(generator.validateSolvable(s), isTrue,
            reason: 'phase=$phase should be solvable');
        expect(s.paddleWidth, greaterThan(0));
        expect(s.targetScore, greaterThan(0));
      }
    });
  });

  group('PongState.copyWith', () {
    test('is identity when no fields are passed', () {
      final s = generator.generate(PongParams.fromPhase(2));
      final c = s.copyWith();
      expect(c.phase, s.phase);
      expect(c.ballX, s.ballX);
      expect(c.targetScore, s.targetScore);
    });
  });
}
