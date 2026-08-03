import '../models/day_log.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';

abstract class HabbitRepository {
  Stream<UserProfile> watchProfile();
  Stream<List<Habit>> watchHabits();
  Stream<DayLog> watchDay(String dayKey);

  Future<UserProfile> getProfile();
  Future<List<Habit>> getHabits();
  Future<DayLog> getDay(String dayKey);
  Future<Map<String, DayLog>> getDays(List<String> dayKeys);

  Future<Habit> upsertHabit(Habit habit);
  Future<void> archiveHabit(String habitId);
  Future<void> deleteHabit(String habitId);

  Future<void> setDayCompletion({
    required String dayKey,
    required String habitId,
    required bool completed,
    required int carrotDelta,
  });

  Future<void> updateDay(DayLog day);
  Future<void> updateProfile(UserProfile profile);

  bool get usesCloud;
  String get uid;
}
