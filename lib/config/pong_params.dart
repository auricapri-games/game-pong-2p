import 'package:auricapri_engine/auricapri_engine.dart';

class PongParams extends LevelParams {
  const PongParams({
    required super.phase,
    required super.seed,
    required this.fieldWidth,
    required this.fieldHeight,
    required this.paddleWidth,
    required this.paddleHeight,
    required this.ballBaseSpeed,
    required this.targetScore,
    required this.aiSpeedFactor,
  });

  factory PongParams.fromPhase(int phase, {int? seed}) {
    final p = phase < 1 ? 1 : phase;
    return PongParams(
      phase: p,
      seed: seed ?? p,
      fieldWidth: 360,
      fieldHeight: 600,
      paddleWidth: (110 - (p ~/ 2) * 4).clamp(60, 110).toDouble(),
      paddleHeight: 18,
      ballBaseSpeed: (240 + (p - 1) * 18).clamp(240, 540).toDouble(),
      targetScore: 5 + (p ~/ 4),
      aiSpeedFactor: (0.55 + (p - 1) * 0.05).clamp(0.55, 0.95).toDouble(),
    );
  }

  final double fieldWidth;
  final double fieldHeight;
  final double paddleWidth;
  final double paddleHeight;
  final double ballBaseSpeed;
  final int targetScore;
  final double aiSpeedFactor;

  @override
  bool operator ==(Object other) =>
      other is PongParams &&
      other.phase == phase &&
      other.seed == seed &&
      other.fieldWidth == fieldWidth &&
      other.fieldHeight == fieldHeight &&
      other.paddleWidth == paddleWidth &&
      other.paddleHeight == paddleHeight &&
      other.ballBaseSpeed == ballBaseSpeed &&
      other.targetScore == targetScore &&
      other.aiSpeedFactor == aiSpeedFactor;

  @override
  int get hashCode => Object.hash(
        phase,
        seed,
        fieldWidth,
        fieldHeight,
        paddleWidth,
        paddleHeight,
        ballBaseSpeed,
        targetScore,
        aiSpeedFactor,
      );
}
