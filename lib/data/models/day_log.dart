class DayLog {
  DayLog({
    required this.dayKey,
    required this.completions,
    this.carrotsEarned = 0,
    this.steps = 0,
    this.fedRabbit = false,
    this.perfectDayBonusClaimed = false,
    this.shieldUsed = false,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  final String dayKey;
  final Map<String, bool> completions;
  final int carrotsEarned;
  final int steps;
  final bool fedRabbit;
  final bool perfectDayBonusClaimed;
  final bool shieldUsed;
  final DateTime updatedAt;

  bool isCompleted(String habitId) => completions[habitId] == true;

  int get completionCount => completions.values.where((v) => v).length;

  DayLog copyWith({
    String? dayKey,
    Map<String, bool>? completions,
    int? carrotsEarned,
    int? steps,
    bool? fedRabbit,
    bool? perfectDayBonusClaimed,
    bool? shieldUsed,
    DateTime? updatedAt,
  }) {
    return DayLog(
      dayKey: dayKey ?? this.dayKey,
      completions: completions ?? this.completions,
      carrotsEarned: carrotsEarned ?? this.carrotsEarned,
      steps: steps ?? this.steps,
      fedRabbit: fedRabbit ?? this.fedRabbit,
      perfectDayBonusClaimed: perfectDayBonusClaimed ?? this.perfectDayBonusClaimed,
      shieldUsed: shieldUsed ?? this.shieldUsed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'completions': completions,
        'carrotsEarned': carrotsEarned,
        'steps': steps,
        'fedRabbit': fedRabbit,
        'perfectDayBonusClaimed': perfectDayBonusClaimed,
        'shieldUsed': shieldUsed,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DayLog.fromJson(String dayKey, Map<String, dynamic> json) {
    final raw = json['completions'];
    final completions = <String, bool>{};
    if (raw is Map) {
      raw.forEach((key, value) {
        completions[key.toString()] = value == true;
      });
    }
    return DayLog(
      dayKey: dayKey,
      completions: completions,
      carrotsEarned: (json['carrotsEarned'] as num?)?.toInt() ?? 0,
      steps: (json['steps'] as num?)?.toInt() ?? 0,
      fedRabbit: json['fedRabbit'] as bool? ?? false,
      perfectDayBonusClaimed: json['perfectDayBonusClaimed'] as bool? ?? false,
      shieldUsed: json['shieldUsed'] as bool? ?? false,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
