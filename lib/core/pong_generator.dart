import 'package:auricapri_engine/auricapri_engine.dart';

import '../config/pong_params.dart';
import 'pong_state.dart';

class PongGenerator extends LevelGenerator<PongParams, PongState> {
  const PongGenerator();

  @override
  PongState generate(PongParams params) {
    final fw = params.fieldWidth;
    final fh = params.fieldHeight;
    final rng = SeededRandom(params.seed);
    final initialDirX = rng.nextBool() ? 1.0 : -1.0;
    final speed = params.ballBaseSpeed;
    return PongState(
      phase: params.phase,
      score: 0,
      movesUsed: 0,
      isOver: false,
      isWon: false,
      fieldWidth: fw,
      fieldHeight: fh,
      ballX: fw / 2,
      ballY: fh / 2,
      ballVx: initialDirX * speed * 0.55,
      ballVy: speed,
      paddleWidth: params.paddleWidth,
      paddleHeight: params.paddleHeight,
      playerPaddleX: fw / 2,
      aiPaddleX: fw / 2,
      playerScore: 0,
      aiScore: 0,
      targetScore: params.targetScore,
      aiSpeedFactor: params.aiSpeedFactor,
    );
  }

  @override
  bool validateSolvable(PongState state) =>
      state.fieldWidth > 0 &&
      state.fieldHeight > 0 &&
      state.targetScore > 0 &&
      state.aiSpeedFactor < 1.05;
}
