import '../models/rabbit.dart';

class SuitorProfile {
  const SuitorProfile({
    required this.id,
    required this.name,
    required this.blurb,
    required this.stats,
    required this.minCharm,
    required this.carrotCost,
  });

  final String id;
  final String name;
  final String blurb;
  final RabbitStats stats;
  final int minCharm;
  final int carrotCost;
}

class DatingCatalog {
  static const suitors = <SuitorProfile>[
    SuitorProfile(
      id: 'npc_daisy',
      name: 'Daisy',
      blurb: 'Soft-spoken gardener who loves perfect days.',
      stats: RabbitStats(power: 4, speed: 6, charm: 9, luck: 5),
      minCharm: 5,
      carrotCost: 6,
    ),
    SuitorProfile(
      id: 'npc_thistle',
      name: 'Thistle',
      blurb: 'A daring scout with muddy paws and big plans.',
      stats: RabbitStats(power: 8, speed: 8, charm: 6, luck: 4),
      minCharm: 7,
      carrotCost: 8,
    ),
    SuitorProfile(
      id: 'npc_luna',
      name: 'Luna',
      blurb: 'Moonlit dancer. Hard to impress, worth it.',
      stats: RabbitStats(power: 5, speed: 7, charm: 12, luck: 8),
      minCharm: 10,
      carrotCost: 12,
    ),
  ];
}
