import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../models/exercise_goal.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import 'muscle_group_icon.dart';

Color difficultyColor(String difficulty) => switch (difficulty) {
      'beginner' => const Color(0xFF22C55E),
      'advanced' => const Color(0xFFEF4444),
      _ => orange,
    };

class TrainingPicker extends StatefulWidget {
  final List<Exercise> exercises;
  final Map<String, ExerciseGoal> goals;
  final Set<String> initial;
  final String subtitle;
  final bool adding;
  const TrainingPicker(
      {super.key,
      required this.exercises,
      required this.goals,
      required this.initial,
      required this.subtitle,
      required this.adding});

  @override
  State<TrainingPicker> createState() => _TrainingPickerState();
}

class _TrainingPickerState extends State<TrainingPicker> {
  late final Set<String> _picked = {...widget.initial};
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final visible = widget.exercises
        .where((e) => _filter == 'all' || e.matchesGroup(_filter))
        .toList();
    final all = widget.exercises.every((e) => _picked.contains(e.id));
    return SafeArea(
        top: false,
        child: FractionallySizedBox(
          heightFactor: .85,
          child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(widget.subtitle.toUpperCase(),
                              style: const TextStyle(
                                  color: orange,
                                  fontSize: 11,
                                  letterSpacing: 1)),
                          Text(
                              widget.adding
                                  ? 'Añadir ejercicios'
                                  : 'Registrar entrenamiento',
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w800)),
                        ])),
                    IconButton(
                        tooltip: 'Cerrar',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close))
                  ]),
                  const SizedBox(height: 8),
                  Text(
                      widget.adding
                          ? 'Selecciona ejercicios de cualquier grupo muscular.'
                          : 'Marca únicamente los ejercicios que completaste hoy.',
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 13)),
                  if (widget.adding) ...[
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          for (final group in [
                            'all',
                            ...groups.keys.where((g) => g != 'rest')
                          ])
                            Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (group != 'all') ...[
                                          MuscleGroupIcon(
                                              group: group, size: 18),
                                          const SizedBox(width: 5),
                                        ],
                                        Text(group == 'all'
                                            ? 'Todos'
                                            : groups[group]!),
                                      ]),
                                  selected: _filter == group,
                                  onSelected: (_) =>
                                      setState(() => _filter = group),
                                  selectedColor: orange.withAlpha(45),
                                  side: BorderSide(
                                      color: _filter == group
                                          ? orange
                                          : Colors.white12),
                                )),
                        ])),
                  ] else
                    Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                            onPressed: widget.exercises.isEmpty
                                ? null
                                : () => setState(() {
                                      if (all) {
                                        _picked.clear();
                                      } else {
                                        _picked.addAll(
                                            widget.exercises.map((e) => e.id));
                                      }
                                    }),
                            child: Text(
                                all ? 'Desmarcar todos' : 'Seleccionar todos',
                                style: const TextStyle(color: orange)))),
                  const SizedBox(height: 8),
                  Expanded(
                      child: visible.isEmpty
                          ? const Center(
                              child: Text('No hay ejercicios disponibles.'))
                          : ListView.separated(
                              itemCount: visible.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 7),
                              itemBuilder: (context, index) {
                                final e = visible[index];
                                final checked = _picked.contains(e.id);
                                final goal = widget.goals[e.id];
                                return Container(
                                    decoration: BoxDecoration(
                                        color: checked
                                            ? orange.withAlpha(20)
                                            : const Color(0xFF141414),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: checked
                                                ? orange.withAlpha(110)
                                                : Colors.white12)),
                                    child: Row(children: [
                                      Container(
                                          width: 3,
                                          height: 44,
                                          color: difficultyColor(e.difficulty)),
                                      Expanded(
                                          child: CheckboxListTile(
                                        controlAffinity:
                                            ListTileControlAffinity.leading,
                                        activeColor: orange,
                                        checkColor: Colors.black,
                                        value: checked,
                                        onChanged: (value) => setState(() {
                                          if (value == true) {
                                            _picked.add(e.id);
                                          } else {
                                            _picked.remove(e.id);
                                          }
                                        }),
                                        title: Text(e.name,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600)),
                                        subtitle: Row(children: [
                                          MuscleGroupIcon(
                                              group: e.muscleGroup, size: 16),
                                          const SizedBox(width: 5),
                                          Expanded(
                                              child: Text(
                                                  '${groups[e.muscleGroup] ?? e.muscleGroup} · ${goal?.sets ?? e.sets} series · ${goal?.reps ?? e.reps}',
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.white60))),
                                        ]),
                                      )),
                                    ]));
                              },
                            )),
                  const SizedBox(height: 12),
                  FilledButton(
                      onPressed: _picked.isEmpty
                          ? null
                          : () => Navigator.pop(context, _picked.toSet()),
                      style: FilledButton.styleFrom(
                          backgroundColor: orange,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14))),
                      child: Text(
                          '${widget.adding ? 'Añadir' : 'Guardar'} ${_picked.length} ${_picked.length == 1 ? 'ejercicio' : 'ejercicios'}',
                          style: const TextStyle(fontWeight: FontWeight.w800))),
                ],
              )),
        ));
  }
}
