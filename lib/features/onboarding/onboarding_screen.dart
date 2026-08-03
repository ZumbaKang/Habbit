import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/meadow_background.dart';
import '../../core/widgets/rabbit_avatar.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefsOnboardedKey, true);
    if (!mounted) return;
    context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: MeadowBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 1),
                  Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: textTheme.displayMedium?.copyWith(
                      color: HabbitColors.meadowDeep,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Grow tiny habits. Feed your rabbit.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(color: HabbitColors.inkMuted),
                  ),
                  const SizedBox(height: 28),
                  const Center(child: RabbitAvatar(size: 220)),
                  const Spacer(flex: 2),
                  FilledButton(
                    onPressed: _start,
                    child: const Text('Start hopping'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Complete habits to earn carrots for feeding and clovers for shop, dating, and arena play.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(color: HabbitColors.inkMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
