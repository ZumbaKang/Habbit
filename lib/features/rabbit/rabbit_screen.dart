import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/challenge_logic.dart';
import '../../core/utils/reward_logic.dart';
import '../../core/utils/rpg_logic.dart';
import '../../core/widgets/level_up_stat_sheet.dart';
import '../../core/widgets/meadow_background.dart';
import '../../core/widgets/rabbit_avatar.dart';
import '../../core/widgets/wallet_chips.dart';
import '../../data/models/challenge.dart';
import '../../data/models/rabbit.dart';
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
    final rabbitAsync = ref.watch(activeRabbitProvider);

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
            final rabbit = rabbitAsync.asData?.value;

            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        rabbit?.name ?? 'Habbit',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: HabbitColors.meadowDeep,
                            ),
                      ),
                    ),
                    WalletChips(carrots: profile.carrots, clovers: profile.clovers, compact: true),
                  ],
                ),
                Text(
                  '${stage.label} · Lv ${rabbit?.level ?? 1} · Gen ${rabbit?.generation ?? 1}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: HabbitColors.inkMuted,
                      ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: RabbitAvatar(
                    size: 200 * stage.avatarScale,
                    happy: happy,
                    bounce: _bounce,
                    loadout: rabbit?.loadout ?? const RabbitLoadout(),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  mood,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (rabbit != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'XP ${rabbit.xp}/${xpToNextLevel(rabbit.level)}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: HabbitColors.inkMuted,
                        ),
                  ),
                  const SizedBox(height: 14),
                  _StatGrid(stats: rabbit.stats),
                  if (rabbit.pendingStatPoints > 0) ...[
                    const SizedBox(height: 10),
                    FilledButton.tonal(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final kind = await showLevelUpStatSheet(
                          context,
                          rabbitName: rabbit.name,
                          pendingPoints: rabbit.pendingStatPoints,
                        );
                        if (kind == null || !mounted) return;
                        final msg =
                            await ref.read(rpgControllerProvider).assignBonusStat(kind);
                        if (!mounted) return;
                        messenger.showSnackBar(
                          SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
                        );
                      },
                      child: Text(
                        'Assign bonus stat (${rabbit.pendingStatPoints})',
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 14),
                _CareBar(label: 'Hunger', value: profile.rabbitHunger / 100, color: HabbitColors.carrot),
                const SizedBox(height: 8),
                _CareBar(label: 'Happiness', value: profile.rabbitHappiness / 100, color: HabbitColors.meadow),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: canFeed && !_feeding ? _feed : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: HabbitColors.carrot,
                    disabledBackgroundColor: HabbitColors.carrot.withValues(alpha: 0.35),
                  ),
                  child: Text(
                    _feeding ? 'Feeding…' : 'Feed rabbit (${AppConstants.feedCost} carrots)',
                  ),
                ),
                const SizedBox(height: 18),
                Text('Play', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                _HubButton(
                  title: 'Clover Shop',
                  subtitle: 'Spend clovers on fur, hats, and accessories',
                  onTap: () => context.push('/rabbit/store'),
                ),
                _HubButton(
                  title: 'Adventures',
                  subtitle: 'Spend clovers for loot and XP',
                  onTap: () => context.push('/rabbit/adventures'),
                ),
                _HubButton(
                  title: 'Meadow Meet',
                  subtitle: 'Date NPCs and breed new rabbits',
                  onTap: () => context.push('/rabbit/dating'),
                ),
                _HubButton(
                  title: 'Arena PvP',
                  subtitle: 'Entry fee in clovers — challenge others',
                  onTap: () => context.push('/rabbit/arena'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});
  final RabbitStats stats;

  @override
  Widget build(BuildContext context) {
    Widget cell(String label, int value) {
      return Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text('$value', style: Theme.of(context).textTheme.titleLarge),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        cell('Power', stats.power),
        cell('Speed', stats.speed),
        cell('Charm', stats.charm),
        cell('Luck', stats.luck),
      ],
    );
  }
}

class _CareBar extends StatelessWidget {
  const _CareBar({required this.label, required this.value, required this.color});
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

class _HubButton extends StatelessWidget {
  const _HubButton({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: HabbitColors.inkMuted,
                            ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
