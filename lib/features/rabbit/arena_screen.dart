import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/meadow_background.dart';
import '../../core/widgets/rabbit_avatar.dart';
import '../../core/widgets/wallet_chips.dart';
import '../../data/models/rabbit.dart';
import '../../data/providers.dart';

class ArenaScreen extends ConsumerStatefulWidget {
  const ArenaScreen({super.key});

  @override
  ConsumerState<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends ConsumerState<ArenaScreen> {
  String? _banner;
  List<ArenaFighter> _opponents = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    try {
      final list = await ref.read(rpgControllerProvider).opponents();
      if (mounted) setState(() => _opponents = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _fight(ArenaFighter opponent) async {
    try {
      final msg = await ref.read(rpgControllerProvider).fight(opponent);
      if (mounted) setState(() => _banner = msg);
      await _reload();
    } catch (e) {
      if (mounted) setState(() => _banner = e.toString().replaceFirst('Bad state: ', ''));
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
                    'Arena',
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
              'Async PvP: your rabbit is published to the arena cloud list. Fight players (or training NPCs). '
              'Entry fee: ${AppConstants.arenaEntryFee} clovers.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: HabbitColors.inkMuted),
            ),
            const SizedBox(height: 10),
            profile.when(
              data: (p) => Text(
                'Rating ${p.arenaRating} · ${p.arenaWins}W-${p.arenaLosses}L',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            if (_banner != null) ...[
              const SizedBox(height: 10),
              Text(_banner!, style: const TextStyle(color: HabbitColors.carrotDeep, fontWeight: FontWeight.w700)),
            ],
            const SizedBox(height: 12),
            Center(
              child: rabbit.when(
                data: (r) => RabbitAvatar(size: 140, loadout: r?.loadout ?? const RabbitLoadout()),
                loading: () => const CircularProgressIndicator(),
                error: (_, __) => const RabbitAvatar(size: 120),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Challengers', style: Theme.of(context).textTheme.headlineMedium),
                const Spacer(),
                IconButton(onPressed: _reload, icon: const Icon(Icons.refresh_rounded)),
              ],
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              ..._opponents.map((opp) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.68),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        RabbitAvatar(size: 64, loadout: opp.loadout),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(opp.name, style: Theme.of(context).textTheme.titleMedium),
                              Text(
                                'Lv ${opp.level} · Rating ${opp.rating}\n'
                                'P${opp.stats.power} S${opp.stats.speed} C${opp.stats.charm} L${opp.stats.luck}',
                              ),
                            ],
                          ),
                        ),
                        FilledButton(
                          onPressed: () => _fight(opp),
                          style: FilledButton.styleFrom(backgroundColor: HabbitColors.meadowDeep),
                          child: const Text('Fight'),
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
