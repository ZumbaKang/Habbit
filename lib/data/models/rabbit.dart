class RabbitStats {
  const RabbitStats({
    this.power = 5,
    this.speed = 5,
    this.charm = 5,
    this.luck = 5,
  });

  final int power;
  final int speed;
  final int charm;
  final int luck;

  int get total => power + speed + charm + luck;

  RabbitStats copyWith({int? power, int? speed, int? charm, int? luck}) {
    return RabbitStats(
      power: power ?? this.power,
      speed: speed ?? this.speed,
      charm: charm ?? this.charm,
      luck: luck ?? this.luck,
    );
  }

  Map<String, dynamic> toJson() => {
        'power': power,
        'speed': speed,
        'charm': charm,
        'luck': luck,
      };

  factory RabbitStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RabbitStats();
    return RabbitStats(
      power: (json['power'] as num?)?.toInt() ?? 5,
      speed: (json['speed'] as num?)?.toInt() ?? 5,
      charm: (json['charm'] as num?)?.toInt() ?? 5,
      luck: (json['luck'] as num?)?.toInt() ?? 5,
    );
  }
}

class RabbitLoadout {
  const RabbitLoadout({
    this.furColor = 'cream',
    this.hat = 'none',
    this.accessory = 'none',
  });

  final String furColor;
  final String hat;
  final String accessory;

  RabbitLoadout copyWith({String? furColor, String? hat, String? accessory}) {
    return RabbitLoadout(
      furColor: furColor ?? this.furColor,
      hat: hat ?? this.hat,
      accessory: accessory ?? this.accessory,
    );
  }

  Map<String, dynamic> toJson() => {
        'furColor': furColor,
        'hat': hat,
        'accessory': accessory,
      };

  factory RabbitLoadout.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const RabbitLoadout();
    return RabbitLoadout(
      furColor: json['furColor'] as String? ?? 'cream',
      hat: json['hat'] as String? ?? 'none',
      accessory: json['accessory'] as String? ?? 'none',
    );
  }
}

enum StatKind { power, speed, charm, luck }

class Rabbit {
  Rabbit({
    required this.id,
    required this.name,
    this.stats = const RabbitStats(),
    this.loadout = const RabbitLoadout(),
    this.level = 1,
    this.xp = 0,
    this.pendingStatPoints = 0,
    this.ownedCosmetics = const ['fur_cream', 'hat_none', 'accessory_none'],
    this.inventory = const {},
    this.parentIds = const [],
    this.generation = 1,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  final String id;
  final String name;
  final RabbitStats stats;
  final RabbitLoadout loadout;
  final int level;
  final int xp;
  final int pendingStatPoints;
  final List<String> ownedCosmetics;
  final Map<String, int> inventory;
  final List<String> parentIds;
  final int generation;
  final DateTime createdAt;

  Rabbit copyWith({
    String? id,
    String? name,
    RabbitStats? stats,
    RabbitLoadout? loadout,
    int? level,
    int? xp,
    int? pendingStatPoints,
    List<String>? ownedCosmetics,
    Map<String, int>? inventory,
    List<String>? parentIds,
    int? generation,
    DateTime? createdAt,
  }) {
    return Rabbit(
      id: id ?? this.id,
      name: name ?? this.name,
      stats: stats ?? this.stats,
      loadout: loadout ?? this.loadout,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      pendingStatPoints: pendingStatPoints ?? this.pendingStatPoints,
      ownedCosmetics: ownedCosmetics ?? this.ownedCosmetics,
      inventory: inventory ?? this.inventory,
      parentIds: parentIds ?? this.parentIds,
      generation: generation ?? this.generation,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'stats': stats.toJson(),
        'loadout': loadout.toJson(),
        'level': level,
        'xp': xp,
        'pendingStatPoints': pendingStatPoints,
        'ownedCosmetics': ownedCosmetics,
        'inventory': inventory,
        'parentIds': parentIds,
        'generation': generation,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Rabbit.fromJson(String id, Map<String, dynamic> json) {
    final cosmeticsRaw = json['ownedCosmetics'];
    final cosmetics = cosmeticsRaw is List
        ? cosmeticsRaw.map((e) => e.toString()).toList()
        : <String>['fur_cream', 'hat_none', 'accessory_none'];
    final invRaw = json['inventory'];
    final inventory = <String, int>{};
    if (invRaw is Map) {
      invRaw.forEach((k, v) => inventory[k.toString()] = (v as num?)?.toInt() ?? 0);
    }
    final parentsRaw = json['parentIds'];
    final parents = parentsRaw is List ? parentsRaw.map((e) => e.toString()).toList() : <String>[];

    return Rabbit(
      id: id,
      name: json['name'] as String? ?? 'Habbit',
      stats: RabbitStats.fromJson((json['stats'] as Map?)?.cast<String, dynamic>()),
      loadout: RabbitLoadout.fromJson((json['loadout'] as Map?)?.cast<String, dynamic>()),
      level: (json['level'] as num?)?.toInt() ?? 1,
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      pendingStatPoints: (json['pendingStatPoints'] as num?)?.toInt() ?? 0,
      ownedCosmetics: cosmetics,
      inventory: inventory,
      parentIds: parents,
      generation: (json['generation'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  static Rabbit starter({required String id, String name = 'Clover'}) {
    return Rabbit(
      id: id,
      name: name,
      createdAt: DateTime.now(),
    );
  }
}

class ArenaFighter {
  const ArenaFighter({
    required this.uid,
    required this.rabbitId,
    required this.name,
    required this.stats,
    required this.loadout,
    required this.level,
    required this.rating,
  });

  final String uid;
  final String rabbitId;
  final String name;
  final RabbitStats stats;
  final RabbitLoadout loadout;
  final int level;
  final int rating;

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'rabbitId': rabbitId,
        'name': name,
        'stats': stats.toJson(),
        'loadout': loadout.toJson(),
        'level': level,
        'rating': rating,
        'updatedAt': DateTime.now().toIso8601String(),
      };

  factory ArenaFighter.fromJson(Map<String, dynamic> json) {
    return ArenaFighter(
      uid: json['uid'] as String? ?? '',
      rabbitId: json['rabbitId'] as String? ?? '',
      name: json['name'] as String? ?? 'Challenger',
      stats: RabbitStats.fromJson((json['stats'] as Map?)?.cast<String, dynamic>()),
      loadout: RabbitLoadout.fromJson((json['loadout'] as Map?)?.cast<String, dynamic>()),
      level: (json['level'] as num?)?.toInt() ?? 1,
      rating: (json['rating'] as num?)?.toInt() ?? 1000,
    );
  }
}
