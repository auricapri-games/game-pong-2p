import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:meta/meta.dart';

@immutable
class PongState extends GameState {
  const PongState({
    required super.phase,
    required super.score,
    required super.movesUsed,
    required super.isOver,
    required super.isWon,
    required this.fieldWidth,
    required this.fieldHeight,
    required this.ballX,
    required this.ballY,
    required this.ballVx,
    required this.ballVy,
    required this.paddleWidth,
    required this.paddleHeight,
    required this.playerPaddleX,
    required this.aiPaddleX,
    required this.playerScore,
    required this.aiScore,
    required this.targetScore,
    required this.aiSpeedFactor,
  });

  final double fieldWidth;
  final double fieldHeight;

  final double ballX;
  final double ballY;
  final double ballVx;
  final double ballVy;

  final double paddleWidth;
  final double paddleHeight;
  final double playerPaddleX;
  final double aiPaddleX;

  final int playerScore;
  final int aiScore;
  final int targetScore;

  final double aiSpeedFactor;

  PongState copyWith({
    int? phase,
    int? score,
    int? movesUsed,
    bool? isOver,
    bool? isWon,
    double? fieldWidth,
    double? fieldHeight,
    double? ballX,
    double? ballY,
    double? ballVx,
    double? ballVy,
    double? paddleWidth,
    double? paddleHeight,
    double? playerPaddleX,
    double? aiPaddleX,
    int? playerScore,
    int? aiScore,
    int? targetScore,
    double? aiSpeedFactor,
  }) {
    return PongState(
      phase: phase ?? this.phase,
      score: score ?? this.score,
      movesUsed: movesUsed ?? this.movesUsed,
      isOver: isOver ?? this.isOver,
      isWon: isWon ?? this.isWon,
      fieldWidth: fieldWidth ?? this.fieldWidth,
      fieldHeight: fieldHeight ?? this.fieldHeight,
      ballX: ballX ?? this.ballX,
      ballY: ballY ?? this.ballY,
      ballVx: ballVx ?? this.ballVx,
      ballVy: ballVy ?? this.ballVy,
      paddleWidth: paddleWidth ?? this.paddleWidth,
      paddleHeight: paddleHeight ?? this.paddleHeight,
      playerPaddleX: playerPaddleX ?? this.playerPaddleX,
      aiPaddleX: aiPaddleX ?? this.aiPaddleX,
      playerScore: playerScore ?? this.playerScore,
      aiScore: aiScore ?? this.aiScore,
      targetScore: targetScore ?? this.targetScore,
      aiSpeedFactor: aiSpeedFactor ?? this.aiSpeedFactor,
    );
  }
}
