import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/challenge_logic.dart';
import '../core/utils/day_keys.dart';
import '../core/utils/reward_logic.dart' as rewards;
import 'firebase/firebase_bootstrap.dart';
import 'local/local_habbit_repository.dart';
import 'models/challenge.dart';
import 'models/day_log.dart';
import 'models/habit.dart';
import 'models/user_profile.dart';
import 'repositories/firestore_habbit_repository.dart';
import 'repositories/habbit_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// When true, skip Firestore and use on-device storage (set from error screens).
final forceLocalFallbackProvider = ValueNotifier<bool>(false);

final habbitRepositoryProvider = FutureProvider<HabbitRepository>((ref) async {
  final prefs = ref.watch(sharedPreferencesProvider);

  if (forceLocalFallbackProvider.value) {
    return LocalHabbitRepository(prefs);
  }

  if (FirebaseBootstrap.ready) {
    final user = await FirebaseBootstrap.ensureAnonymousUser();
    if (user != null) {
      final repo = FirestoreHabbitRepository(uid: user.uid);
      try {
        await repo.ensureProfile().timeout(const Duration(seconds: 12));
        return repo;
      } catch (e) {
        // Surface permission / network failures to the startup screen.
        throw Exception(
          'Firestore blocked startup ($e). '
          'Publish the rules from firestore/firestore.rules in Firebase Console.',
        );
      }
    }
  }

  return LocalHabbitRepository(prefs);
});

final repositoryProvider = Provider<HabbitRepository>((ref) {
  return ref.watch(habbitRepositoryProvider).requireValue;
});

final profileProvider = StreamProvider<UserProfile>((ref) {
  final repo = ref.watch(repositoryProvider);
  return repo.watchProfile().map((p) => rewards.applyRabbitDrift(p, DateTime.now()));
});

final habitsProvider = StreamProvider<List<Habit>>((ref) {
  return ref.watch(repositoryProvider).watchHabits();
});

final todayKeyProvider = Provider<String>((ref) => dayKeyFor(DateTime.now()));

final todayLogProvider = StreamProvider<DayLog>((ref) {
  final key = ref.watch(todayKeyProvider);
  return ref.watch(repositoryProvider).watchDay(key);
});

final todayHabitsProvider = Provider<AsyncValue<List<Habit>>>((ref) {
  final habitsAsync = ref.watch(habitsProvider);
  return habitsAsync.whenData((habits) {
    final today = DateTime.now();
    return habits.where((h) => h.isScheduledOn(today)).toList();
  });
});

final rabbitStageProvider = Provider<AsyncValue<RabbitStage>>((ref) {
  final profile = ref.watch(profileProvider);
  return profile.whenData((p) => rabbitStageForFeeds(p.totalFeeds));
});

final challengeBoardProvider = FutureProvider<List<ChallengeInstance>>((ref) async {
  final repo = ref.watch(repositoryProvider);
  // Refresh when today/profile change.
  ref.watch(todayLogProvider);
  ref.watch(profileProvider);
  ref.watch(habitsProvider);

  final profile = await repo.getProfile();
  final habits = await repo.getHabits();
  final now = DateTime.now();
  final season = seasonFor(now);
  final weekStart = startOfIsoWeek(now);
  final rangeStart = season.start.isBefore(now.subtract(const Duration(days: 120)))
      ? now.subtract(const Duration(days: 120))
      : season.start;
  final keys = <String>{
    ...previousDayKeys(now, now.difference(rangeStart).inDays + 1),
    ...List.generate(7, (i) => dayKeyFor(weekStart.add(Duration(days: i)))),
  };
  final days = await repo.getDays(keys.toList());
  return buildActiveChallenges(
    now: now,
    profile: rewards.applyRabbitDrift(profile, now),
    days: days,
    habits: habits,
  );
});

class HabitController {
  HabitController(this._ref);

  final Ref _ref;

  HabbitRepository get _repo => _ref.read(repositoryProvider);

  Future<void> upsert({
    String? id,
    required String title,
    required List<int> weekdays,
  }) async {
    final habit = Habit(
      id: id ?? '',
      title: title.trim(),
      weekdays: weekdays,
      createdAt: DateTime.now(),
    );
    await _repo.upsertHabit(habit);
  }

  Future<void> archive(String id) => _repo.archiveHabit(id);

  Future<String?> toggleToday(Habit habit) async {
    final key = dayKeyFor(DateTime.now());
    final day = await _repo.getDay(key);
    final currently = day.isCompleted(habit.id);
    final result = rewards.toggleCompletion(currentlyCompleted: currently);
    await _repo.setDayCompletion(
      dayKey: key,
      habitId: habit.id,
      completed: result.completed,
      carrotDelta: result.carrotDelta,
    );

    // Perfect-day bonus after completing the last scheduled habit.
    if (result.completed) {
      final habits = await _repo.getHabits();
      final scheduled = habits.where((h) => h.isScheduledOn(DateTime.now())).toList();
      final updated = await _repo.getDay(key);
      if (!updated.perfectDayBonusClaimed &&
          isPerfectDay(day: updated, scheduledHabits: scheduled)) {
        final profile = await _repo.getProfile();
        await _repo.updateDay(
          updated.copyWith(
            perfectDayBonusClaimed: true,
            carrotsEarned: updated.carrotsEarned + AppConstants.perfectDayBonus,
          ),
        );
        await _repo.updateProfile(
          profile.copyWith(
            carrots: rewards.clampCarrots(profile.carrots + AppConstants.perfectDayBonus),
          ),
        );
        return 'Perfect day! +${AppConstants.perfectDayBonus} bonus carrots';
      }
    }
    return null;
  }

  Future<bool> feedCompanion() async {
    final profile = await _repo.getProfile();
    final now = DateTime.now();
    final key = dayKeyFor(now);
    try {
      final next = rewards.feedRabbit(rewards.applyRabbitDrift(profile, now), now);
      await _repo.updateProfile(next);
      final day = await _repo.getDay(key);
      await _repo.updateDay(day.copyWith(fedRabbit: true));
      _ref.invalidate(challengeBoardProvider);
      return true;
    } on StateError {
      return false;
    }
  }

  Future<void> setTodaySteps(int steps) async {
    final key = dayKeyFor(DateTime.now());
    final day = await _repo.getDay(key);
    await _repo.updateDay(day.copyWith(steps: steps < 0 ? 0 : steps));
    await touchActiveDay();
    _ref.invalidate(challengeBoardProvider);
  }

  Future<bool> claimChallenge(ChallengeInstance challenge) async {
    if (!challenge.claimable) return false;
    final profile = await _repo.getProfile();
    try {
      final next = rewards.claimCarrotReward(
        profile: profile,
        rewardId: challenge.id,
        amount: challenge.definition.carrotReward,
      );
      await _repo.updateProfile(next);
      _ref.invalidate(challengeBoardProvider);
      return true;
    } on StateError {
      return false;
    }
  }

  Future<bool> buyShield() async {
    final profile = await _repo.getProfile();
    try {
      await _repo.updateProfile(rewards.buyStreakShield(profile));
      return true;
    } on StateError {
      return false;
    }
  }

  Future<bool> useShieldOnMissedDay() async {
    final profile = await _repo.getProfile();
    if (profile.streakShields <= 0) return false;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final key = dayKeyFor(yesterday);
    final day = await _repo.getDay(key);
    if (day.shieldUsed) return false;
    await _repo.updateDay(day.copyWith(shieldUsed: true));
    await _repo.updateProfile(profile.copyWith(streakShields: profile.streakShields - 1));
    return true;
  }

  Future<String?> maybeGrantComebackBonus() async {
    final todayKey = dayKeyFor(DateTime.now());
    final profile = await _repo.getProfile();
    if (isEligibleForComeback(profile: profile, todayKey: todayKey)) {
      final claimed = rewards.claimCarrotReward(
        profile: profile,
        rewardId: 'comeback:$todayKey',
        amount: AppConstants.comebackBonus,
      ).copyWith(lastActiveDayKey: todayKey);
      await _repo.updateProfile(claimed);
      return 'Welcome back! +${AppConstants.comebackBonus} carrots';
    }
    if (profile.lastActiveDayKey != todayKey) {
      await _repo.updateProfile(profile.copyWith(lastActiveDayKey: todayKey));
    }
    return null;
  }

  Future<void> touchActiveDay() async {
    final todayKey = dayKeyFor(DateTime.now());
    final profile = await _repo.getProfile();
    if (profile.lastActiveDayKey != todayKey) {
      await _repo.updateProfile(profile.copyWith(lastActiveDayKey: todayKey));
    }
  }
}

final habitControllerProvider = Provider<HabitController>((ref) => HabitController(ref));

final streakProvider = FutureProvider.family<int, Habit>((ref, habit) async {
  final repo = ref.watch(repositoryProvider);
  final today = DateTime.now();
  final keys = previousDayKeys(today, 60);
  final days = await repo.getDays(keys);
  final map = <String, bool>{
    for (final entry in days.entries)
      entry.key: entry.value.isCompleted(habit.id) || entry.value.shieldUsed,
  };
  return rewards.computeStreak(
    habit: habit,
    completionByDay: map,
    today: today,
    dayKeyOf: dayKeyFor,
  );
});
