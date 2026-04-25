import 'package:meta/meta.dart';

/// Sealed-style hierarchy for Pong inputs. The rules engine accepts either
/// a discrete paddle move or a physics tick.
@immutable
sealed class PongMove {
  const PongMove();
}

class PongPaddleMove extends PongMove {
  const PongPaddleMove(this.targetX);

  /// Absolute X position (in field coords) the player wants their paddle
  /// centered on. Will be clamped by the rules engine.
  final double targetX;
}

class PongTick extends PongMove {
  const PongTick(this.dt);

  /// Elapsed seconds since the last tick.
  final double dt;
}

class PongReset extends PongMove {
  const PongReset();
}
