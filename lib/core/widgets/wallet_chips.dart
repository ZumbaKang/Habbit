import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CarrotChip extends StatelessWidget {
  const CarrotChip({super.key, required this.count, this.compact = false});

  final int count;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _CurrencyChip(
      count: count,
      compact: compact,
      icon: Icons.eco_rounded,
      color: HabbitColors.carrot,
      deep: HabbitColors.carrotDeep,
      tooltip: 'Carrots — feed your rabbit',
    );
  }
}

class CloverChip extends StatelessWidget {
  const CloverChip({super.key, required this.count, this.compact = false});

  final int count;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _CurrencyChip(
      count: count,
      compact: compact,
      icon: Icons.grass_rounded,
      color: HabbitColors.meadow,
      deep: HabbitColors.meadowDeep,
      tooltip: 'Clovers — shop, dating, arena, adventures',
    );
  }
}

class WalletChips extends StatelessWidget {
  const WalletChips({
    super.key,
    required this.carrots,
    required this.clovers,
    this.compact = false,
  });

  final int carrots;
  final int clovers;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarrotChip(count: carrots, compact: compact),
        SizedBox(width: compact ? 6 : 8),
        CloverChip(count: clovers, compact: compact),
      ],
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({
    required this.count,
    required this.compact,
    required this.icon,
    required this.color,
    required this.deep,
    required this.tooltip,
  });

  final int count;
  final bool compact;
  final IconData icon;
  final Color color;
  final Color deep;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: compact ? 16 : 18, color: deep),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: deep,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
