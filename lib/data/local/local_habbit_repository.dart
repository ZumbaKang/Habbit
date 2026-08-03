import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/day_keys.dart';
import '../../core/utils/reward_logic.dart';
import '../../core/utils/rpg_logic.dart';
import '../models/day_log.dart';
import '../models/habit.dart';
import '../models/rabbit.dart';
import '../models/user_profile.dart';
import '../repositories/habbit_repository.dart';

class LocalHabbitRepository implements HabbitRepository {
  LocalHabbitRepository(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;
  final _uuid = const Uuid();

  late UserProfile _profile;
  final Map<String, Habit> _habits = {};
  final Map<String, DayLog> _days = {};
  final Map<String, Rabbit> _rabbits = {};
  final Map<String, ArenaFighter> _arena = {};

  final _profileController = StreamController<UserProfile>.broadcast();
  final _habitsController = StreamController<List<Habit>>.broadcast();
  final _rabbitsController = StreamController<List<Rabbit>>.broadcast();
  final _activeRabbitController = StreamController<Rabbit?>.broadcast();
  final _dayControllers = <String, StreamController<DayLog>>{};

  @override
  bool get usesCloud => false;

  @override
  String get uid => _profile.uid;

  void _ensureStarterRabbit() {
    if (_rabbits.isNotEmpty) {
      _profile = _profile.copyWith(
        activeRabbitId: _profile.activeRabbitId ?? _rabbits.keys.first,
      );
      return;
    }
    final id = _uuid.v4();
    _rabbits[id] = Rabbit.starter(id: id);
    _profile = _profile.copyWith(activeRabbitId: id);
  }

  void _load() {
    final raw = _prefs.getString(AppConstants.prefsDataKey);
    var uid = _prefs.getString(AppConstants.prefsLocalUidKey);
    uid ??= _uuid.v4();
    _prefs.setString(AppConstants.prefsLocalUidKey, uid);

    if (raw == null) {
      _profile = UserProfile(uid: uid, createdAt: DateTime.now());
      _ensureStarterRabbit();
      _persist();
      return;
    }

    final map = jsonDecode(raw) as Map<String, dynamic>;
    _profile = UserProfile.fromJson(uid, (map['profile'] as Map?)?.cast<String, dynamic>() ?? {});
    final habits = (map['habits'] as Map?)?.cast<String, dynamic>() ?? {};
    habits.forEach((id, value) {
      _habits[id] = Habit.fromJson(id, (value as Map).cast<String, dynamic>());
    });
    final days = (map['days'] as Map?)?.cast<String, dynamic>() ?? {};
    days.forEach((key, value) {
      _days[key] = DayLog.fromJson(key, (value as Map).cast<String, dynamic>());
    });
    final rabbits = (map['rabbits'] as Map?)?.cast<String, dynamic>() ?? {};
    rabbits.forEach((id, value) {
      _rabbits[id] = Rabbit.fromJson(id, (value as Map).cast<String, dynamic>());
    });
    final arena = (map['arena'] as Map?)?.cast<String, dynamic>() ?? {};
    arena.forEach((id, value) {
      _arena[id] = ArenaFighter.fromJson((value as Map).cast<String, dynamic>());
    });
    _ensureStarterRabbit();
  }

  Future<void> _persist() async {
    final payload = {
      'profile': _profile.toJson(),
      'habits': _habits.map((k, v) => MapEntry(k, v.toJson())),
      'days': _days.map((k, v) => MapEntry(k, v.toJson())),
      'rabbits': _rabbits.map((k, v) => MapEntry(k, v.toJson())),
      'arena': _arena.map((k, v) => MapEntry(k, v.toJson())),
    };
    await _prefs.setString(AppConstants.prefsDataKey, jsonEncode(payload));
  }

  List<Habit> _sortedHabits() {
    final list = _habits.values.where((h) => !h.archived).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }

  List<Rabbit> _rabbitList() {
    final list = _rabbits.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  Rabbit? _active() {
    final id = _profile.activeRabbitId;
    if (id != null && _rabbits.containsKey(id)) return _rabbits[id];
    return _rabbits.values.isEmpty ? null : _rabbits.values.first;
  }

  void _emitProfile() => _profileController.add(_profile);
  void _emitHabits() => _habitsController.add(_sortedHabits());
  void _emitRabbits() {
    _rabbitsController.add(_rabbitList());
    _activeRabbitController.add(_active());
  }

  void _emitDay(String dayKey) {
    final log = _days[dayKey] ?? DayLog(dayKey: dayKey, completions: {});
    _dayControllers[dayKey]?.add(log);
  }

  @override
  Stream<UserProfile> watchProfile() {
    scheduleMicrotask(_emitProfile);
    return _profileController.stream;
  }

  @override
  Stream<List<Habit>> watchHabits() {
    scheduleMicrotask(_emitHabits);
    return _habitsController.stream;
  }

  @override
  Stream<List<Rabbit>> watchRabbits() {
    scheduleMicrotask(_emitRabbits);
    return _rabbitsController.stream;
  }

  @override
  Stream<Rabbit?> watchActiveRabbit() {
    scheduleMicrotask(_emitRabbits);
    return _activeRabbitController.stream;
  }

  @override
  Stream<DayLog> watchDay(String dayKey) {
    final controller = _dayControllers.putIfAbsent(
      dayKey,
      () => StreamController<DayLog>.broadcast(),
    );
    scheduleMicrotask(() => _emitDay(dayKey));
    return controller.stream;
  }

  @override
  Future<UserProfile> getProfile() async => _profile;

  @override
  Future<List<Habit>> getHabits() async => _sortedHabits();

  @override
  Future<List<Rabbit>> getRabbits() async => _rabbitList();

  @override
  Future<Rabbit> getActiveRabbit() async {
    _ensureStarterRabbit();
    return _active()!;
  }

  @override
  Future<DayLog> getDay(String dayKey) async =>
      _days[dayKey] ?? DayLog(dayKey: dayKey, completions: {});

  @override
  Future<Map<String, DayLog>> getDays(List<String> dayKeys) async {
    return {
      for (final key in dayKeys) key: _days[key] ?? DayLog(dayKey: key, completions: {}),
    };
  }

  @override
  Future<Map<String, DayLog>> getDaysBetween({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final keys = <String>[];
    var cursor = DateTime(startInclusive.year, startInclusive.month, startInclusive.day);
    final end = DateTime(endExclusive.year, endExclusive.month, endExclusive.day);
    while (cursor.isBefore(end)) {
      keys.add(dayKeyFor(cursor));
      cursor = cursor.add(const Duration(days: 1));
    }
    return getDays(keys);
  }

  @override
  Future<Habit> upsertHabit(Habit habit) async {
    final id = habit.id.isEmpty ? _uuid.v4() : habit.id;
    final saved = habit.copyWith(
      id: id,
      sortOrder: habit.sortOrder == 0 ? _habits.length : habit.sortOrder,
    );
    _habits[id] = saved;
    await _persist();
    _emitHabits();
    return saved;
  }

  @override
  Future<void> archiveHabit(String habitId) async {
    final habit = _habits[habitId];
    if (habit == null) return;
    _habits[habitId] = habit.copyWith(archived: true);
    await _persist();
    _emitHabits();
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    _habits.remove(habitId);
    await _persist();
    _emitHabits();
  }

  @override
  Future<void> setDayCompletion({
    required String dayKey,
    required String habitId,
    required bool completed,
    required int carrotDelta,
    required int cloverDelta,
  }) async {
    final existing = _days[dayKey] ?? DayLog(dayKey: dayKey, completions: {});
    final completions = Map<String, bool>.from(existing.completions);
    if (completed) {
      completions[habitId] = true;
    } else {
      completions.remove(habitId);
    }
    _days[dayKey] = existing.copyWith(
      completions: completions,
      carrotsEarned: clampCarrots(existing.carrotsEarned + carrotDelta),
      updatedAt: DateTime.now(),
    );
    _profile = _profile.copyWith(
      carrots: clampCarrots(_profile.carrots + carrotDelta),
      clovers: clampClovers(_profile.clovers + cloverDelta),
    );
    await _persist();
    _emitDay(dayKey);
    _emitProfile();
  }

  @override
  Future<void> updateDay(DayLog day) async {
    _days[day.dayKey] = day.copyWith(updatedAt: DateTime.now());
    await _persist();
    _emitDay(day.dayKey);
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await _persist();
    _emitProfile();
    _emitRabbits();
  }

  @override
  Future<void> upsertRabbit(Rabbit rabbit) async {
    _rabbits[rabbit.id] = rabbit;
    await _persist();
    _emitRabbits();
  }

  @override
  Future<void> setActiveRabbit(String rabbitId) async {
    if (!_rabbits.containsKey(rabbitId)) return;
    _profile = _profile.copyWith(activeRabbitId: rabbitId);
    await _persist();
    _emitProfile();
    _emitRabbits();
  }

  @override
  Future<void> publishArenaFighter(ArenaFighter fighter) async {
    _arena[fighter.uid] = fighter;
    await _persist();
  }

  @override
  Future<List<ArenaFighter>> fetchArenaOpponents({
    required String excludeUid,
    int limit = 8,
  }) async {
    final list = _arena.values.where((f) => f.uid != excludeUid).toList();
    if (list.isEmpty) {
      final rabbit = await getActiveRabbit();
      return fallbackNpcOpponents(rabbit, _profile.arenaRating);
    }
    list.shuffle();
    return list.take(limit).toList();
  }
}
