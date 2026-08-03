import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/reward_logic.dart';
import '../../core/utils/rpg_logic.dart';
import '../models/day_log.dart';
import '../models/habit.dart';
import '../models/rabbit.dart';
import '../models/user_profile.dart';
import 'habbit_repository.dart';

class FirestoreHabbitRepository implements HabbitRepository {
  FirestoreHabbitRepository({
    required this.uid,
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  @override
  final String uid;
  final FirebaseFirestore _db;
  final _uuid = const Uuid();

  DocumentReference<Map<String, dynamic>> get _userRef => _db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _habitsRef => _userRef.collection('habits');
  CollectionReference<Map<String, dynamic>> get _daysRef => _userRef.collection('days');
  CollectionReference<Map<String, dynamic>> get _rabbitsRef => _userRef.collection('rabbits');
  CollectionReference<Map<String, dynamic>> get _arenaRef => _db.collection('arena');

  @override
  bool get usesCloud => true;

  Future<void> ensureProfile() async {
    final snap = await _userRef.get();
    if (!snap.exists) {
      final starterId = _uuid.v4();
      final profile = UserProfile(
        uid: uid,
        activeRabbitId: starterId,
        createdAt: DateTime.now(),
      );
      await _userRef.set(profile.toJson());
      await _rabbitsRef.doc(starterId).set(Rabbit.starter(id: starterId).toJson());
      return;
    }

    final rabbits = await _rabbitsRef.limit(1).get();
    if (rabbits.docs.isEmpty) {
      final starterId = _uuid.v4();
      await _rabbitsRef.doc(starterId).set(Rabbit.starter(id: starterId).toJson());
      await _userRef.set({'activeRabbitId': starterId}, SetOptions(merge: true));
    } else {
      final profile = UserProfile.fromJson(uid, snap.data()!);
      if (profile.activeRabbitId == null) {
        await _userRef.set(
          {'activeRabbitId': rabbits.docs.first.id},
          SetOptions(merge: true),
        );
      }
    }
  }

  @override
  Stream<UserProfile> watchProfile() {
    return _userRef.snapshots().asyncMap((snap) async {
      if (!snap.exists) {
        await ensureProfile();
        return UserProfile(uid: uid, createdAt: DateTime.now());
      }
      return UserProfile.fromJson(uid, snap.data()!);
    });
  }

  @override
  Stream<List<Habit>> watchHabits() {
    return _habitsRef.orderBy('sortOrder').snapshots().map((snap) {
      return snap.docs
          .map((d) => Habit.fromJson(d.id, d.data()))
          .where((h) => !h.archived)
          .toList();
    });
  }

  @override
  Stream<List<Rabbit>> watchRabbits() {
    return _rabbitsRef.snapshots().map((snap) {
      final list = snap.docs.map((d) => Rabbit.fromJson(d.id, d.data())).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }

  @override
  Stream<Rabbit?> watchActiveRabbit() {
    return watchProfile().asyncMap((profile) async {
      final id = profile.activeRabbitId;
      if (id == null) {
        final rabbits = await getRabbits();
        return rabbits.isEmpty ? null : rabbits.first;
      }
      final snap = await _rabbitsRef.doc(id).get();
      if (!snap.exists || snap.data() == null) return null;
      return Rabbit.fromJson(id, snap.data()!);
    });
  }

  @override
  Stream<DayLog> watchDay(String dayKey) {
    return _daysRef.doc(dayKey).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        return DayLog(dayKey: dayKey, completions: {});
      }
      return DayLog.fromJson(dayKey, snap.data()!);
    });
  }

  @override
  Future<UserProfile> getProfile() async {
    final snap = await _userRef.get();
    if (!snap.exists) {
      await ensureProfile();
      return UserProfile(uid: uid, createdAt: DateTime.now());
    }
    return UserProfile.fromJson(uid, snap.data()!);
  }

  @override
  Future<List<Habit>> getHabits() async {
    final snap = await _habitsRef.orderBy('sortOrder').get();
    return snap.docs
        .map((d) => Habit.fromJson(d.id, d.data()))
        .where((h) => !h.archived)
        .toList();
  }

  @override
  Future<List<Rabbit>> getRabbits() async {
    final snap = await _rabbitsRef.get();
    final list = snap.docs.map((d) => Rabbit.fromJson(d.id, d.data())).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  @override
  Future<Rabbit> getActiveRabbit() async {
    final profile = await getProfile();
    final id = profile.activeRabbitId;
    if (id != null) {
      final snap = await _rabbitsRef.doc(id).get();
      if (snap.exists && snap.data() != null) {
        return Rabbit.fromJson(id, snap.data()!);
      }
    }
    final rabbits = await getRabbits();
    if (rabbits.isEmpty) {
      await ensureProfile();
      return getActiveRabbit();
    }
    return rabbits.first;
  }

  @override
  Future<DayLog> getDay(String dayKey) async {
    final snap = await _daysRef.doc(dayKey).get();
    if (!snap.exists || snap.data() == null) {
      return DayLog(dayKey: dayKey, completions: {});
    }
    return DayLog.fromJson(dayKey, snap.data()!);
  }

  @override
  Future<Map<String, DayLog>> getDays(List<String> dayKeys) async {
    if (dayKeys.isEmpty) return {};
    final unique = dayKeys.toSet().toList();
    final snaps = await Future.wait(unique.map((key) => _daysRef.doc(key).get()));
    final result = <String, DayLog>{};
    for (var i = 0; i < unique.length; i++) {
      final key = unique[i];
      final snap = snaps[i];
      if (!snap.exists || snap.data() == null) {
        result[key] = DayLog(dayKey: key, completions: {});
      } else {
        result[key] = DayLog.fromJson(key, snap.data()!);
      }
    }
    return result;
  }

  @override
  Future<Map<String, DayLog>> getDaysBetween({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    // One collection read, then filter by dayKey range — much faster than N gets.
    final startKey =
        '${startInclusive.year.toString().padLeft(4, '0')}-${startInclusive.month.toString().padLeft(2, '0')}-${startInclusive.day.toString().padLeft(2, '0')}';
    final endKey =
        '${endExclusive.year.toString().padLeft(4, '0')}-${endExclusive.month.toString().padLeft(2, '0')}-${endExclusive.day.toString().padLeft(2, '0')}';

    final snap = await _daysRef.get();
    final result = <String, DayLog>{};
    for (final doc in snap.docs) {
      final key = doc.id;
      if (key.compareTo(startKey) >= 0 && key.compareTo(endKey) < 0) {
        result[key] = DayLog.fromJson(key, doc.data());
      }
    }
    return result;
  }

  @override
  Future<Habit> upsertHabit(Habit habit) async {
    final id = habit.id.isEmpty ? _uuid.v4() : habit.id;
    final count = (await _habitsRef.count().get()).count ?? 0;
    final saved = habit.copyWith(
      id: id,
      sortOrder: habit.sortOrder == 0 ? count : habit.sortOrder,
    );
    await _habitsRef.doc(id).set(saved.toJson(), SetOptions(merge: true));
    return saved;
  }

  @override
  Future<void> archiveHabit(String habitId) async {
    await _habitsRef.doc(habitId).set({'archived': true}, SetOptions(merge: true));
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    await _habitsRef.doc(habitId).delete();
  }

  @override
  Future<void> setDayCompletion({
    required String dayKey,
    required String habitId,
    required bool completed,
    required int carrotDelta,
    required int cloverDelta,
  }) async {
    final dayRef = _daysRef.doc(dayKey);
    await _db.runTransaction((tx) async {
      final daySnap = await tx.get(dayRef);
      final userSnap = await tx.get(_userRef);

      final day = daySnap.exists && daySnap.data() != null
          ? DayLog.fromJson(dayKey, daySnap.data()!)
          : DayLog(dayKey: dayKey, completions: {});
      final profile = userSnap.exists && userSnap.data() != null
          ? UserProfile.fromJson(uid, userSnap.data()!)
          : UserProfile(uid: uid, createdAt: DateTime.now());

      final completions = Map<String, bool>.from(day.completions);
      if (completed) {
        completions[habitId] = true;
      } else {
        completions.remove(habitId);
      }

      final nextDay = day.copyWith(
        completions: completions,
        carrotsEarned: clampCarrots(day.carrotsEarned + carrotDelta),
        updatedAt: DateTime.now(),
      );
      final nextProfile = profile.copyWith(
        carrots: clampCarrots(profile.carrots + carrotDelta),
        clovers: clampClovers(profile.clovers + cloverDelta),
      );

      tx.set(dayRef, nextDay.toJson(), SetOptions(merge: true));
      tx.set(_userRef, nextProfile.toJson(), SetOptions(merge: true));
    });
  }

  @override
  Future<void> updateDay(DayLog day) async {
    await _daysRef.doc(day.dayKey).set(
          day.copyWith(updatedAt: DateTime.now()).toJson(),
          SetOptions(merge: true),
        );
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    await _userRef.set(profile.toJson(), SetOptions(merge: true));
  }

  @override
  Future<void> upsertRabbit(Rabbit rabbit) async {
    await _rabbitsRef.doc(rabbit.id).set(rabbit.toJson(), SetOptions(merge: true));
  }

  @override
  Future<void> setActiveRabbit(String rabbitId) async {
    await _userRef.set({'activeRabbitId': rabbitId}, SetOptions(merge: true));
  }

  @override
  Future<void> publishArenaFighter(ArenaFighter fighter) async {
    await _arenaRef.doc(fighter.uid).set(fighter.toJson(), SetOptions(merge: true));
  }

  @override
  Future<List<ArenaFighter>> fetchArenaOpponents({
    required String excludeUid,
    int limit = 8,
  }) async {
    try {
      final snap = await _arenaRef.limit(24).get();
      final list = snap.docs
          .map((d) => ArenaFighter.fromJson(d.data()))
          .where((f) => f.uid != excludeUid)
          .toList();
      if (list.isEmpty) {
        final rabbit = await getActiveRabbit();
        final profile = await getProfile();
        return fallbackNpcOpponents(rabbit, profile.arenaRating);
      }
      list.shuffle();
      return list.take(limit).toList();
    } catch (_) {
      final rabbit = await getActiveRabbit();
      final profile = await getProfile();
      return fallbackNpcOpponents(rabbit, profile.arenaRating);
    }
  }
}
