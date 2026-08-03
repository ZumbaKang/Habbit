class DayLog {
  DayLog({
    required this.dayKey,
    required this.completions,
    this.carrotsEarned = 0,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  final String dayKey;
  final Map<String, bool> completions;
  final int carrotsEarned;
  final DateTime updatedAt;

  bool isCompleted(String habitId) => completions[habitId] == true;

  DayLog copyWith({
    String? dayKey,
    Map<String, bool>? completions,
    int? carrotsEarned,
    DateTime? updatedAt,
  }) {
    return DayLog(
      dayKey: dayKey ?? this.dayKey,
      completions: completions ?? this.completions,
      carrotsEarned: carrotsEarned ?? this.carrotsEarned,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'completions': completions,
        'carrotsEarned': carrotsEarned,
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
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
