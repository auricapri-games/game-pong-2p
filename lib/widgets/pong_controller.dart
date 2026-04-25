import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../config/pong_params.dart';
import '../core/pong_generator.dart';
import '../core/pong_move.dart';
import '../core/pong_rules.dart';
import '../core/pong_state.dart';

/// Drives Pong physics through the engine's pure rules layer.
///
/// Outside `lib/core/` because it ties the immutable rules engine to a
/// `Ticker`, persists best score, and is meant to live next to widgets.
class PongController extends ChangeNotifier {
  PongController({required int phase, TickerProvider? vsync}) {
    _phase = phase;
    _params = PongParams.fromPhase(phase);
    _state = const PongGenerator().generate(_params);
    if (vsync != null) {
      _ticker = vsync.createTicker(_onTick)..start();
    }
  }

  static const PongRules _rules = PongRules();

  late int _phase;
  late PongParams _params;
  late PongState _state;
  Ticker? _ticker;
  Duration _lastTick = Duration.zero;
  bool _paused = false;

  PongState get state => _state;
  PongParams get params => _params;
  bool get paused => _paused;
  int get phase => _phase;

  /// Used by tests to step physics manually without a real Ticker.
  void manualTick(double dt) {
    _state = _rules.applyMove(_state, PongTick(dt));
    notifyListeners();
  }

  void movePaddleTo(double targetX) {
    _state = _rules.applyMove(_state, PongPaddleMove(targetX));
    notifyListeners();
  }

  void togglePause() {
    _paused = !_paused;
    notifyListeners();
  }

  void resetMatch() {
    _state = _rules.applyMove(_state, const PongReset());
    notifyListeners();
  }

  void advancePhase() {
    _phase += 1;
    _params = PongParams.fromPhase(_phase);
    _state = const PongGenerator().generate(_params);
    notifyListeners();
  }

  void _onTick(Duration elapsed) {
    if (_paused || _state.isOver) {
      _lastTick = elapsed;
      return;
    }
    final dtMs = (elapsed - _lastTick).inMilliseconds;
    _lastTick = elapsed;
    final dt = (dtMs <= 0 ? 16 : dtMs) / 1000.0;
    _state = _rules.applyMove(_state, PongTick(dt.clamp(0.001, 0.05)));
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }
}
