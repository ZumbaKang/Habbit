class UserProfile {
  UserProfile({
    required this.uid,
    this.carrots = 0,
    this.rabbitHunger = 40,
    this.rabbitHappiness = 70,
    this.rabbitLastFedAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  final String uid;
  final int carrots;
  final double rabbitHunger;
  final double rabbitHappiness;
  final DateTime? rabbitLastFedAt;
  final DateTime createdAt;

  UserProfile copyWith({
    String? uid,
    int? carrots,
    double? rabbitHunger,
    double? rabbitHappiness,
    DateTime? rabbitLastFedAt,
    DateTime? createdAt,
    bool clearLastFed = false,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      carrots: carrots ?? this.carrots,
      rabbitHunger: rabbitHunger ?? this.rabbitHunger,
      rabbitHappiness: rabbitHappiness ?? this.rabbitHappiness,
      rabbitLastFedAt: clearLastFed ? null : (rabbitLastFedAt ?? this.rabbitLastFedAt),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'carrots': carrots,
        'rabbitHunger': rabbitHunger,
        'rabbitHappiness': rabbitHappiness,
        'rabbitLastFedAt': rabbitLastFedAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(String uid, Map<String, dynamic> json) {
    return UserProfile(
      uid: uid,
      carrots: (json['carrots'] as num?)?.toInt() ?? 0,
      rabbitHunger: (json['rabbitHunger'] as num?)?.toDouble() ?? 40,
      rabbitHappiness: (json['rabbitHappiness'] as num?)?.toDouble() ?? 70,
      rabbitLastFedAt: DateTime.tryParse(json['rabbitLastFedAt'] as String? ?? ''),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
