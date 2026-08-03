import 'dart:math';

import '../../data/models/rabbit.dart';
import '../../data/models/user_profile.dart';
import '../../data/rpg/adventure_catalog.dart';
import '../../data/rpg/cosmetics_catalog.dart';
import '../../data/rpg/dating_catalog.dart';
import '../constants/app_constants.dart';
import 'reward_logic.dart';

int xpToNextLevel(int level) {
  if (level <= 5) return 12 + (level * 6);
  if (level <= 12) return 20 + (level * 8);
  return 40 + (level * 10);
}

/// Levels grant +1 to every stat, plus one pending point the player chooses.
Rabbit applyXp(Rabbit rabbit, int amount) {
  var level = rabbit.level;
  var xp = rabbit.xp + amount;
  var stats = rabbit.stats;
  var pending = rabbit.pendingStatPoints;
  while (xp >= xpToNextLevel(level)) {
    xp -= xpToNextLevel(level);
    level += 1;
    stats = stats.copyWith(
      power: stats.power + 1,
      speed: stats.speed + 1,
      charm: stats.charm + 1,
      luck: stats.luck + 1,
    );
    pending += 1;
  }
  return rabbit.copyWith(
    level: level,
    xp: xp,
    stats: stats,
    pendingStatPoints: pending,
  );
}

Rabbit assignBonusStat(Rabbit rabbit, StatKind kind) {
  if (rabbit.pendingStatPoints <= 0) {
    throw StateError('No bonus points to assign');
  }
  final stats = switch (kind) {
    StatKind.power => rabbit.stats.copyWith(power: rabbit.stats.power + 1),
    StatKind.speed => rabbit.stats.copyWith(speed: rabbit.stats.speed + 1),
    StatKind.charm => rabbit.stats.copyWith(charm: rabbit.stats.charm + 1),
    StatKind.luck => rabbit.stats.copyWith(luck: rabbit.stats.luck + 1),
  };
  return rabbit.copyWith(
    stats: stats,
    pendingStatPoints: rabbit.pendingStatPoints - 1,
  );
}

class ShopResult {
  const ShopResult({required this.profile, required this.rabbit});
  final UserProfile profile;
  final Rabbit rabbit;
}

ShopResult buyCosmetic({
  required UserProfile profile,
  required Rabbit rabbit,
  required CosmeticItem item,
}) {
  if (rabbit.ownedCosmetics.contains(item.id)) {
    throw StateError('Already owned');
  }
  if (profile.clovers < item.price) {
    throw StateError('Not enough clovers');
  }
  final owned = [...rabbit.ownedCosmetics, item.id];
  return ShopResult(
    profile: profile.copyWith(clovers: profile.clovers - item.price),
    rabbit: rabbit.copyWith(ownedCosmetics: owned),
  );
}

Rabbit equipCosmetic(Rabbit rabbit, CosmeticItem item) {
  if (!rabbit.ownedCosmetics.contains(item.id)) {
    throw StateError('Not owned');
  }
  final loadout = switch (item.slot) {
    CosmeticSlot.fur => rabbit.loadout.copyWith(furColor: item.id.replaceFirst('fur_', '')),
    CosmeticSlot.hat => rabbit.loadout.copyWith(hat: item.id.replaceFirst('hat_', '')),
    CosmeticSlot.accessory =>
      rabbit.loadout.copyWith(accessory: item.id.replaceFirst('accessory_', '')),
  };
  return rabbit.copyWith(loadout: loadout);
}

class AdventureOutcome {
  const AdventureOutcome({
    required this.success,
    required this.cloverReward,
    required this.xpReward,
    required this.lootId,
    required this.summary,
    required this.rabbit,
    required this.profile,
  });

  final bool success;
  final int cloverReward;
  final int xpReward;
  final String? lootId;
  final String summary;
  final Rabbit rabbit;
  final UserProfile profile;
}

AdventureOutcome resolveAdventure({
  required UserProfile profile,
  required Rabbit rabbit,
  required AdventureDefinition adventure,
  required Random rng,
}) {
  if (profile.clovers < adventure.cloverCost) {
    throw StateError('Not enough clovers');
  }
  final powerOk = rabbit.stats.power >= adventure.powerReq;
  final speedOk = rabbit.stats.speed >= adventure.speedReq;
  final luckRoll = rng.nextInt(20) + rabbit.stats.luck;
  final success = powerOk && speedOk && luckRoll >= 10;

  var nextProfile = profile.copyWith(clovers: profile.clovers - adventure.cloverCost);
  var nextRabbit = rabbit;
  var reward = 0;
  var xp = 0;
  String? loot;
  String summary;

  if (success) {
    reward = adventure.rewardClovers + (rabbit.stats.luck ~/ 4);
    xp = adventure.rewardXp;
    nextProfile = nextProfile.copyWith(clovers: nextProfile.clovers + reward);
    nextRabbit = applyXp(nextRabbit, xp);
    if (adventure.lootTable.isNotEmpty) {
      loot = adventure.lootTable[rng.nextInt(adventure.lootTable.length)];
      final inv = Map<String, int>.from(nextRabbit.inventory);
      inv[loot] = (inv[loot] ?? 0) + 1;
      nextRabbit = nextRabbit.copyWith(inventory: inv);
    }
    summary = 'Success! ${nextRabbit.name} returned with spoils.';
  } else {
    xp = max(10, adventure.rewardXp ~/ 3);
    nextRabbit = applyXp(nextRabbit, xp);
    summary = 'Tough outing. ${nextRabbit.name} learned something anyway (+$xp XP).';
  }

  return AdventureOutcome(
    success: success,
    cloverReward: reward,
    xpReward: xp,
    lootId: loot,
    summary: summary,
    rabbit: nextRabbit,
    profile: nextProfile,
  );
}

class DateOutcome {
  const DateOutcome({
    required this.success,
    required this.summary,
    required this.profile,
    required this.rabbit,
    this.offspring,
  });

  final bool success;
  final String summary;
  final UserProfile profile;
  final Rabbit rabbit;
  final Rabbit? offspring;
}

DateOutcome tryDate({
  required UserProfile profile,
  required Rabbit rabbit,
  required SuitorProfile suitor,
  required String offspringId,
  required Random rng,
}) {
  if (profile.clovers < suitor.cloverCost) {
    throw StateError('Not enough clovers');
  }
  if (rabbit.stats.charm < suitor.minCharm) {
    throw StateError('Not charming enough yet');
  }

  final spend = profile.copyWith(clovers: profile.clovers - suitor.cloverCost);
  final chance = min(
    90,
    35 + (rabbit.stats.charm - suitor.minCharm) * 8 + rabbit.stats.luck * 2,
  );
  final success = rng.nextInt(100) < chance;

  if (!success) {
    return DateOutcome(
      success: false,
      summary: '${suitor.name} smiled politely… maybe next time.',
      profile: spend,
      rabbit: applyXp(rabbit, 16),
    );
  }

  int mix(int a, int b) {
    final base = ((a + b) / 2).round();
    return max(1, base + rng.nextInt(3) - 1);
  }

  final babyStats = RabbitStats(
    power: mix(rabbit.stats.power, suitor.stats.power),
    speed: mix(rabbit.stats.speed, suitor.stats.speed),
    charm: mix(rabbit.stats.charm, suitor.stats.charm),
    luck: mix(rabbit.stats.luck, suitor.stats.luck),
  );

  final names = ['Pip', 'Basil', 'Mochi', 'Juniper', 'Pebble', 'Sorrel', 'Nori'];
  final baby = Rabbit(
    id: offspringId,
    name: names[rng.nextInt(names.length)],
    stats: babyStats,
    generation: rabbit.generation + 1,
    parentIds: [rabbit.id, suitor.id],
    createdAt: DateTime.now(),
  );

  return DateOutcome(
    success: true,
    summary: 'A new hopper arrives: ${baby.name}!',
    profile: spend,
    rabbit: applyXp(rabbit, 40),
    offspring: baby,
  );
}

class PvpOutcome {
  const PvpOutcome({
    required this.won,
    required this.summary,
    required this.profile,
    required this.rabbit,
    required this.ratingDelta,
  });

  final bool won;
  final String summary;
  final UserProfile profile;
  final Rabbit rabbit;
  final int ratingDelta;
}

int combatScore(RabbitStats stats, int level, Random rng) {
  final core = stats.power * 3 + stats.speed * 2 + stats.luck + level * 2;
  return core + rng.nextInt(12);
}

PvpOutcome resolvePvp({
  required UserProfile profile,
  required Rabbit rabbit,
  required ArenaFighter opponent,
  required Random rng,
  int entryFee = AppConstants.arenaEntryFee,
}) {
  if (profile.clovers < entryFee) {
    throw StateError('Need $entryFee clovers to enter the arena');
  }

  final myScore = combatScore(rabbit.stats, rabbit.level, rng);
  final theirScore = combatScore(opponent.stats, opponent.level, rng);
  final won = myScore >= theirScore;
  final delta = won ? 18 : -12;
  final cloverDelta = won ? AppConstants.arenaWinClovers : 0;

  final next = profile.copyWith(
    clovers: clampClovers(profile.clovers - entryFee + cloverDelta),
    arenaRating: max(0, profile.arenaRating + delta),
    arenaWins: profile.arenaWins + (won ? 1 : 0),
    arenaLosses: profile.arenaLosses + (won ? 0 : 1),
  );

  return PvpOutcome(
    won: won,
    summary: won
        ? '${rabbit.name} outmaneuvered ${opponent.name}! (+$cloverDelta clovers, ${delta >= 0 ? '+' : ''}$delta rating)'
        : '${opponent.name} edged out ${rabbit.name}. Training awaits. ($delta rating)',
    profile: next,
    rabbit: applyXp(rabbit, won ? 32 : 14),
    ratingDelta: delta,
  );
}

List<ArenaFighter> fallbackNpcOpponents(Rabbit rabbit, int rating) {
  return [
    ArenaFighter(
      uid: 'npc-bramble',
      rabbitId: 'npc-bramble',
      name: 'Bramble',
      stats: RabbitStats(
        power: max(3, rabbit.stats.power - 1),
        speed: rabbit.stats.speed,
        charm: 4,
        luck: 4,
      ),
      loadout: const RabbitLoadout(furColor: 'cocoa', hat: 'scout'),
      level: max(1, rabbit.level),
      rating: max(800, rating - 40),
    ),
    ArenaFighter(
      uid: 'npc-velvet',
      rabbitId: 'npc-velvet',
      name: 'Velvet',
      stats: RabbitStats(
        power: rabbit.stats.power + 1,
        speed: rabbit.stats.speed + 1,
        charm: 7,
        luck: 6,
      ),
      loadout: const RabbitLoadout(furColor: 'snow', hat: 'leaf', accessory: 'scarf'),
      level: rabbit.level + 1,
      rating: rating + 20,
    ),
  ];
}
