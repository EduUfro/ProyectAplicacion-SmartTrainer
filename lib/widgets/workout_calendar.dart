import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../utils/workout_history.dart';

class WorkoutCalendar extends StatelessWidget {
  final DateTime month;
  final DateTime selected;
  final WorkoutHistory history;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDateSelected;

  const WorkoutCalendar(
      {super.key,
      required this.month,
      required this.selected,
      required this.history,
      required this.onMonthChanged,
      required this.onDateSelected});

  static const runColor = Color(0xFF64B5F6);
  static const _muted = Color(0xFFAAAAAA);

  @override
  Widget build(BuildContext context) {
    final cells = monthCells(month);
    final today = dateKey(DateTime.now());
    final chosen = dateKey(selected);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFF111111),
          border: Border.all(color: const Color(0xFF252525)),
          borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconButton(
              tooltip: 'Mes anterior',
              icon: const Icon(Icons.chevron_left),
              onPressed: () =>
                  onMonthChanged(DateTime(month.year, month.month - 1))),
          Expanded(
              child: Text('${monthNames[month.month - 1]} ${month.year}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700))),
          IconButton(
              tooltip: 'Mes siguiente',
              icon: const Icon(Icons.chevron_right),
              onPressed: () =>
                  onMonthChanged(DateTime(month.year, month.month + 1))),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          for (final d in const ['L', 'M', 'X', 'J', 'V', 'S', 'D'])
            Expanded(
                child: Text(d,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)))
        ]),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: cells.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7, mainAxisSpacing: 4, crossAxisSpacing: 4),
          itemBuilder: (context, index) {
            final date = cells[index];
            if (date == null) {
              return const SizedBox.shrink();
            }
            final key = dateKey(date);
            final workout = history.hasWorkout(key);
            final run = history.hasRun(key);
            final isSelected = key == chosen;
            final isToday = key == today;
            final filled = isSelected && workout;
            final color = filled
                ? Colors.black
                : workout
                    ? orange
                    : Colors.white70;
            final bg = filled
                ? orange
                : workout
                    ? orange.withAlpha(32)
                    : const Color(0xFF151515);
            return Semantics(
              button: true,
              selected: isSelected,
              label:
                  '${historyDateLabel(date)}${isToday ? ', hoy' : ''}${workout ? ', entrenamiento registrado' : ''}${run ? ', carrera registrada' : ''}',
              child: Material(
                color: bg,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onDateSelected(date),
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: isSelected || isToday
                                ? orange
                                : Colors.transparent)),
                    child: Stack(alignment: Alignment.center, children: [
                      ExcludeSemantics(
                          child: Text('${date.day}',
                              style: TextStyle(
                                  color: color,
                                  fontWeight: workout || isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  fontSize: 13))),
                      if (run)
                        Positioned(
                            bottom: 3,
                            child: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                    color: filled ? Colors.black : runColor,
                                    shape: BoxShape.circle))),
                    ]),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        const Wrap(spacing: 14, runSpacing: 8, children: [
          _Legend(color: orange, text: 'Entrenamiento'),
          _Legend(color: runColor, text: 'Carrera'),
          _Legend(color: orange, text: 'Hoy / selección', outline: true),
        ]),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;
  final bool outline;
  const _Legend(
      {required this.color, required this.text, this.outline = false});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
                color: outline ? Colors.transparent : color,
                border: Border.all(color: color),
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 5),
        Text(text,
            style: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 11)),
      ]);
}
