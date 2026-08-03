import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/challenge_logic.dart';
import '../../core/utils/reward_logic.dart';
import '../../core/widgets/carrot_chip.dart';
import '../../core/widgets/meadow_background.dart';
import '../../core/widgets/rabbit_avatar.dart';
import '../../data/models/challenge.dart';
import '../../data/providers.dart';

class RabbitScreen extends ConsumerStatefulWidget {
  const RabbitScreen({super.key});

  @override
  ConsumerState<RabbitScreen> createState() => _RabbitScreenState();
}

class _RabbitScreenState extends ConsumerState<RabbitScreen> {
  bool _bounce = false;
  bool _feeding = false;

  Future<void> _feed() async {
    if (_feeding) return;
    setState(() => _feeding = true);
    final ok = await ref.read(habitControllerProvider).feedCompanion();
    if (!mounted) return;
    if (ok) {
      setState(() => _bounce = true);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (mounted) setState(() => _bounce = false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Need ${AppConstants.feedCost} carrots to feed your rabbit.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    if (mounted) setState(() => _feeding = false);
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return MeadowBackground(
      child: SafeArea(
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (profile) {
            final mood = rabbitMoodLabel(profile.rabbitHunger, profile.rabbitHappiness);
            final stage = rabbitStageForFeeds(profile.totalFeeds);
            final happy = profile.rabbitHappiness >= 45 && profile.rabbitHunger < 70;
            final canFeed = profile.carrots >= AppConstants.feedCost;

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Habbit',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                color: HabbitColors.meadowDeep,
                              ),
                        ),
                      ),
                      CarrotChip(count: profile.carrots),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${stage.label} · ${profile.totalFeeds} feeds',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: HabbitColors.inkMuted,
                        ),
                  ),
                  const Spacer(),
                  Center(
                    child: RabbitAvatar(
                      size: 240 * stage.avatarScale,
                      happy: happy,
                      bounce: _bounce,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    mood,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stage.blurb,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: HabbitColors.inkMuted,
                        ),
                  ),
                  const SizedBox(height: 20),
                  _StatBar(
                    label: 'Hunger',
                    value: profile.rabbitHunger / 100,
                    color: HabbitColors.carrot,
                  ),
                  const SizedBox(height: 10),
                  _StatBar(
                    label: 'Happiness',
                    value: profile.rabbitHappiness / 100,
                    color: HabbitColors.meadow,
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: canFeed && !_feeding ? _feed : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: HabbitColors.carrot,
                      disabledBackgroundColor: HabbitColors.carrot.withValues(alpha: 0.35),
                    ),
                    child: Text(
                      _feeding
                          ? 'Feeding…'
                          : 'Feed rabbit (${AppConstants.feedCost} carrots)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Grow through stages by feeding — Hatchling → Youngster → Meadow → Legend.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: HabbitColors.inkMuted,
                        ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            Text('${(value * 100).round()}%'),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: value.clamp(0, 1),
            minHeight: 10,
            backgroundColor: Colors.white.withValues(alpha: 0.55),
            color: color,
          ),
        ),
      ],
    );
  }
}
