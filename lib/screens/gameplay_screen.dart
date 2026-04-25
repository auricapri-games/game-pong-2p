import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/pong_state.dart';
import '../ds/app_colors.dart';
import '../l10n/strings.dart';
import '../widgets/pong_controller.dart';
import '../widgets/score_chip.dart';
import 'game_over_screen.dart';
import 'level_complete_screen.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({required this.phase, super.key});

  final int phase;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with SingleTickerProviderStateMixin {
  late final PongController _controller;
  final ValueNotifier<bool> _hasInteracted = ValueNotifier<bool>(false);
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    _controller =
        PongController(phase: widget.phase, vsync: this)..addListener(_watch);
  }

  void _onPaddle(double x) {
    if (!_hasInteracted.value) {
      _hasInteracted.value = true;
    }
    _controller.movePaddleTo(x);
  }

  void _watch() {
    if (_navigating) return;
    final s = _controller.state;
    if (!s.isOver) return;
    _navigating = true;
    _controller.togglePause();
    _saveBest(s.playerScore);
    final route = MaterialPageRoute<String?>(
      builder: (_) => s.isWon
          ? LevelCompleteScreen(
              phase: widget.phase, playerScore: s.playerScore)
          : GameOverScreen(
              phase: widget.phase,
              playerScore: s.playerScore,
              cpuScore: s.aiScore,
            ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final action = await Navigator.of(context).pushReplacement(route);
      if (!mounted) return;
      if (action == 'next') {
        _navigating = false;
        _controller
          ..advancePhase()
          ..togglePause();
      } else if (action == 'retry') {
        _navigating = false;
        _controller
          ..resetMatch()
          ..togglePause();
      }
    });
  }

  Future<void> _saveBest(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final prev = prefs.getInt('pong_best_score') ?? 0;
    if (score > prev) {
      await prefs.setInt('pong_best_score', score);
    }
  }

  @override
  void dispose() {
    _hasInteracted.dispose();
    _controller
      ..removeListener(_watch)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Strings.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext _, Widget? __) {
            final state = _controller.state;
            return _PongLayout(
              state: state,
              loc: loc,
              paused: _controller.paused,
              hasInteracted: _hasInteracted,
              onPaddle: _onPaddle,
              onPause: _controller.togglePause,
              onBack: () => Navigator.of(context).pop(),
            );
          },
        ),
      ),
    );
  }
}

class _PongLayout extends StatelessWidget {
  const _PongLayout({
    required this.state,
    required this.loc,
    required this.paused,
    required this.hasInteracted,
    required this.onPaddle,
    required this.onPause,
    required this.onBack,
  });

  final PongState state;
  final Strings loc;
  final bool paused;
  final ValueListenable<bool> hasInteracted;
  final ValueChanged<double> onPaddle;
  final VoidCallback onPause;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Row(
            children: <Widget>[
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppColors.text),
              ),
              const Spacer(),
              ScoreChip(
                  label: loc.cpu, value: state.aiScore, highlight: false),
              const SizedBox(width: 10),
              ScoreChip(
                label: loc.you,
                value: state.playerScore,
                highlight: true,
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: onPause,
                icon: Icon(
                  paused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_circle_filled_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '${loc.phase} ${state.phase}',
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                '${loc.target} ${state.targetScore}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: _PongField(
                state: state,
                paused: paused,
                hint: loc.tapToMove,
                pausedLabel: loc.resume,
                hasInteracted: hasInteracted,
                onPaddle: onPaddle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PongField extends StatelessWidget {
  const _PongField({
    required this.state,
    required this.paused,
    required this.hint,
    required this.pausedLabel,
    required this.hasInteracted,
    required this.onPaddle,
  });

  final PongState state;
  final bool paused;
  final String hint;
  final String pausedLabel;
  final ValueListenable<bool> hasInteracted;
  final ValueChanged<double> onPaddle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext _, BoxConstraints box) {
        final scaleX = box.maxWidth / state.fieldWidth;
        final scaleY = box.maxHeight / state.fieldHeight;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanUpdate: (DragUpdateDetails d) =>
              onPaddle(d.localPosition.dx / scaleX),
          onPanStart: (DragStartDetails d) =>
              onPaddle(d.localPosition.dx / scaleX),
          onTapDown: (TapDownDetails d) =>
              onPaddle(d.localPosition.dx / scaleX),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: Image.asset(
                  'assets/sprites/bg.png',
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                key: const ValueKey<String>('ai_paddle'),
                left: state.aiPaddleX * scaleX -
                    (state.paddleWidth * scaleX) / 2,
                top: 8,
                width: state.paddleWidth * scaleX,
                height: state.paddleHeight * scaleY * 1.6,
                child: Image.asset(
                  'assets/sprites/paddle.png',
                  fit: BoxFit.fill,
                  color: AppColors.text.withOpacity(0.9),
                  colorBlendMode: BlendMode.modulate,
                ),
              ),
              Positioned(
                key: const ValueKey<String>('player_paddle'),
                left: state.playerPaddleX * scaleX -
                    (state.paddleWidth * scaleX) / 2,
                bottom: 8,
                width: state.paddleWidth * scaleX,
                height: state.paddleHeight * scaleY * 1.6,
                child: Image.asset(
                  'assets/sprites/paddle.png',
                  fit: BoxFit.fill,
                ),
              ),
              Positioned(
                key: const ValueKey<String>('ball'),
                left: state.ballX * scaleX - 14,
                top: state.ballY * scaleY - 14,
                width: 28,
                height: 28,
                child: Image.asset('assets/sprites/ball.png'),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 14,
                child: Center(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: hasInteracted,
                    builder: (BuildContext _, bool interacted, Widget? __) {
                      return AnimatedOpacity(
                        opacity: interacted ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 350),
                        child: IgnorePointer(
                          ignoring: interacted,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              hint,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 9,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (paused)
                Positioned.fill(
                  child: ColoredBox(
                    color: const Color(0xCC0F380F),
                    child: Center(
                      child: Text(
                        pausedLabel,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
