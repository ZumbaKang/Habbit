import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/meadow_background.dart';
import '../../core/widgets/wallet_chips.dart';
import '../../data/providers.dart';
import '../../data/rpg/adventure_catalog.dart';

class AdventureScreen extends ConsumerStatefulWidget {
  const AdventureScreen({super.key});

  @override
  ConsumerState<AdventureScreen> createState() => _AdventureScreenState();
}

class _AdventureScreenState extends ConsumerState<AdventureScreen> {
  String? _banner;
  bool _busy = false;

  Future<void> _run(AdventureDefinition adventure) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final msg = await ref.read(rpgControllerProvider).runAdventure(adventure);
      if (mounted) setState(() => _banner = msg);
    } catch (e) {
      if (mounted) setState(() => _banner = e.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final rabbit = ref.watch(activeRabbitProvider);

    return MeadowBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Text(
                    'Adventures',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: HabbitColors.meadowDeep,
                        ),
                  ),
                ),
                profile.when(
                  data: (p) => WalletChips(carrots: p.carrots, clovers: p.clovers, compact: true),
                  loading: () => const WalletChips(carrots: 0, clovers: 0, compact: true),
                  error: (_, __) => const WalletChips(carrots: 0, clovers: 0, compact: true),
                ),
              ],
            ),
            Text(
              'Spend clovers to send your rabbit out for loot and XP. Higher Power/Speed/Luck improve odds.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: HabbitColors.inkMuted),
            ),
            if (_banner != null) ...[
              const SizedBox(height: 10),
              Text(_banner!, style: const TextStyle(color: HabbitColors.carrotDeep, fontWeight: FontWeight.w700)),
            ],
            const SizedBox(height: 12),
            rabbit.when(
              data: (r) {
                if (r == null) return const SizedBox.shrink();
                return Text(
                  '${r.name} · Lv ${r.level} · P${r.stats.power} S${r.stats.speed} C${r.stats.charm} L${r.stats.luck}',
                  style: Theme.of(context).textTheme.titleMedium,
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 14),
            ...AdventureCatalog.adventures.map((adventure) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.68),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(adventure.title, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(adventure.blurb),
                      const SizedBox(height: 8),
                      Text(
                        'Needs P${adventure.powerReq}+ / S${adventure.speedReq}+ · Cost ${adventure.cloverCost} clovers · '
                        'Reward ~${adventure.rewardClovers} clovers + loot',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: HabbitColors.inkMuted,
                            ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: _busy ? null : () => _run(adventure),
                        style: FilledButton.styleFrom(backgroundColor: HabbitColors.meadowDeep),
                        child: Text(_busy ? 'Hopping…' : 'Send out'),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
