import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/meadow_background.dart';
import '../../core/widgets/wallet_chips.dart';
import '../../data/models/challenge.dart';
import '../../data/providers.dart';

class ChallengesScreen extends ConsumerStatefulWidget {
  const ChallengesScreen({super.key});

  @override
  ConsumerState<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends ConsumerState<ChallengesScreen> {
  String? _banner;
  final _stepsController = TextEditingController();
  final Set<String> _claimingIds = {};
  bool _claimingAll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    final message = await ref.read(habitControllerProvider).maybeGrantComebackBonus();
    if (!mounted) return;
    if (message != null) setState(() => _banner = message);
    final day = ref.read(todayLogProvider).asData?.value;
    if (day != null) {
      _stepsController.text = day.steps == 0 ? '' : '${day.steps}';
    }
  }

  @override
  void dispose() {
    _stepsController.dispose();
    super.dispose();
  }

  Future<void> _saveSteps(int steps) async {
    await ref.read(habitControllerProvider).setTodaySteps(steps);
    if (!mounted) return;
    setState(() => _banner = steps >= AppConstants.dailyStepGoal
        ? '10k crushed — claim your challenge reward!'
        : 'Steps logged: $steps');
  }

  Future<void> _claim(ChallengeInstance challenge) async {
    if (_claimingIds.contains(challenge.id) || _claimingAll) return;
    setState(() => _claimingIds.add(challenge.id));
    final msg = await ref.read(habitControllerProvider).claimChallenge(challenge);
    if (!mounted) return;
    setState(() {
      _claimingIds.remove(challenge.id);
      _banner = msg;
    });
  }

  Future<void> _claimAll() async {
    if (_claimingAll) return;
    setState(() => _claimingAll = true);
    final msg = await ref.read(habitControllerProvider).claimAllChallenges();
    if (!mounted) return;
    setState(() {
      _claimingAll = false;
      _banner = msg;
    });
  }

  @override
  Widget build(BuildContext context) {
    final boardAsync = ref.watch(challengeBoardProvider);
    final profileAsync = ref.watch(profileProvider);
    final dayAsync = ref.watch(todayLogProvider);

    ref.listen(todayLogProvider, (_, next) {
      final steps = next.asData?.value.steps;
      if (steps != null && _stepsController.text.isEmpty && steps > 0) {
        _stepsController.text = '$steps';
      }
    });

    final claimableCount =
        boardAsync.asData?.value.where((c) => c.claimable).length ?? 0;

    return MeadowBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Challenges',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: HabbitColors.meadowDeep,
                        ),
                  ),
                ),
                profileAsync.when(
                  data: (p) => WalletChips(carrots: p.carrots, clovers: p.clovers, compact: true),
                  loading: () => const WalletChips(carrots: 0, clovers: 0, compact: true),
                  error: (_, __) => const WalletChips(carrots: 0, clovers: 0, compact: true),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Daily quests, weekly streaks of effort, and seasonal arcs — claim clovers for the play economy.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: HabbitColors.inkMuted,
                  ),
            ),
            if (_banner != null) ...[
              const SizedBox(height: 12),
              _Banner(text: _banner!),
            ],
            if (claimableCount > 0) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _claimingAll ? null : _claimAll,
                style: FilledButton.styleFrom(backgroundColor: HabbitColors.carrot),
                icon: _claimingAll
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.playlist_add_check_rounded),
                label: Text(
                  _claimingAll
                      ? 'Claiming…'
                      : 'Claim all ($claimableCount)',
                ),
              ),
            ],
            const SizedBox(height: 18),
            _StepsCard(
              controller: _stepsController,
              currentSteps: dayAsync.asData?.value.steps ?? 0,
              onQuick: _saveSteps,
              onSave: () {
                final parsed = int.tryParse(_stepsController.text.trim()) ?? 0;
                _saveSteps(parsed);
              },
            ),
            const SizedBox(height: 14),
            _ShieldCard(
              shields: profileAsync.asData?.value.streakShields ?? 0,
              clovers: profileAsync.asData?.value.clovers ?? 0,
              onBuy: () async {
                final ok = await ref.read(habitControllerProvider).buyShield();
                if (!mounted) return;
                setState(() {
                  _banner = ok
                      ? 'Shield ready — use it after a missed day'
                      : 'Need ${AppConstants.streakShieldCost} clovers for a shield';
                });
              },
              onUse: () async {
                final ok = await ref.read(habitControllerProvider).useShieldOnMissedDay();
                if (!mounted) return;
                setState(() {
                  _banner = ok
                      ? 'Yesterday protected. Your streaks stay warm.'
                      : 'No shield to use, or yesterday already protected';
                });
              },
            ),
            const SizedBox(height: 20),
            boardAsync.when(
              skipLoadingOnReload: true,
              skipLoadingOnRefresh: true,
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text('Could not load challenges: $e'),
              data: (items) {
                final daily = items.where((c) => c.definition.cadence == ChallengeCadence.daily);
                final weekly = items.where((c) => c.definition.cadence == ChallengeCadence.weekly);
                final seasonal =
                    items.where((c) => c.definition.cadence == ChallengeCadence.seasonal);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SectionTitle(title: 'Daily', subtitle: 'Fresh every morning'),
                    ...daily.map(
                      (c) => _ChallengeTile(
                        challenge: c,
                        claiming: _claimingIds.contains(c.id) || _claimingAll,
                        onClaim: () => _claim(c),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionTitle(title: 'Weekly', subtitle: 'Build a rhythm'),
                    ...weekly.map(
                      (c) => _ChallengeTile(
                        challenge: c,
                        claiming: _claimingIds.contains(c.id) || _claimingAll,
                        onClaim: () => _claim(c),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionTitle(
                      title: 'Seasonal',
                      subtitle: seasonal.isEmpty ? '' : seasonal.first.periodLabel,
                    ),
                    ...seasonal.map(
                      (c) => _ChallengeTile(
                        challenge: c,
                        claiming: _claimingIds.contains(c.id) || _claimingAll,
                        onClaim: () => _claim(c),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: HabbitColors.carrot.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HabbitColors.carrot.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: HabbitColors.carrotDeep,
            ),
      ),
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard({
    required this.controller,
    required this.currentSteps,
    required this.onQuick,
    required this.onSave,
  });

  final TextEditingController controller;
  final int currentSteps;
  final ValueChanged<int> onQuick;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final ratio = (currentSteps / AppConstants.dailyStepGoal).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('10,000 steps', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'The classic hook: one clear movement target. Log steps from your watch, phone, or a rough count.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: HabbitColors.inkMuted),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: HabbitColors.leafWash,
              color: HabbitColors.meadowDeep,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$currentSteps / ${AppConstants.dailyStepGoal}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: HabbitColors.meadowDeep),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Steps today',
              hintText: 'e.g. 8420',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in const [3000, 6000, 8000, 10000])
                ActionChip(
                  label: Text('${n ~/ 1000}k'),
                  onPressed: () {
                    controller.text = '$n';
                    onQuick(n);
                  },
                ),
              FilledButton(onPressed: onSave, child: const Text('Save steps')),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShieldCard extends StatelessWidget {
  const _ShieldCard({
    required this.shields,
    required this.clovers,
    required this.onBuy,
    required this.onUse,
  });

  final int shields;
  final int clovers;
  final VoidCallback onBuy;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Streak shields', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Missed yesterday? Spend a shield to keep streaks warm. Cost: ${AppConstants.streakShieldCost} clovers.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: HabbitColors.inkMuted),
          ),
          const SizedBox(height: 10),
          Text(
            'Owned: $shields   ·   Wallet: $clovers clovers',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onBuy,
                  child: const Text('Buy shield'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: shields > 0 ? onUse : null,
                  child: const Text('Protect yesterday'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: HabbitColors.inkMuted),
            ),
        ],
      ),
    );
  }
}

class _ChallengeTile extends StatelessWidget {
  const _ChallengeTile({
    required this.challenge,
    required this.onClaim,
    required this.claiming,
  });

  final ChallengeInstance challenge;
  final VoidCallback onClaim;
  final bool claiming;

  @override
  Widget build(BuildContext context) {
    final def = challenge.definition;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.68),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: challenge.claimable
                ? HabbitColors.carrot.withValues(alpha: 0.55)
                : HabbitColors.meadowSoft.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(def.title, style: Theme.of(context).textTheme.titleLarge),
                ),
                Text(
                  '+${def.cloverReward}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: HabbitColors.meadowDeep,
                      ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.grass_rounded, size: 16, color: HabbitColors.meadowDeep),
              ],
            ),
            const SizedBox(height: 4),
            Text(def.description),
            const SizedBox(height: 6),
            Text(
              def.hook,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: HabbitColors.inkMuted,
                    fontStyle: FontStyle.italic,
                  ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: challenge.progressRatio,
                minHeight: 8,
                backgroundColor: HabbitColors.leafWash,
                color: challenge.completed ? HabbitColors.carrot : HabbitColors.meadow,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  '${challenge.progress.clamp(0, challenge.target)} / ${challenge.target}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                if (challenge.claimed)
                  Text(
                    'Claimed',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: HabbitColors.meadowDeep,
                        ),
                  )
                else
                  FilledButton(
                    onPressed: challenge.claimable && !claiming ? onClaim : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: HabbitColors.carrot,
                      disabledBackgroundColor: HabbitColors.meadowSoft.withValues(alpha: 0.35),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    child: claiming && challenge.claimable
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(challenge.claimable ? 'Claim' : 'In progress'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
