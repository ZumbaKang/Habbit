enum ChallengeCadence { daily, weekly, seasonal }

enum ChallengeMetric {
  habitCompletions,
  steps,
  feedRabbit,
  perfectDays,
  carrotsEarned,
  stepGoalDays,
}

class ChallengeDefinition {
  const ChallengeDefinition({
    required this.templateId,
    required this.title,
    required this.description,
    required this.hook,
    required this.cadence,
    required this.metric,
    required this.target,
    required this.cloverReward,
  });

  final String templateId;
  final String title;
  final String description;
  final String hook;
  final ChallengeCadence cadence;
  final ChallengeMetric metric;
  final int target;
  final int cloverReward;
}

class ChallengeInstance {
  const ChallengeInstance({
    required this.id,
    required this.definition,
    required this.periodLabel,
    required this.progress,
    required this.claimed,
  });

  final String id;
  final ChallengeDefinition definition;
  final String periodLabel;
  final int progress;
  final bool claimed;

  int get target => definition.target;
  bool get completed => progress >= target;
  bool get claimable => completed && !claimed;
  double get progressRatio => target == 0 ? 0 : (progress / target).clamp(0, 1);

  ChallengeInstance copyWith({
    String? id,
    ChallengeDefinition? definition,
    String? periodLabel,
    int? progress,
    bool? claimed,
  }) {
    return ChallengeInstance(
      id: id ?? this.id,
      definition: definition ?? this.definition,
      periodLabel: periodLabel ?? this.periodLabel,
      progress: progress ?? this.progress,
      claimed: claimed ?? this.claimed,
    );
  }
}

enum RabbitStage {
  hatchling,
  youngster,
  meadow,
  legend,
}

extension RabbitStageX on RabbitStage {
  String get label => switch (this) {
        RabbitStage.hatchling => 'Hatchling',
        RabbitStage.youngster => 'Youngster',
        RabbitStage.meadow => 'Meadow Rabbit',
        RabbitStage.legend => 'Legend Hopper',
      };

  String get blurb => switch (this) {
        RabbitStage.hatchling => 'Tiny paws, big potential. Keep showing up.',
        RabbitStage.youngster => 'Getting bolder — routines are sticking.',
        RabbitStage.meadow => 'A steady companion for your daily hops.',
        RabbitStage.legend => 'A mythic meadow legend. You built this.',
      };

  double get avatarScale => switch (this) {
        RabbitStage.hatchling => 0.82,
        RabbitStage.youngster => 0.92,
        RabbitStage.meadow => 1.0,
        RabbitStage.legend => 1.08,
      };
}
