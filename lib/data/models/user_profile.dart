class UserProfile {
  UserProfile({
    required this.uid,
    this.carrots = 0,
    this.rabbitHunger = 40,
    this.rabbitHappiness = 70,
    this.rabbitLastFedAt,
    this.totalFeeds = 0,
    this.streakShields = 0,
    this.claimedRewards = const {},
    this.lastActiveDayKey,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  final String uid;
  final int carrots;
  final double rabbitHunger;
  final double rabbitHappiness;
  final DateTime? rabbitLastFedAt;
  final int totalFeeds;
  final int streakShields;
  final Map<String, bool> claimedRewards;
  final String? lastActiveDayKey;
  final DateTime createdAt;

  bool hasClaimed(String rewardId) => claimedRewards[rewardId] == true;

  UserProfile copyWith({
    String? uid,
    int? carrots,
    double? rabbitHunger,
    double? rabbitHappiness,
    DateTime? rabbitLastFedAt,
    int? totalFeeds,
    int? streakShields,
    Map<String, bool>? claimedRewards,
    String? lastActiveDayKey,
    DateTime? createdAt,
    bool clearLastFed = false,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      carrots: carrots ?? this.carrots,
      rabbitHunger: rabbitHunger ?? this.rabbitHunger,
      rabbitHappiness: rabbitHappiness ?? this.rabbitHappiness,
      rabbitLastFedAt: clearLastFed ? null : (rabbitLastFedAt ?? this.rabbitLastFedAt),
      totalFeeds: totalFeeds ?? this.totalFeeds,
      streakShields: streakShields ?? this.streakShields,
      claimedRewards: claimedRewards ?? this.claimedRewards,
      lastActiveDayKey: lastActiveDayKey ?? this.lastActiveDayKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'carrots': carrots,
        'rabbitHunger': rabbitHunger,
        'rabbitHappiness': rabbitHappiness,
        'rabbitLastFedAt': rabbitLastFedAt?.toIso8601String(),
        'totalFeeds': totalFeeds,
        'streakShields': streakShields,
        'claimedRewards': claimedRewards,
        'lastActiveDayKey': lastActiveDayKey,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(String uid, Map<String, dynamic> json) {
    final rawClaims = json['claimedRewards'];
    final claims = <String, bool>{};
    if (rawClaims is Map) {
      rawClaims.forEach((key, value) {
        claims[key.toString()] = value == true;
      });
    }
    return UserProfile(
      uid: uid,
      carrots: (json['carrots'] as num?)?.toInt() ?? 0,
      rabbitHunger: (json['rabbitHunger'] as num?)?.toDouble() ?? 40,
      rabbitHappiness: (json['rabbitHappiness'] as num?)?.toDouble() ?? 70,
      rabbitLastFedAt: DateTime.tryParse(json['rabbitLastFedAt'] as String? ?? ''),
      totalFeeds: (json['totalFeeds'] as num?)?.toInt() ?? 0,
      streakShields: (json['streakShields'] as num?)?.toInt() ?? 0,
      claimedRewards: claims,
      lastActiveDayKey: json['lastActiveDayKey'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
