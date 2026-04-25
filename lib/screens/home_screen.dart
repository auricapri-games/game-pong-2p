import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../l10n/strings.dart';
import '../widgets/gradient_background.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/secondary_pill_button.dart';
import 'gameplay_screen.dart';
import 'legal_screen.dart';
import 'level_select_screen.dart';
import 'remove_ads_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ValueNotifier<int> _bestScore = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _loadBest();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ConsentService.load();
      if (!mounted) return;
      await ConsentService.ensureConsent(context);
    });
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    _bestScore.value = prefs.getInt('pong_best_score') ?? 0;
  }

  @override
  void dispose() {
    _bestScore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Strings.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext _, BoxConstraints c) {
              final compact = c.maxHeight < 640;
              final mascotSize = compact ? 120.0 : 168.0;
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight - 32),
                  child: Column(
                    children: <Widget>[
                      const SizedBox(height: 8),
                      Image.asset(
                        'assets/sprites/mascot.png',
                        width: mascotSize,
                        height: mascotSize,
                      ),
                      const SizedBox(height: 12),
                      Image.asset(
                        'assets/sprites/title.png',
                        width: 280,
                      ),
                      const SizedBox(height: 20),
                      _BestScoreCard(
                        label: loc.bestScore,
                        notifier: _bestScore,
                      ),
                      const SizedBox(height: 28),
                      PrimaryCtaButton(
                        key: const ValueKey<String>('play_cta'),
                        label: loc.play,
                        icon: Icons.play_arrow_rounded,
                        onPressed: () => _openGameplay(context, 1),
                      ),
                      const SizedBox(height: 14),
                      SecondaryPillButton(
                        label: loc.levelSelect,
                        icon: Icons.dashboard_rounded,
                        onPressed: () => Navigator.push<void>(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const LevelSelectScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          SecondaryPillButton(
                            label: loc.settings,
                            icon: Icons.settings_rounded,
                            onPressed: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SecondaryPillButton(
                            label: loc.removeAds,
                            icon: Icons.workspace_premium_rounded,
                            onPressed: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const RemoveAdsScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SecondaryPillButton(
                            label: loc.legal,
                            icon: Icons.gavel_rounded,
                            onPressed: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const PongLegalScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _openGameplay(BuildContext context, int phase) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GameplayScreen(phase: phase),
      ),
    );
  }
}

class _BestScoreCard extends StatelessWidget {
  const _BestScoreCard({required this.label, required this.notifier});

  final String label;
  final ValueListenable<int> notifier;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: notifier,
      builder: (BuildContext _, int value, Widget? __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              AppColors.backgroundAlt,
              AppColors.background.withOpacity(0.85),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withOpacity(0.7)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.emoji_events_rounded,
                color: AppColors.primary, size: 22),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '$value',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
