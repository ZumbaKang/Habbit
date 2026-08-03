import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../../data/models/rabbit.dart';

/// Modal to spend one pending bonus stat point after a level-up.
Future<StatKind?> showLevelUpStatSheet(
  BuildContext context, {
  required String rabbitName,
  required int pendingPoints,
}) {
  return showModalBottomSheet<StatKind>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        decoration: BoxDecoration(
          color: HabbitColors.cream,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: HabbitColors.meadowSoft.withValues(alpha: 0.45)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Level up!',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: HabbitColors.meadowDeep,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              '$rabbitName gained +1 to every stat. '
              'Pick one more point to invest'
              '${pendingPoints > 1 ? ' ($pendingPoints waiting)' : ''}.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: HabbitColors.inkMuted,
                  ),
            ),
            const SizedBox(height: 16),
            for (final kind in StatKind.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, kind),
                  style: FilledButton.styleFrom(
                    backgroundColor: HabbitColors.meadowDeep,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text('+1 ${_label(kind)}'),
                ),
              ),
          ],
        ),
      );
    },
  );
}

String _label(StatKind kind) => switch (kind) {
      StatKind.power => 'Power',
      StatKind.speed => 'Speed',
      StatKind.charm => 'Charm',
      StatKind.luck => 'Luck',
    };

