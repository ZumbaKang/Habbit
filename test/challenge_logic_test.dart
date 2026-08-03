import 'package:flutter_test/flutter_test.dart';
import 'package:habbit/core/constants/app_constants.dart';
import 'package:habbit/core/utils/challenge_logic.dart';
import 'package:habbit/core/utils/day_keys.dart';
import 'package:habbit/core/utils/reward_logic.dart';
import 'package:habbit/data/models/challenge.dart';
import 'package:habbit/data/models/day_log.dart';
import 'package:habbit/data/models/habit.dart';
import 'package:habbit/data/models/user_profile.dart';

void main() {
  group('seasonFor', () {
    test('maps August to summer meadow', () {
      final season = seasonFor(DateTime(2026, 8, 3));
      expect(season.id, 'summer-2026');
      expect(season.label, contains('Summer'));
    });
  });

  group('pickDailyChallenges', () {
    test('always includes the 10k steps challenge', () {
      final picks = pickDailyChallenges('2026-08-03');
      expect(picks.any((c) => c.templateId == 'daily_steps_10k'), isTrue);
    });
  });

  group('metricProgress', () {
    test('counts step goal days', () {
      final days = [
        DayLog(dayKey: '2026-08-01', completions: {}, steps: 10000),
        DayLog(dayKey: '2026-08-02', completions: {}, steps: 4000),
        DayLog(dayKey: '2026-08-03', completions: {}, steps: 12000),
      ];
      final progress = metricProgress(
        metric: ChallengeMetric.stepGoalDays,
        days: days,
        scheduledByDay: const {},
      );
      expect(progress, 2);
    });
  });

  group('buildActiveChallenges', () {
    test('builds daily weekly and seasonal instances', () {
      final now = DateTime(2026, 8, 3);
      final habit = Habit(
        id: 'h1',
        title: 'Walk',
        weekdays: const [1, 2, 3, 4, 5, 6, 7],
        createdAt: now,
      );
      final todayKey = dayKeyFor(now);
      final days = {
        todayKey: DayLog(
          dayKey: todayKey,
          completions: {'h1': true},
          steps: AppConstants.dailyStepGoal,
          carrotsEarned: 1,
          fedRabbit: true,
        ),
      };
      final board = buildActiveChallenges(
        now: now,
        profile: UserProfile(uid: 'u', createdAt: now),
        days: days,
        habits: [habit],
      );
      expect(board.where((c) => c.definition.cadence == ChallengeCadence.daily), isNotEmpty);
      expect(board.where((c) => c.definition.cadence == ChallengeCadence.weekly), isNotEmpty);
      expect(board.where((c) => c.definition.cadence == ChallengeCadence.seasonal), isNotEmpty);
    });
  });

  group('rabbitStageForFeeds', () {
    test('levels up with feeds', () {
      expect(rabbitStageForFeeds(0), RabbitStage.hatchling);
      expect(rabbitStageForFeeds(3), RabbitStage.youngster);
      expect(rabbitStageForFeeds(10), RabbitStage.meadow);
      expect(rabbitStageForFeeds(25), RabbitStage.legend);
    });
  });

  group('comeback + shields', () {
    test('comeback requires 2 quiet days', () {
      final profile = UserProfile(
        uid: 'u',
        lastActiveDayKey: '2026-08-01',
        createdAt: DateTime(2026, 8, 1),
      );
      expect(isEligibleForComeback(profile: profile, todayKey: '2026-08-03'), isTrue);
      expect(isEligibleForComeback(profile: profile, todayKey: '2026-08-02'), isFalse);
    });

    test('buyStreakShield spends clovers', () {
      final profile = UserProfile(uid: 'u', clovers: 20, createdAt: DateTime(2026, 8, 1));
      final next = buyStreakShield(profile);
      expect(next.clovers, 20 - AppConstants.streakShieldCost);
      expect(next.carrots, 0);
      expect(next.streakShields, 1);
    });
  });
}
