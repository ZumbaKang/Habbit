import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/meadow_background.dart';
import '../../core/widgets/wallet_chips.dart';
import '../../data/firebase/firebase_bootstrap.dart';
import '../../data/models/habit.dart';
import '../../data/providers.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _carrotPop;
  String? _rewardHint;

  @override
  void initState() {
    super.initState();
    _carrotPop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
  }

  @override
  void dispose() {
    _carrotPop.dispose();
    super.dispose();
  }

  Future<void> _toggle(Habit habit, bool wasCompleted) async {
    final bonus = await ref.read(habitControllerProvider).toggleToday(habit);
    // Soft refresh quest board without a full-screen spinner.
    unawaited(ref.read(challengeBoardProvider.notifier).refreshQuietly());
    if (!wasCompleted) {
      setState(() => _rewardHint = bonus ?? '+1 carrot');
      await _carrotPop.forward(from: 0);
      if (mounted) setState(() => _rewardHint = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final habitsAsync = ref.watch(todayHabitsProvider);
    final dayAsync = ref.watch(todayLogProvider);
    final profileAsync = ref.watch(profileProvider);
    final dateLabel = DateFormat('EEEE, MMM d').format(DateTime.now());

    return MeadowBackground(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Habbit',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                color: HabbitColors.meadowDeep,
                              ),
                        ),
                        Text(
                          dateLabel,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: HabbitColors.inkMuted,
                              ),
                        ),
                      ],
                    ),
                  ),
                  profileAsync.when(
                    data: (p) => WalletChips(carrots: p.carrots, clovers: p.clovers, compact: true),
                    loading: () => const WalletChips(carrots: 0, clovers: 0, compact: true),
                    error: (_, __) => const WalletChips(carrots: 0, clovers: 0, compact: true),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: _SyncStatusBanner(
                cloud: ref.watch(habbitRepositoryProvider).asData?.value.usesCloud ?? false,
              ),
            ),
            if (_rewardHint != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: FadeTransition(
                  opacity: Tween(begin: 1.0, end: 0.0).animate(
                    CurvedAnimation(parent: _carrotPop, curve: const Interval(0.55, 1)),
                  ),
                  child: ScaleTransition(
                    scale: Tween(begin: 0.8, end: 1.15).animate(
                      CurvedAnimation(parent: _carrotPop, curve: Curves.easeOutBack),
                    ),
                    child: Text(
                      _rewardHint!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: HabbitColors.carrotDeep,
                          ),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: habitsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Something hopped wrong: $e')),
                data: (habits) {
                  if (habits.isEmpty) {
                    return _EmptyToday(onAdd: () => context.go('/habits'));
                  }
                  return dayAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('$e')),
                    data: (day) {
                      final done = habits.where((h) => day.isCompleted(h.id)).length;
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        children: [
                          Text(
                            '$done of ${habits.length} done today',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: HabbitColors.inkMuted,
                                ),
                          ),
                          const SizedBox(height: 12),
                          ...habits.map((habit) {
                            final completed = day.isCompleted(habit.id);
                            return _HabitTile(
                              habit: habit,
                              completed: completed,
                              onToggle: () => _toggle(habit, completed),
                            );
                          }),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.habit,
    required this.completed,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: completed ? HabbitColors.meadow : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: completed ? HabbitColors.meadow : HabbitColors.meadowSoft,
                      width: 2,
                    ),
                  ),
                  child: completed
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    habit.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          decoration: completed ? TextDecoration.lineThrough : null,
                          color: completed ? HabbitColors.inkMuted : HabbitColors.ink,
                        ),
                  ),
                ),
                Icon(
                  Icons.eco_rounded,
                  size: 18,
                  color: completed
                      ? HabbitColors.carrot
                      : HabbitColors.carrot.withValues(alpha: 0.35),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No habits for today',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Plant your first habit and earn carrots for care plus clovers for play.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: HabbitColors.inkMuted,
                  ),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onAdd, child: const Text('Add a habit')),
          ],
        ),
      ),
    );
  }
}

class _SyncStatusBanner extends StatelessWidget {
  const _SyncStatusBanner({required this.cloud});

  final bool cloud;

  @override
  Widget build(BuildContext context) {
    final ready = FirebaseBootstrap.ready;
    final project = FirebaseBootstrap.projectId ?? 'unknown';
    final error = FirebaseBootstrap.initError;

    final background = ready && cloud
        ? HabbitColors.meadow.withValues(alpha: 0.16)
        : HabbitColors.carrot.withValues(alpha: 0.14);
    final foreground = ready && cloud ? HabbitColors.meadowDeep : HabbitColors.carrotDeep;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: foreground.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ready && cloud ? 'Cloud sync: ON' : 'Cloud sync: OFF (saving only on this browser)',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: foreground),
          ),
          const SizedBox(height: 4),
          Text(
            ready && cloud
                ? 'Firebase project: $project'
                : (error ?? 'Firebase is not connected yet.'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}
