import '../models/day_log.dart';
import '../models/habit.dart';
import '../models/rabbit.dart';
import '../models/user_profile.dart';

abstract class HabbitRepository {
  Stream<UserProfile> watchProfile();
  Stream<List<Habit>> watchHabits();
  Stream<DayLog> watchDay(String dayKey);
  Stream<List<Rabbit>> watchRabbits();
  Stream<Rabbit?> watchActiveRabbit();

  Future<UserProfile> getProfile();
  Future<List<Habit>> getHabits();
  Future<DayLog> getDay(String dayKey);
  Future<Map<String, DayLog>> getDays(List<String> dayKeys);

  /// Faster range load for challenge boards (avoids N sequential reads).
  Future<Map<String, DayLog>> getDaysBetween({
    required DateTime startInclusive,
    required DateTime endExclusive,
  });
  Future<List<Rabbit>> getRabbits();
  Future<Rabbit> getActiveRabbit();

  Future<Habit> upsertHabit(Habit habit);
  Future<void> archiveHabit(String habitId);
  Future<void> deleteHabit(String habitId);

  Future<void> setDayCompletion({
    required String dayKey,
    required String habitId,
    required bool completed,
    required int carrotDelta,
    required int cloverDelta,
  });

  Future<void> updateDay(DayLog day);
  Future<void> updateProfile(UserProfile profile);
  Future<void> upsertRabbit(Rabbit rabbit);
  Future<void> setActiveRabbit(String rabbitId);

  Future<void> publishArenaFighter(ArenaFighter fighter);
  Future<List<ArenaFighter>> fetchArenaOpponents({required String excludeUid, int limit = 8});

  bool get usesCloud;
  String get uid;
}
