import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/day_keys.dart';
import '../core/utils/reward_logic.dart' as rewards;
import 'firebase/firebase_bootstrap.dart';
import 'local/local_habbit_repository.dart';
import 'models/day_log.dart';
import 'models/habit.dart';
import 'models/user_profile.dart';
import 'repositories/firestore_habbit_repository.dart';
import 'repositories/habbit_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final habbitRepositoryProvider = FutureProvider<HabbitRepository>((ref) async {
  final prefs = ref.watch(sharedPreferencesProvider);

  if (FirebaseBootstrap.ready) {
    final user = await FirebaseBootstrap.ensureAnonymousUser();
    if (user != null) {
      final repo = FirestoreHabbitRepository(uid: user.uid);
      await repo.ensureProfile();
      return repo;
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

  Future<void> toggleToday(Habit habit) async {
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
  }

  Future<bool> feedCompanion() async {
    final profile = await _repo.getProfile();
    final now = DateTime.now();
    try {
      final next = rewards.feedRabbit(rewards.applyRabbitDrift(profile, now), now);
      await _repo.updateProfile(next);
      return true;
    } on StateError {
      return false;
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
    for (final entry in days.entries) entry.key: entry.value.isCompleted(habit.id),
  };
  return rewards.computeStreak(
    habit: habit,
    completionByDay: map,
    today: today,
    dayKeyOf: dayKeyFor,
  );
});
