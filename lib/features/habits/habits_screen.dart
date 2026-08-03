import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/meadow_background.dart';
import '../../data/models/habit.dart';
import '../../data/providers.dart';
import 'habit_editor_sheet.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  Future<void> _openEditor(BuildContext context, WidgetRef ref, {Habit? habit}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: HabbitColors.cream,
      barrierColor: HabbitColors.meadowDeep.withValues(alpha: 0.28),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => HabitEditorSheet(habit: habit),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);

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
                    child: Text(
                      'Habits',
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            color: HabbitColors.meadowDeep,
                          ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: () => _openEditor(context, ref),
                    style: IconButton.styleFrom(
                      backgroundColor: HabbitColors.carrot,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: habitsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (habits) {
                  if (habits.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Your burrow is empty',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add a habit you want to keep. Each check-in grows a carrot.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: HabbitColors.inkMuted,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    itemCount: habits.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final habit = habits[index];
                      final streak = ref.watch(streakProvider(habit));
                      return Material(
                        color: Colors.white.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(18),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          title: Text(
                            habit.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            habit.isDaily
                                ? 'Every day'
                                : 'Days: ${habit.weekdays.map(_weekdayLabel).join(', ')}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: HabbitColors.inkMuted,
                                ),
                          ),
                          trailing: streak.when(
                            data: (value) => Text(
                              value > 0 ? '$value day streak' : 'No streak',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: HabbitColors.meadowDeep,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            loading: () => const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            error: (_, __) => const Text('—'),
                          ),
                          onTap: () => _openEditor(context, ref, habit: habit),
                          onLongPress: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Archive habit?'),
                                content: Text('Hide "${habit.title}" from your lists.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('Archive'),
                                  ),
                                ],
                              ),
                            );
                            if (ok == true) {
                              await ref.read(habitControllerProvider).archive(habit.id);
                            }
                          },
                        ),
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

String _weekdayLabel(int day) {
  const labels = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };
  return labels[day] ?? '$day';
}
