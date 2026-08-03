import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/meadow_background.dart';
import '../../core/widgets/wallet_chips.dart';
import '../../data/providers.dart';
import '../../data/rpg/dating_catalog.dart';

class DatingScreen extends ConsumerStatefulWidget {
  const DatingScreen({super.key});

  @override
  ConsumerState<DatingScreen> createState() => _DatingScreenState();
}

class _DatingScreenState extends ConsumerState<DatingScreen> {
  String? _banner;

  Future<void> _date(SuitorProfile suitor) async {
    try {
      final msg = await ref.read(rpgControllerProvider).goOnDate(suitor);
      if (mounted) setState(() => _banner = msg);
    } catch (e) {
      if (mounted) setState(() => _banner = e.toString().replaceFirst('Bad state: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final rabbit = ref.watch(activeRabbitProvider);
    final roster = ref.watch(rabbitsProvider);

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
                    'Meadow Meet',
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
              'Raise Charm, spend clovers on a date, and maybe breed a new hopper for your burrow.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: HabbitColors.inkMuted),
            ),
            if (_banner != null) ...[
              const SizedBox(height: 10),
              Text(_banner!, style: const TextStyle(color: HabbitColors.carrotDeep, fontWeight: FontWeight.w700)),
            ],
            const SizedBox(height: 12),
            rabbit.when(
              data: (r) => Text(
                r == null ? '' : 'Active: ${r.name} · Charm ${r.stats.charm}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 14),
            ...DatingCatalog.suitors.map((suitor) {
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
                      Text(suitor.name, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(suitor.blurb),
                      const SizedBox(height: 8),
                      Text(
                        'Needs Charm ${suitor.minCharm}+ · Cost ${suitor.cloverCost} clovers',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: HabbitColors.inkMuted,
                            ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () => _date(suitor),
                        style: FilledButton.styleFrom(backgroundColor: HabbitColors.meadowDeep),
                        child: const Text('Ask out'),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            Text('Your burrow', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            roster.when(
              data: (rabbits) {
                if (rabbits.isEmpty) return const Text('No rabbits yet.');
                return Column(
                  children: rabbits.map((r) {
                    final active = rabbit.asData?.value?.id == r.id;
                    return ListTile(
                      title: Text('${r.name} · Gen ${r.generation} · Lv ${r.level}'),
                      subtitle: Text('P${r.stats.power} S${r.stats.speed} C${r.stats.charm} L${r.stats.luck}'),
                      trailing: active
                          ? const Text('Active')
                          : TextButton(
                              onPressed: () => ref.read(rpgControllerProvider).setActiveRabbit(r.id),
                              child: const Text('Select'),
                            ),
                    );
                  }).toList(),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('$e'),
            ),
          ],
        ),
      ),
    );
  }
}
