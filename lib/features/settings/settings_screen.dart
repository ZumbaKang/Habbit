import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/meadow_background.dart';
import '../../data/firebase/firebase_bootstrap.dart';
import '../../data/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repoAsync = ref.watch(habbitRepositoryProvider);

    return MeadowBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Text(
                  'Settings',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: HabbitColors.meadowDeep,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Currency rules',
              child: Text(
                'Habits earn ${AppConstants.carrotsPerCompletion} carrot (feeding) and '
                '${AppConstants.cloversPerCompletion} clover (shop, dating, arena, adventures, shields). '
                'Feeding costs ${AppConstants.feedCost} carrots. '
                'Streak shields cost ${AppConstants.streakShieldCost} clovers. '
                'Perfect days grant +${AppConstants.perfectDayBonus} carrots and +${AppConstants.perfectDayClovers} clovers. '
                'Come back after 2+ quiet days for +${AppConstants.comebackBonus} carrots and +${AppConstants.comebackClovers} clovers. '
                'Quests pay clovers when claimed. Level-ups give +1 to all stats plus one bonus point you choose.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: HabbitColors.inkMuted,
                    ),
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Hooks that keep you hopping',
              child: Text(
                'Daily / weekly / seasonal challenges, a loud 10k-step target, rabbit growth stages, '
                'and streak shields are designed to make missing a day feel costly — and returning feel rewarding.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: HabbitColors.inkMuted,
                    ),
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Cloud sync',
              child: repoAsync.when(
                loading: () => const Text('Checking sync…'),
                error: (e, _) => Text('Sync unavailable: $e'),
                data: (repo) {
                  final cloud = repo.usesCloud;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cloud
                            ? 'Cloud sync is on (Firebase). Your habits follow this anonymous account.'
                            : 'Local mode — Firebase is not connected yet.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: HabbitColors.inkMuted,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Status: ${FirebaseBootstrap.ready ? 'ready' : 'not ready'}\n'
                        'Project: ${FirebaseBootstrap.projectId ?? '(none)'}\n'
                        'UID: ${repo.uid}\n'
                        'Config file: lib/firebase_options.dart',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: HabbitColors.inkMuted,
                            ),
                      ),
                      if (FirebaseBootstrap.initError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          FirebaseBootstrap.initError!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: HabbitColors.carrotDeep,
                              ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'About',
              child: Text(
                '${AppConstants.appName} helps you keep small promises and care for a rabbit companion along the way.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: HabbitColors.inkMuted,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
