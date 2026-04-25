import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../l10n/strings.dart';
import '../widgets/game_card.dart';
import '../widgets/gradient_background.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/secondary_pill_button.dart';

class LevelCompleteScreen extends StatelessWidget {
  const LevelCompleteScreen({
    required this.phase,
    required this.playerScore,
    super.key,
  });

  final int phase;
  final int playerScore;

  @override
  Widget build(BuildContext context) {
    final loc = Strings.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: GameCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.6, end: 1.0),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.elasticOut,
                      builder: (BuildContext _, double s, Widget? child) =>
                          Transform.scale(scale: s, child: child),
                      child: Image.asset(
                        'assets/sprites/mascot.png',
                        width: 130,
                        height: 130,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      loc.youWin,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${loc.phase} $phase  -  $playerScore',
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 13,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryCtaButton(
                      label: loc.nextPhase,
                      icon: Icons.skip_next_rounded,
                      onPressed: () => Navigator.of(context).pop('next'),
                    ),
                    const SizedBox(height: 12),
                    SecondaryPillButton(
                      label: loc.backHome,
                      icon: Icons.home_rounded,
                      onPressed: () => Navigator.of(context).pop('home'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
