import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/level_up_stat_sheet.dart';
import '../../data/providers.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  bool _promptingStat = false;
  bool _checkedInitial = false;

  void _onTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  Future<void> _promptBonusStats() async {
    if (_promptingStat || !mounted) return;
    _promptingStat = true;
    try {
      while (mounted) {
        final current = ref.read(activeRabbitProvider).asData?.value;
        if (current == null || current.pendingStatPoints <= 0) break;
        final kind = await showLevelUpStatSheet(
          context,
          rabbitName: current.name,
          pendingPoints: current.pendingStatPoints,
        );
        if (kind == null || !mounted) break;
        final msg = await ref.read(rpgControllerProvider).assignBonusStat(kind);
        if (!mounted) break;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      _promptingStat = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeRabbitProvider, (prev, next) {
      final rabbit = next.asData?.value;
      if (rabbit == null || rabbit.pendingStatPoints <= 0) return;
      final beforePending = prev?.asData?.value?.pendingStatPoints ?? 0;
      final leveledUp = rabbit.pendingStatPoints > beforePending;
      if (leveledUp) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _promptBonusStats());
      }
    });

    if (!_checkedInitial) {
      _checkedInitial = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final rabbit = ref.read(activeRabbitProvider).asData?.value;
        if (rabbit != null && rabbit.pendingStatPoints > 0) {
          _promptBonusStats();
        }
      });
    }

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag_rounded),
            label: 'Quests',
          ),
          NavigationDestination(
            icon: Icon(Icons.cruelty_free_outlined),
            selectedIcon: Icon(Icons.cruelty_free),
            label: 'Rabbit',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Habits',
          ),
        ],
      ),
    );
  }
}
