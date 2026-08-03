import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/reward_logic.dart';
import '../models/day_log.dart';
import '../models/habit.dart';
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

  @override
  bool get usesCloud => true;

  Future<void> ensureProfile() async {
    final snap = await _userRef.get();
    if (!snap.exists) {
      final profile = UserProfile(uid: uid, createdAt: DateTime.now());
      await _userRef.set(profile.toJson());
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
  Future<DayLog> getDay(String dayKey) async {
    final snap = await _daysRef.doc(dayKey).get();
    if (!snap.exists || snap.data() == null) {
      return DayLog(dayKey: dayKey, completions: {});
    }
    return DayLog.fromJson(dayKey, snap.data()!);
  }

  @override
  Future<Map<String, DayLog>> getDays(List<String> dayKeys) async {
    final result = <String, DayLog>{};
    for (final key in dayKeys) {
      result[key] = await getDay(key);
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
}
