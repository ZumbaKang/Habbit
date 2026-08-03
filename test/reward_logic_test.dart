import 'package:flutter_test/flutter_test.dart';
import 'package:habbit/core/constants/app_constants.dart';
import 'package:habbit/core/utils/day_keys.dart';
import 'package:habbit/core/utils/reward_logic.dart';
import 'package:habbit/data/models/habit.dart';
import 'package:habbit/data/models/user_profile.dart';

void main() {
  group('dayKeyFor', () {
    test('formats local calendar day', () {
      expect(dayKeyFor(DateTime(2026, 8, 3, 23, 15)), '2026-08-03');
    });
  });

  group('toggleCompletion', () {
    test('earns a carrot and clover when completing', () {
      final result = toggleCompletion(currentlyCompleted: false);
      expect(result.completed, isTrue);
      expect(result.carrotDelta, AppConstants.carrotsPerCompletion);
      expect(result.cloverDelta, AppConstants.cloversPerCompletion);
    });

    test('removes carrot and clover when uncompleting', () {
      final result = toggleCompletion(currentlyCompleted: true);
      expect(result.completed, isFalse);
      expect(result.carrotDelta, -AppConstants.carrotsPerCompletion);
      expect(result.cloverDelta, -AppConstants.cloversPerCompletion);
    });
  });

  group('buyStreakShield', () {
    test('spends clovers not carrots', () {
      final profile = UserProfile(
        uid: 'u1',
        carrots: 20,
        clovers: 10,
        createdAt: DateTime(2026, 8, 3),
      );
      final next = buyStreakShield(profile);
      expect(next.clovers, 10 - AppConstants.streakShieldCost);
      expect(next.carrots, 20);
      expect(next.streakShields, 1);
    });
  });

  group('feedRabbit', () {
    test('spends carrots and improves mood', () {
      final now = DateTime(2026, 8, 3, 12);
      final profile = UserProfile(
        uid: 'u1',
        carrots: 10,
        rabbitHunger: 80,
        rabbitHappiness: 40,
        rabbitLastFedAt: now,
        createdAt: now,
      );

      final fed = feedRabbit(profile, now);
      expect(fed.carrots, 10 - AppConstants.feedCost);
      expect(fed.rabbitHunger, lessThan(profile.rabbitHunger));
      expect(fed.rabbitHappiness, greaterThan(profile.rabbitHappiness));
      expect(fed.rabbitLastFedAt, now);
    });

    test('throws when not enough carrots', () {
      final now = DateTime(2026, 8, 3, 12);
      final profile = UserProfile(
        uid: 'u1',
        carrots: 1,
        rabbitLastFedAt: now,
        createdAt: now,
      );
      expect(() => feedRabbit(profile, now), throwsStateError);
    });
  });

  group('computeStreak', () {
    test('counts consecutive scheduled completions', () {
      final habit = Habit(
        id: 'h1',
        title: 'Stretch',
        weekdays: const [1, 2, 3, 4, 5, 6, 7],
        createdAt: DateTime(2026, 1, 1),
      );
      final today = DateTime(2026, 8, 3);
      final map = {
        '2026-08-03': true,
        '2026-08-02': true,
        '2026-08-01': true,
        '2026-07-31': false,
      };

      final streak = computeStreak(
        habit: habit,
        completionByDay: map,
        today: today,
        dayKeyOf: dayKeyFor,
      );
      expect(streak, 3);
    });

    test('starts from yesterday when today is unfinished', () {
      final habit = Habit(
        id: 'h1',
        title: 'Read',
        weekdays: const [1, 2, 3, 4, 5, 6, 7],
        createdAt: DateTime(2026, 1, 1),
      );
      final today = DateTime(2026, 8, 3);
      final map = {
        '2026-08-03': false,
        '2026-08-02': true,
        '2026-08-01': true,
      };

      final streak = computeStreak(
        habit: habit,
        completionByDay: map,
        today: today,
        dayKeyOf: dayKeyFor,
      );
      expect(streak, 2);
    });
  });

  group('rabbitMoodLabel', () {
    test('reports hungry when hunger is high', () {
      expect(rabbitMoodLabel(80, 60), 'Hungry');
    });
  });
}
