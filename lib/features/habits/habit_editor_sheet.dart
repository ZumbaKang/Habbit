import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/habit.dart';
import '../../data/providers.dart';

class HabitEditorSheet extends ConsumerStatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  ConsumerState<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends ConsumerState<HabitEditorSheet> {
  late final TextEditingController _title;
  late bool _daily;
  late final Set<int> _weekdays;

  static const _dayLabels = [
    (1, 'M'),
    (2, 'T'),
    (3, 'W'),
    (4, 'T'),
    (5, 'F'),
    (6, 'S'),
    (7, 'S'),
  ];

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _title = TextEditingController(text: habit?.title ?? '');
    _daily = habit?.isDaily ?? true;
    _weekdays = {...(habit?.weekdays ?? const <int>[])};
    if (_weekdays.isEmpty) {
      _weekdays.addAll([1, 2, 3, 4, 5, 6, 7]);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final days = _daily ? <int>[1, 2, 3, 4, 5, 6, 7] : _weekdays.toList()
      ..sort();
    if (!_daily && days.isEmpty) return;

    await ref.read(habitControllerProvider).upsert(
          id: widget.habit?.id,
          title: title,
          weekdays: days,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: HabbitColors.meadowSoft.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.habit == null ? 'New habit' : 'Edit habit',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            autofocus: widget.habit == null,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'Drink water, stretch, read…',
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Every day'),
            value: _daily,
            onChanged: (value) => setState(() => _daily = value),
          ),
          if (!_daily) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _dayLabels.map((entry) {
                final selected = _weekdays.contains(entry.$1);
                return FilterChip(
                  label: Text(entry.$2),
                  selected: selected,
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        _weekdays.add(entry.$1);
                      } else {
                        _weekdays.remove(entry.$1);
                      }
                    });
                  },
                  selectedColor: HabbitColors.leafWash,
                  checkmarkColor: HabbitColors.meadowDeep,
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            child: Text(widget.habit == null ? 'Plant habit' : 'Save'),
          ),
        ],
      ),
    );
  }
}
