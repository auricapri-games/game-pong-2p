import 'dart:math' as math;

import 'package:auricapri_engine/auricapri_engine.dart';

import '../config/pong_params.dart';
import 'pong_move.dart';
import 'pong_state.dart';

class PongRules extends GameRules<PongParams, PongState, PongMove> {
  const PongRules();

  @override
  PongState applyMove(PongState state, PongMove move) {
    if (state.isOver && move is! PongReset) return state;
    return switch (move) {
      PongPaddleMove(:final targetX) => _movePaddle(state, targetX),
      PongTick(:final dt) => _tick(state, dt),
      PongReset() => _resetRound(state),
    };
  }

  @override
  bool isLegal(PongState state, PongMove move) => !state.isOver;

  PongState _movePaddle(PongState state, double targetX) {
    final halfPaddle = state.paddleWidth / 2;
    final clamped = targetX.clamp(halfPaddle, state.fieldWidth - halfPaddle);
    return state.copyWith(playerPaddleX: clamped);
  }

  PongState _tick(PongState state, double dt) {
    final stepped = _stepBall(state, dt);
    final scored = _resolveScoring(stepped);
    return _stepAi(scored, dt);
  }

  PongState _stepBall(PongState state, double dt) {
    var nx = state.ballX + state.ballVx * dt;
    var ny = state.ballY + state.ballVy * dt;
    var vx = state.ballVx;
    var vy = state.ballVy;

    if (nx < 0) {
      nx = -nx;
      vx = -vx;
    } else if (nx > state.fieldWidth) {
      nx = 2 * state.fieldWidth - nx;
      vx = -vx;
    }

    final playerEdge = state.fieldHeight - state.paddleHeight - 8;
    final aiEdge = state.paddleHeight + 8;
    final halfP = state.paddleWidth / 2;

    if (vy > 0 &&
        ny >= playerEdge &&
        state.ballY < playerEdge &&
        (nx - state.playerPaddleX).abs() <= halfP + 12) {
      ny = playerEdge - (ny - playerEdge);
      vy = -vy.abs();
      vx = _angleAdjust(vx, nx - state.playerPaddleX, halfP);
    } else if (vy < 0 &&
        ny <= aiEdge &&
        state.ballY > aiEdge &&
        (nx - state.aiPaddleX).abs() <= halfP + 12) {
      ny = aiEdge + (aiEdge - ny);
      vy = vy.abs();
      vx = _angleAdjust(vx, nx - state.aiPaddleX, halfP);
    }

    return state.copyWith(ballX: nx, ballY: ny, ballVx: vx, ballVy: vy);
  }

  double _angleAdjust(double vx, double offset, double halfP) {
    final speed = math.sqrt(vx * vx + 1);
    final influence = (offset / halfP).clamp(-1.0, 1.0);
    return vx + influence * speed * 60;
  }

  PongState _resolveScoring(PongState state) {
    if (state.ballY > state.fieldHeight + 20) {
      final aiScore = state.aiScore + 1;
      final won = false;
      final lost = aiScore >= state.targetScore;
      return _serveBall(
        state.copyWith(
          aiScore: aiScore,
          score: state.playerScore,
          isOver: lost,
          isWon: won,
        ),
        servingDown: false,
      );
    }
    if (state.ballY < -20) {
      final playerScore = state.playerScore + 1;
      final won = playerScore >= state.targetScore;
      return _serveBall(
        state.copyWith(
          playerScore: playerScore,
          score: playerScore,
          movesUsed: state.movesUsed + 1,
          isOver: won,
          isWon: won,
        ),
        servingDown: true,
      );
    }
    return state;
  }

  PongState _serveBall(PongState state, {required bool servingDown}) {
    final speed = 220 + state.aiSpeedFactor * 30;
    final dirY = servingDown ? 1.0 : -1.0;
    final dirX = (state.playerScore + state.aiScore).isEven ? 1.0 : -1.0;
    return state.copyWith(
      ballX: state.fieldWidth / 2,
      ballY: state.fieldHeight / 2,
      ballVx: dirX * speed * 0.6,
      ballVy: dirY * speed,
    );
  }

  PongState _stepAi(PongState state, double dt) {
    final maxStep = 220 * state.aiSpeedFactor * dt;
    final delta = state.ballX - state.aiPaddleX;
    final move = delta.abs() < maxStep ? delta : maxStep * delta.sign;
    final halfP = state.paddleWidth / 2;
    final next = (state.aiPaddleX + move)
        .clamp(halfP, state.fieldWidth - halfP);
    return state.copyWith(aiPaddleX: next);
  }

  PongState _resetRound(PongState state) {
    return state.copyWith(
      ballX: state.fieldWidth / 2,
      ballY: state.fieldHeight / 2,
      ballVx: 140,
      ballVy: 220,
      playerPaddleX: state.fieldWidth / 2,
      aiPaddleX: state.fieldWidth / 2,
      playerScore: 0,
      aiScore: 0,
      score: 0,
      movesUsed: 0,
      isOver: false,
      isWon: false,
    );
  }
}
