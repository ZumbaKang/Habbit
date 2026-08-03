import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/meadow_background.dart';
import '../../core/widgets/rabbit_avatar.dart';
import '../../core/widgets/wallet_chips.dart';
import '../../data/models/rabbit.dart';
import '../../data/providers.dart';
import '../../data/rpg/cosmetics_catalog.dart';

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  String? _banner;

  Future<void> _buy(CosmeticItem item, {required bool owned}) async {
    try {
      final msg = owned
          ? await ref.read(rpgControllerProvider).equipOwned(item)
          : await ref.read(rpgControllerProvider).buyAndMaybeEquip(item);
      if (mounted) setState(() => _banner = msg);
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
                    'Clover Shop',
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
            const SizedBox(height: 8),
            Text(
              'Spend clovers to customize your hopper. Carrots stay for feeding.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: HabbitColors.inkMuted),
            ),
            if (_banner != null) ...[
              const SizedBox(height: 10),
              Text(
                _banner!,
                style: const TextStyle(color: HabbitColors.carrotDeep, fontWeight: FontWeight.w700),
              ),
            ],
            const SizedBox(height: 12),
            Center(
              child: rabbit.when(
                data: (r) => RabbitAvatar(
                  size: 160,
                  loadout: r?.loadout ?? const RabbitLoadout(),
                ),
                loading: () => const CircularProgressIndicator(),
                error: (_, __) => const RabbitAvatar(size: 140),
              ),
            ),
            const SizedBox(height: 18),
            for (final slot in CosmeticSlot.values) ...[
              Text(slot.name.toUpperCase(), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...CosmeticsCatalog.forSlot(slot).map((item) {
                final owned = rabbit.asData?.value?.ownedCosmetics.contains(item.id) ?? false;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.68),
                    borderRadius: BorderRadius.circular(16),
                    child: ListTile(
                      title: Text(item.name),
                      subtitle: Text(item.description),
                      trailing: FilledButton(
                        onPressed: () => _buy(item, owned: owned),
                        style: FilledButton.styleFrom(
                          backgroundColor: owned ? HabbitColors.meadow : HabbitColors.meadowDeep,
                        ),
                        child: Text(owned ? 'Equip' : '${item.price} clovers'),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
