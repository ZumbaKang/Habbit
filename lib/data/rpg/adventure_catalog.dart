class AdventureDefinition {
  const AdventureDefinition({
    required this.id,
    required this.title,
    required this.blurb,
    required this.minutes,
    required this.carrotCost,
    required this.powerReq,
    required this.speedReq,
    required this.rewardCarrots,
    required this.rewardXp,
    required this.lootTable,
  });

  final String id;
  final String title;
  final String blurb;
  final int minutes;
  final int carrotCost;
  final int powerReq;
  final int speedReq;
  final int rewardCarrots;
  final int rewardXp;
  final List<String> lootTable;
}

class AdventureCatalog {
  static const adventures = <AdventureDefinition>[
    AdventureDefinition(
      id: 'carrot_patch',
      title: 'Carrot Patch Raid',
      blurb: 'A short hop through the garden fence.',
      minutes: 0,
      carrotCost: 2,
      powerReq: 4,
      speedReq: 4,
      rewardCarrots: 4,
      rewardXp: 28,
      lootTable: ['loot_seed', 'loot_ribbon'],
    ),
    AdventureDefinition(
      id: 'misty_trail',
      title: 'Misty Trail',
      blurb: 'Speed helps you slip past fox shadows.',
      minutes: 1,
      carrotCost: 4,
      powerReq: 6,
      speedReq: 8,
      rewardCarrots: 8,
      rewardXp: 48,
      lootTable: ['loot_map', 'loot_crystal', 'loot_ribbon'],
    ),
    AdventureDefinition(
      id: 'ruin_burrow',
      title: 'Ruin Burrow',
      blurb: 'Powerful rabbits pry open old stone doors.',
      minutes: 2,
      carrotCost: 6,
      powerReq: 10,
      speedReq: 6,
      rewardCarrots: 12,
      rewardXp: 70,
      lootTable: ['loot_relic', 'loot_crystal', 'loot_crown_shard'],
    ),
    AdventureDefinition(
      id: 'night_market',
      title: 'Night Market Heist',
      blurb: 'Luck and charm unlock strange stalls.',
      minutes: 0,
      carrotCost: 5,
      powerReq: 5,
      speedReq: 7,
      rewardCarrots: 10,
      rewardXp: 55,
      lootTable: ['loot_perfume', 'loot_map', 'loot_seed'],
    ),
  ];

  static AdventureDefinition? byId(String id) {
    for (final a in adventures) {
      if (a.id == id) return a;
    }
    return null;
  }
}
