import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../l10n/strings.dart';
import '../widgets/gradient_background.dart';
import 'legal_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ValueNotifier<bool> _sound = ValueNotifier<bool>(true);
  final ValueNotifier<bool> _vibrate = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _sound.value = prefs.getBool('pong_sound') ?? true;
    _vibrate.value = prefs.getBool('pong_vibrate') ?? true;
  }

  Future<void> _persist(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  void dispose() {
    _sound.dispose();
    _vibrate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Strings.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              _Header(title: loc.settings),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  children: <Widget>[
                    ValueListenableBuilder<bool>(
                      valueListenable: _sound,
                      builder: (BuildContext _, bool v, Widget? __) =>
                          _ToggleTile(
                        title: loc.sound,
                        icon: Icons.volume_up_rounded,
                        value: v,
                        onChanged: (bool nv) {
                          _sound.value = nv;
                          _persist('pong_sound', nv);
                        },
                      ),
                    ),
                    ValueListenableBuilder<bool>(
                      valueListenable: _vibrate,
                      builder: (BuildContext _, bool v, Widget? __) =>
                          _ToggleTile(
                        title: loc.vibrations,
                        icon: Icons.vibration_rounded,
                        value: v,
                        onChanged: (bool nv) {
                          _vibrate.value = nv;
                          _persist('pong_vibrate', nv);
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    const LocalStorageNotice(),
                    LegalLink(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PongLegalScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.text),
          ),
          const SizedBox(width: 4),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.title,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.backgroundAlt.withOpacity(0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.4)),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
