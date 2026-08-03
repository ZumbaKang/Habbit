import '../constants/app_constants.dart';
import '../../data/models/habit.dart';
import '../../data/models/user_profile.dart';

class ToggleResult {
  const ToggleResult({
    required this.completed,
    required this.carrotDelta,
  });

  final bool completed;
  final int carrotDelta;
}

/// Returns whether the habit is now completed and the carrot delta to apply.
ToggleResult toggleCompletion({
  required bool currentlyCompleted,
}) {
  if (currentlyCompleted) {
    return const ToggleResult(
      completed: false,
      carrotDelta: -AppConstants.carrotsPerCompletion,
    );
  }
  return const ToggleResult(
    completed: true,
    carrotDelta: AppConstants.carrotsPerCompletion,
  );
}

int clampCarrots(int value) => value < 0 ? 0 : value;

double clampStat(double value) {
  if (value < 0) return 0;
  if (value > 100) return 100;
  return value;
}

/// Applies time-based hunger/happiness drift from the last feed (or now baseline).
UserProfile applyRabbitDrift(UserProfile profile, DateTime now) {
  final anchor = profile.rabbitLastFedAt ?? profile.createdAt;
  final hours = now.difference(anchor).inMinutes / 60.0;
  if (hours <= 0) return profile;

  final hunger = clampStat(profile.rabbitHunger + hours * AppConstants.hungerPerHour);
  final happiness = clampStat(profile.rabbitHappiness - hours * AppConstants.happinessDecayPerHour);
  return profile.copyWith(rabbitHunger: hunger, rabbitHappiness: happiness);
}

UserProfile feedRabbit(UserProfile profile, DateTime now) {
  if (profile.carrots < AppConstants.feedCost) {
    throw StateError('Not enough carrots');
  }
  final drifted = applyRabbitDrift(profile, now);
  return drifted.copyWith(
    carrots: drifted.carrots - AppConstants.feedCost,
    rabbitHunger: clampStat(drifted.rabbitHunger - AppConstants.feedHungerRelief),
    rabbitHappiness: clampStat(drifted.rabbitHappiness + AppConstants.feedHappinessBoost),
    rabbitLastFedAt: now,
    totalFeeds: drifted.totalFeeds + 1,
  );
}

UserProfile buyStreakShield(UserProfile profile) {
  if (profile.carrots < AppConstants.streakShieldCost) {
    throw StateError('Not enough carrots');
  }
  return profile.copyWith(
    carrots: profile.carrots - AppConstants.streakShieldCost,
    streakShields: profile.streakShields + 1,
  );
}

UserProfile claimCarrotReward({
  required UserProfile profile,
  required String rewardId,
  required int amount,
}) {
  if (profile.hasClaimed(rewardId)) {
    throw StateError('Reward already claimed');
  }
  final claims = Map<String, bool>.from(profile.claimedRewards)..[rewardId] = true;
  return profile.copyWith(
    carrots: clampCarrots(profile.carrots + amount),
    claimedRewards: claims,
  );
}

/// Claim many rewards in a single profile write (skips already-claimed ids).
UserProfile claimCarrotRewards({
  required UserProfile profile,
  required List<({String rewardId, int amount})> rewards,
}) {
  if (rewards.isEmpty) return profile;
  final claims = Map<String, bool>.from(profile.claimedRewards);
  var carrots = profile.carrots;
  for (final reward in rewards) {
    if (claims[reward.rewardId] == true) continue;
    claims[reward.rewardId] = true;
    carrots = clampCarrots(carrots + reward.amount);
  }
  return profile.copyWith(carrots: carrots, claimedRewards: claims);
}

int computeStreak({
  required Habit habit,
  required Map<String, bool> completionByDay,
  required DateTime today,
  required String Function(DateTime) dayKeyOf,
}) {
  var streak = 0;
  var cursor = DateTime(today.year, today.month, today.day);

  // If today is scheduled and not completed yet, start from yesterday.
  if (habit.isScheduledOn(cursor) && completionByDay[dayKeyOf(cursor)] != true) {
    cursor = cursor.subtract(const Duration(days: 1));
  }

  while (true) {
    if (!habit.isScheduledOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      // Skip non-scheduled days without breaking the streak.
      if (streak == 0 && cursor.isBefore(today.subtract(const Duration(days: 60)))) {
        break;
      }
      continue;
    }
    final key = dayKeyOf(cursor);
    if (completionByDay[key] == true) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
      continue;
    }
    break;
  }
  return streak;
}

String rabbitMoodLabel(double hunger, double happiness) {
  if (hunger >= 75) return 'Hungry';
  if (happiness >= 75 && hunger <= 35) return 'Thrilled';
  if (happiness >= 55) return 'Content';
  if (happiness >= 35) return 'Okay';
  return 'Lonely';
}
