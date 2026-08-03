import '../../data/challenges/challenge_catalog.dart';
import '../../data/models/challenge.dart';
import '../../data/models/day_log.dart';
import '../../data/models/habit.dart';
import '../../data/models/user_profile.dart';
import '../constants/app_constants.dart';
import 'day_keys.dart';

class SeasonWindow {
  const SeasonWindow({
    required this.id,
    required this.label,
    required this.start,
    required this.end,
  });

  final String id;
  final String label;
  final DateTime start;
  final DateTime end;
}

SeasonWindow seasonFor(DateTime date) {
  final y = date.year;
  final month = date.month;
  if (month >= 3 && month <= 5) {
    return SeasonWindow(
      id: 'spring-$y',
      label: 'Spring Bloom $y',
      start: DateTime(y, 3, 1),
      end: DateTime(y, 6, 1),
    );
  }
  if (month >= 6 && month <= 8) {
    return SeasonWindow(
      id: 'summer-$y',
      label: 'Summer Meadow $y',
      start: DateTime(y, 6, 1),
      end: DateTime(y, 9, 1),
    );
  }
  if (month >= 9 && month <= 11) {
    return SeasonWindow(
      id: 'fall-$y',
      label: 'Harvest Hop $y',
      start: DateTime(y, 9, 1),
      end: DateTime(y, 12, 1),
    );
  }
  final startYear = month == 12 ? y : y - 1;
  return SeasonWindow(
    id: 'winter-$startYear',
    label: 'Winter Burrow $startYear',
    start: DateTime(startYear, 12, 1),
    end: DateTime(startYear + 1, 3, 1),
  );
}

String isoWeekId(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  // ISO week: Thursday determines year; week starts Monday.
  final thursday = day.add(Duration(days: 4 - day.weekday));
  final firstThursday = DateTime(thursday.year, 1, 4);
  final firstWeekMonday = firstThursday.subtract(Duration(days: firstThursday.weekday - 1));
  final week = ((day.difference(firstWeekMonday).inDays) ~/ 7) + 1;
  return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
}

DateTime startOfIsoWeek(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return day.subtract(Duration(days: day.weekday - 1));
}

int _stablePick(String seed, int modulo) {
  var hash = 0;
  for (final code in seed.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return modulo == 0 ? 0 : hash % modulo;
}

List<ChallengeDefinition> pickDailyChallenges(String dayKey, {int count = 3}) {
  final pool = List<ChallengeDefinition>.from(ChallengeCatalog.dailyPool);
  if (pool.isEmpty) return const [];
  final start = _stablePick(dayKey, pool.length);
  final picked = <ChallengeDefinition>[];
  for (var i = 0; i < count && i < pool.length; i++) {
    picked.add(pool[(start + i) % pool.length]);
  }
  // Always include the 10k steps challenge for habit-forming pressure.
  if (!picked.any((c) => c.templateId == 'daily_steps_10k')) {
    final steps = ChallengeCatalog.dailyPool.firstWhere(
      (c) => c.templateId == 'daily_steps_10k',
    );
    if (picked.isNotEmpty) {
      picked[picked.length - 1] = steps;
    } else {
      picked.add(steps);
    }
  }
  return picked;
}

List<ChallengeDefinition> pickWeeklyChallenges(String weekId) {
  final pool = ChallengeCatalog.weeklyPool;
  if (pool.length <= 2) return pool;
  final start = _stablePick(weekId, pool.length);
  return [pool[start % pool.length], pool[(start + 1) % pool.length]];
}

List<ChallengeDefinition> pickSeasonalChallenges(String seasonId) {
  return ChallengeCatalog.seasonalPool;
}

bool isPerfectDay({
  required DayLog day,
  required List<Habit> scheduledHabits,
}) {
  if (scheduledHabits.isEmpty) return false;
  return scheduledHabits.every((h) => day.isCompleted(h.id));
}

int metricProgress({
  required ChallengeMetric metric,
  required List<DayLog> days,
  required Map<String, List<Habit>> scheduledByDay,
}) {
  switch (metric) {
    case ChallengeMetric.habitCompletions:
      return days.fold<int>(0, (sum, d) => sum + d.completionCount);
    case ChallengeMetric.steps:
      return days.fold<int>(0, (sum, d) => sum + d.steps);
    case ChallengeMetric.feedRabbit:
      return days.where((d) => d.fedRabbit).length;
    case ChallengeMetric.carrotsEarned:
      return days.fold<int>(0, (sum, d) => sum + d.carrotsEarned);
    case ChallengeMetric.perfectDays:
      return days.where((d) {
        final scheduled = scheduledByDay[d.dayKey] ?? const <Habit>[];
        return isPerfectDay(day: d, scheduledHabits: scheduled);
      }).length;
    case ChallengeMetric.stepGoalDays:
      return days.where((d) => d.steps >= AppConstants.dailyStepGoal).length;
  }
}

List<DayLog> daysInRange({
  required Map<String, DayLog> allDays,
  required DateTime start,
  required DateTime endExclusive,
}) {
  final result = <DayLog>[];
  var cursor = DateTime(start.year, start.month, start.day);
  while (cursor.isBefore(endExclusive)) {
    final key = dayKeyFor(cursor);
    result.add(allDays[key] ?? DayLog(dayKey: key, completions: {}));
    cursor = cursor.add(const Duration(days: 1));
  }
  return result;
}

RabbitStage rabbitStageForFeeds(int totalFeeds) {
  if (totalFeeds >= 25) return RabbitStage.legend;
  if (totalFeeds >= 10) return RabbitStage.meadow;
  if (totalFeeds >= 3) return RabbitStage.youngster;
  return RabbitStage.hatchling;
}

bool isEligibleForComeback({
  required UserProfile profile,
  required String todayKey,
}) {
  final last = profile.lastActiveDayKey;
  if (last == null || last.isEmpty) return false;
  if (last == todayKey) return false;
  if (profile.hasClaimed('comeback:$todayKey')) return false;
  final lastDate = dateFromDayKey(last);
  final today = dateFromDayKey(todayKey);
  return today.difference(lastDate).inDays >= 2;
}

List<ChallengeInstance> buildActiveChallenges({
  required DateTime now,
  required UserProfile profile,
  required Map<String, DayLog> days,
  required List<Habit> habits,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final todayKey = dayKeyFor(today);
  final weekId = isoWeekId(today);
  final weekStart = startOfIsoWeek(today);
  final weekEnd = weekStart.add(const Duration(days: 7));
  final season = seasonFor(today);

  List<Habit> scheduledOn(DateTime date) =>
      habits.where((h) => h.isScheduledOn(date)).toList();

  Map<String, List<Habit>> scheduleMapFor(List<DayLog> logs) {
    final map = <String, List<Habit>>{};
    for (final log in logs) {
      map[log.dayKey] = scheduledOn(dateFromDayKey(log.dayKey));
    }
    return map;
  }

  ChallengeInstance instantiate({
    required ChallengeDefinition definition,
    required String periodId,
    required String periodLabel,
    required List<DayLog> periodDays,
  }) {
    final id = '${definition.cadence.name}:$periodId:${definition.templateId}';
    final progress = metricProgress(
      metric: definition.metric,
      days: periodDays,
      scheduledByDay: scheduleMapFor(periodDays),
    );
    return ChallengeInstance(
      id: id,
      definition: definition,
      periodLabel: periodLabel,
      progress: progress,
      claimed: profile.hasClaimed(id),
    );
  }

  final todayDays = [days[todayKey] ?? DayLog(dayKey: todayKey, completions: {})];
  final weekDays = daysInRange(allDays: days, start: weekStart, endExclusive: weekEnd);
  final seasonDays = daysInRange(
    allDays: days,
    start: season.start,
    endExclusive: season.end,
  );

  final instances = <ChallengeInstance>[
    ...pickDailyChallenges(todayKey).map(
      (d) => instantiate(
        definition: d,
        periodId: todayKey,
        periodLabel: 'Today',
        periodDays: todayDays,
      ),
    ),
    ...pickWeeklyChallenges(weekId).map(
      (d) => instantiate(
        definition: d,
        periodId: weekId,
        periodLabel: 'This week',
        periodDays: weekDays,
      ),
    ),
    ...pickSeasonalChallenges(season.id).map(
      (d) => instantiate(
        definition: d,
        periodId: season.id,
        periodLabel: season.label,
        periodDays: seasonDays,
      ),
    ),
  ];

  return instances;
}
