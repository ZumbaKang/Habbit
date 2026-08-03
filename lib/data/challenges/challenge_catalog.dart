import '../../core/constants/app_constants.dart';
import '../models/challenge.dart';

class ChallengeCatalog {
  static const dailyPool = <ChallengeDefinition>[
    ChallengeDefinition(
      templateId: 'daily_habits_3',
      title: 'Triple Hop',
      description: 'Complete 3 habits today.',
      hook: 'Small wins stack fast — three checks and you are rolling.',
      cadence: ChallengeCadence.daily,
      metric: ChallengeMetric.habitCompletions,
      target: 3,
      cloverReward: 2,
    ),
    ChallengeDefinition(
      templateId: 'daily_steps_10k',
      title: '10k Meadow Walk',
      description: 'Log ${AppConstants.dailyStepGoal} steps today.',
      hook: 'A full day of movement keeps your rabbit (and you) lively.',
      cadence: ChallengeCadence.daily,
      metric: ChallengeMetric.steps,
      target: AppConstants.dailyStepGoal,
      cloverReward: 4,
    ),
    ChallengeDefinition(
      templateId: 'daily_feed',
      title: 'Snack Time',
      description: 'Feed your rabbit today.',
      hook: 'Care is a habit too — share a carrot with your companion.',
      cadence: ChallengeCadence.daily,
      metric: ChallengeMetric.feedRabbit,
      target: 1,
      cloverReward: 1,
    ),
    ChallengeDefinition(
      templateId: 'daily_carrots_5',
      title: 'Carrot Patch',
      description: 'Earn 5 carrots today from habits.',
      hook: 'Fill the patch, then feast later.',
      cadence: ChallengeCadence.daily,
      metric: ChallengeMetric.carrotsEarned,
      target: 5,
      cloverReward: 2,
    ),
    ChallengeDefinition(
      templateId: 'daily_perfect',
      title: 'Perfect Day',
      description: 'Finish every habit scheduled today.',
      hook: 'Clear the board once. Momentum loves a clean slate.',
      cadence: ChallengeCadence.daily,
      metric: ChallengeMetric.perfectDays,
      target: 1,
      cloverReward: 3,
    ),
  ];

  static const weeklyPool = <ChallengeDefinition>[
    ChallengeDefinition(
      templateId: 'weekly_habits_20',
      title: 'Weekly Rhythm',
      description: 'Complete 20 habit check-ins this week.',
      hook: 'Consistency beats intensity. Twenty tiny hops.',
      cadence: ChallengeCadence.weekly,
      metric: ChallengeMetric.habitCompletions,
      target: 20,
      cloverReward: 8,
    ),
    ChallengeDefinition(
      templateId: 'weekly_steps_5',
      title: 'Walker of the Week',
      description: 'Hit 10k steps on 5 different days.',
      hook: 'Five strong walking days rewires the week.',
      cadence: ChallengeCadence.weekly,
      metric: ChallengeMetric.stepGoalDays,
      target: 5,
      cloverReward: 10,
    ),
    ChallengeDefinition(
      templateId: 'weekly_perfect_3',
      title: 'Three Clean Sweeps',
      description: 'Earn 3 perfect days this week.',
      hook: 'Not every day is perfect — three of them still change you.',
      cadence: ChallengeCadence.weekly,
      metric: ChallengeMetric.perfectDays,
      target: 3,
      cloverReward: 9,
    ),
  ];

  static const seasonalPool = <ChallengeDefinition>[
    ChallengeDefinition(
      templateId: 'season_habits_40',
      title: 'Season of Showing Up',
      description: 'Complete 40 habits during this season.',
      hook: 'Seasons pass either way — leave pawprints.',
      cadence: ChallengeCadence.seasonal,
      metric: ChallengeMetric.habitCompletions,
      target: 40,
      cloverReward: 20,
    ),
    ChallengeDefinition(
      templateId: 'season_steps_10',
      title: '10k Season Quest',
      description: 'Hit your 10k step goal on 10 days this season.',
      hook: 'Walk your way through the season — one strong day at a time.',
      cadence: ChallengeCadence.seasonal,
      metric: ChallengeMetric.stepGoalDays,
      target: 10,
      cloverReward: 25,
    ),
    ChallengeDefinition(
      templateId: 'season_feeds_15',
      title: 'Loyal Caretaker',
      description: 'Feed your rabbit on 15 different days this season.',
      hook: 'Companions remember who keeps coming back.',
      cadence: ChallengeCadence.seasonal,
      metric: ChallengeMetric.feedRabbit,
      target: 15,
      cloverReward: 18,
    ),
  ];
}
