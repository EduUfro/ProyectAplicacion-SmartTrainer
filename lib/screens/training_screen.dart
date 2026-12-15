import 'package:flutter/material.dart';
import '../controllers/smartfit_controller.dart';
import '../models/exercise.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../utils/training_stats.dart';
import '../widgets/exercise_detail.dart';
import '../widgets/training_picker.dart';
import '../widgets/training_sets_editor.dart';
import '../models/exercise_series.dart';
import '../widgets/muscle_group_icon.dart';

const _dayShort = ['LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB', 'DOM'];
const _muted = Color(0xFF999999);

class TrainingScreen extends StatefulWidget {
  final SmartFitController controller;
  const TrainingScreen({super.key, required this.controller});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  SmartFitController get controller => widget.controller;
  bool _busy = false;

  List<Exercise> _registerable(List<Exercise> exercises) =>
      controller.authSession == null
          ? exercises
          : exercises.where((e) => e.remoteId != null).toList();

  Future<void> _addExercise() async {
    if (_busy || controller.historyBusy) return;
    final date = controller.trainingDate;
    final day = controller.day;
    final ids = controller.trainingExercises(day).map((e) => e.id).toSet();
    final options = _registerable(controller.exercises)
        .where((e) => !ids.contains(e.id))
        .toList();
    setState(() => _busy = true);
    try {
      final selected = await showModalBottomSheet<Set<String>>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: const Color(0xFF0F0F0F),
        builder: (_) => TrainingPicker(
            exercises: options,
            goals: controller.goals,
            initial: <String>{},
            subtitle: '${days[day]} · ${groups[controller.plan[day]]}',
            adding: true),
      );
      if (!mounted || selected == null || selected.isEmpty) return;
      final saved = await controller.addTrainingExercises(date, selected);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(saved
              ? '${selected.length} ejercicios añadidos a la jornada.'
              : 'No se pudo guardar la lista de ejercicios.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _registerNext({Exercise? editing}) async {
    if (_busy ||
        controller.historyBusy ||
        controller.trainingDate != dateKey(DateTime.now()) ||
        (controller.authSession != null && !controller.historyReady)) return;
    final date = controller.trainingDate;
    setState(() => _busy = true);
    try {
      // Recover the actual sequence from the latest confirmed records.
      if (controller.authSession != null &&
          !await controller.refreshHistory()) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(controller.historyError ??
                  'No se pudo actualizar el historial.')));
        return;
      }
      if (!mounted ||
          controller.trainingDate != date ||
          date != dateKey(DateTime.now())) return;
      final options =
          _registerable(controller.trainingExercises(controller.day));
      final recorded = controller.recordedExerciseKeys(date);
      final nextId =
          editing?.id ?? nextExerciseKey(options.map((e) => e.id), recorded);
      if (nextId == null ||
          !options.any((e) => e.id == nextId) ||
          (editing != null && !recorded.contains(nextId))) return;
      final exercise = options.firstWhere((e) => e.id == nextId);
      final series = await showModalBottomSheet<List<ExerciseSeries>>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: const Color(0xFF141414),
        builder: (_) => TrainingSetsEditor(
            exercise: exercise,
            previous: controller.exerciseSeries(date, exercise),
            editing: editing != null),
      );
      if (!mounted || series == null) return;
      final saved = await controller.saveSingleExercise(date, exercise, series,
          editing: editing != null);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(saved
              ? '${exercise.name}: ${editing == null ? 'ejercicio registrado' : 'series actualizadas'}.'
              : (controller.historyError ??
                  'No se confirmó el guardado. Actualiza el historial o vuelve a intentarlo.'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showRecorded(String date) {
    final exercises = controller.historyCatalog
        .where((e) => controller.exerciseSeries(date, e).isNotEmpty)
        .toList();
    final session = controller.sessionFor(date);
    final knownIds = exercises.map((e) => e.remoteId).whereType<int>().toSet();
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => SafeArea(
            child: FractionallySizedBox(
                heightFactor: .75,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('Jornada $date',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    for (final e in exercises) ...[
                      ListTile(title: Text(e.name)),
                      for (var i = 0;
                          i < controller.exerciseSeries(date, e).length;
                          i++)
                        ListTile(
                            dense: true,
                            title: Text('Serie ${i + 1}'),
                            subtitle: Text(
                                '${controller.exerciseSeries(date, e)[i].reps} reps · ${controller.exerciseSeries(date, e)[i].kg} kg')),
                    ],
                    if (session != null)
                      for (final row in session.sets
                          .where((s) => !knownIds.contains(s.exerciseId)))
                        ListTile(
                            title: Text('Ejercicio ${row.exerciseId}'),
                            subtitle: Text(
                                'Serie ${row.number} · ${row.reps} reps · ${row.kg} kg')),
                  ],
                ))));
  }

  void _showHistory() {
    final sessions = controller.recordedSessions;
    final names = {
      for (final e in controller.historyCatalog) e.remoteId: e.name
    };
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => SafeArea(
            child: FractionallySizedBox(
                heightFactor: .8,
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  const Text('Historial remoto',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  if (sessions.isEmpty)
                    const Text('No hay jornadas sincronizadas.'),
                  for (final session in sessions)
                    ExpansionTile(
                        title: Text(session.date),
                        subtitle: Text(
                            '${session.exerciseKeys.length} ejercicios · ${session.sets.length} series'),
                        children: [
                          for (final s in session.sets)
                            ListTile(
                                title: Text(names[s.exerciseId] ??
                                    'Ejercicio ${s.exerciseId}'),
                                subtitle: Text(
                                    'Serie ${s.number} · ${s.reps} reps · ${s.kg} kg')),
                        ]),
                ]))));
  }

  void _detail(Exercise e) {
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF141414),
        showDragHandle: true,
        builder: (_) => ExerciseDetail(
            exercise: e,
            session: controller.authSession,
            goal: controller.goals[e.id],
            onSave: (goal) => controller.saveGoal(e.id, goal)));
  }

  @override
  Widget build(BuildContext context) {
    final day = controller.day;
    final date = controller.trainingDate;
    final focus = controller.plan[day];
    final today = date == dateKey(DateTime.now());
    final exercises = controller.trainingExercises(day);
    final completed = controller.recordedExerciseKeys(date);
    final registerable = _registerable(exercises);
    final nextId = nextExerciseKey(registerable.map((e) => e.id), completed);
    final nextExercise =
        nextId == null ? null : registerable.firstWhere((e) => e.id == nextId);
    final completedCount =
        registerable.where((e) => completed.contains(e.id)).length;
    final canRegister = today &&
        !_busy &&
        !controller.historyBusy &&
        (controller.authSession == null || controller.historyReady);
    final rest = focus == 'rest' && exercises.isEmpty;
    final total = exercises.fold(const TrainingStats(0, 0),
        (sum, e) => sum + TrainingStats.estimate(e, controller.goals[e.id]));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ENTRENO',
                  style: TextStyle(
                      color: _muted, fontSize: 11, letterSpacing: 1.4)),
              const Text('Esta semana',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              if (controller.authSession != null) ...[
                Row(children: [
                  Expanded(
                      child: Text(
                          controller.historyBusy
                              ? 'Sincronizando historial…'
                              : controller.historyReady
                                  ? 'Historial remoto disponible'
                                  : 'Historial local · actualización pendiente',
                          style: const TextStyle(fontSize: 11))),
                  IconButton(
                      tooltip: 'Actualizar historial',
                      onPressed: _busy || controller.historyBusy
                          ? null
                          : () => controller.refreshHistory(),
                      icon: const Icon(Icons.refresh))
                ]),
                if (controller.historyError != null)
                  Text(controller.historyError!,
                      style:
                          const TextStyle(color: Colors.orange, fontSize: 11)),
                Row(children: [
                  Expanded(
                      child: TextButton(
                          onPressed:
                              controller.historyReady ? _showHistory : null,
                          child: const Text('Historial de jornadas'))),
                  if (controller.sessionFor(date) != null)
                    Expanded(
                        child: TextButton(
                            onPressed: () => _showRecorded(date),
                            child: const Text('Series del día')))
                ]),
                if ((controller.logs[date] ?? const <String>[])
                    .any((id) => !completed.contains(id)))
                  const Text('Hay registros anteriores sin detalle de series.',
                      style: TextStyle(fontSize: 11, color: _muted)),
              ],
              if (controller.authSession == null && completed.isNotEmpty)
                TextButton(
                    onPressed: () => _showRecorded(date),
                    child: const Text('Series del día')),
              const SizedBox(height: 12),
              Row(children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                      child: Padding(
                    padding: EdgeInsets.only(right: i == 6 ? 0 : 4),
                    child: _DayTile(
                        label: _dayShort[i],
                        muscle: controller.plan[i],
                        selected: day == i,
                        today:
                            controller.dateForDay(i) == dateKey(DateTime.now()),
                        done: controller
                                .logs[controller.dateForDay(i)]?.isNotEmpty ??
                            false,
                        onTap: _busy ? null : () => controller.setDay(i)),
                  ))
              ]),
              const SizedBox(height: 12),
              Container(
                  padding: const EdgeInsets.all(12),
                  decoration: _panel(),
                  child: Row(children: [
                    Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: orange.withAlpha(20),
                            borderRadius: BorderRadius.circular(12)),
                        child: MuscleGroupIcon(group: focus, size: 28)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(
                              '${days[day].toUpperCase()}${today ? ' · HOY' : ''}',
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: _muted,
                                  letterSpacing: .6)),
                          Text(rest ? 'Descanso' : groups[focus] ?? focus,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                          if (completed.isNotEmpty)
                            Text(
                                '$completedCount/${registerable.length} registrados',
                                style: const TextStyle(
                                    color: orange, fontSize: 11)),
                        ])),
                    if (exercises.isNotEmpty) ...[
                      _Stat(value: '~${total.minutes}', label: 'MIN'),
                      const SizedBox(width: 12),
                      _Stat(
                          value: '~${total.calories}',
                          label: 'KCAL',
                          accent: true),
                    ],
                  ])),
            ],
          )),
      Expanded(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              children: [
            if (rest)
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 45),
                  child: Column(children: [
                    MuscleGroupIcon(group: 'rest', size: 48),
                    SizedBox(height: 12),
                    Text('Día de descanso',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('El descanso también forma parte del progreso.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted)),
                  ]))
            else ...[
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(children: [
                    const Text('EJERCICIOS DE LA JORNADA',
                        style: TextStyle(
                            color: _muted, fontSize: 10, letterSpacing: .7)),
                    const Spacer(),
                    Text('${exercises.length}',
                        style: const TextStyle(
                            color: orange, fontWeight: FontWeight.w700)),
                  ])),
              if (exercises.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No hay ejercicios para este grupo.')),
              for (var i = 0; i < exercises.length; i++)
                _ExerciseRow(
                    exercise: exercises[i],
                    index: i + 1,
                    goalSets: controller.goals[exercises[i].id]?.sets ??
                        exercises[i].sets,
                    goalReps: controller.goals[exercises[i].id]?.reps ??
                        exercises[i].reps,
                    weight: controller.goals[exercises[i].id]?.weight == null
                        ? null
                        : '${controller.goals[exercises[i].id]!.weight} ${controller.goals[exercises[i].id]!.unit}',
                    stats: TrainingStats.estimate(
                        exercises[i], controller.goals[exercises[i].id]),
                    done: completed.contains(exercises[i].id),
                    next: exercises[i].id == nextId && today,
                    onEdit: canRegister &&
                            completed.contains(exercises[i].id) &&
                            registerable.any((e) => e.id == exercises[i].id)
                        ? () => _registerNext(editing: exercises[i])
                        : null,
                    onTap: _busy ? null : () => _detail(exercises[i])),
              if (exercises.isNotEmpty)
                Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                        color: orange.withAlpha(15),
                        border: Border.all(color: orange.withAlpha(65)),
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [
                      const Expanded(
                          child: Text('Total estimado',
                              style: TextStyle(
                                  color: orange, fontWeight: FontWeight.w600))),
                      Text('~${total.minutes} min',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(width: 12),
                      Text('~${total.calories} kcal',
                          style: const TextStyle(
                              color: orange, fontWeight: FontWeight.w700))
                    ])),
              const SizedBox(height: 8),
              const Text(
                  'Tiempo y calorías orientativos, no mediciones reales.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 11)),
            ],
          ])),
      if (!rest)
        Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
            child: Column(children: [
              if (today && registerable.isNotEmpty) ...[
                Text(
                    nextExercise == null
                        ? 'Rutina registrada: $completedCount/${registerable.length} ejercicios.'
                        : 'Siguiente: ${nextExercise.name} · $completedCount/${registerable.length}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color:
                            nextExercise == null ? Colors.greenAccent : orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
              ],
              if (today && registerable.length != exercises.length)
                const Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Text(
                        'Los ejercicios locales antiguos sin ID del servidor no se pueden registrar en esta cuenta.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: _muted))),
              if (!today)
                const Padding(
                    padding: EdgeInsets.only(bottom: 7),
                    child: Text('Solo puedes registrar la jornada de hoy.',
                        style: TextStyle(color: _muted, fontSize: 11))),
              Row(children: [
                Expanded(
                    child: OutlinedButton.icon(
                        onPressed: _busy || controller.historyBusy
                            ? null
                            : _addExercise,
                        style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            backgroundColor: const Color(0xFF141414),
                            side: const BorderSide(color: Colors.white24),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 13),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13))),
                        icon: const Icon(Icons.add, size: 17),
                        label: const Text('Añadir ejercicio',
                            style: TextStyle(fontSize: 12),
                            textAlign: TextAlign.center))),
                if (today) ...[
                  const SizedBox(width: 8),
                  Expanded(
                      flex: 1,
                      child: FilledButton.icon(
                          onPressed: canRegister && nextExercise != null
                              ? () => _registerNext()
                              : null,
                          style: FilledButton.styleFrom(
                              backgroundColor: orange,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 13),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13))),
                          icon: const Icon(Icons.check, size: 17),
                          label: const Text('Registrar ejercicio',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w800)))),
                ],
              ]),
            ])),
    ]);
  }
}

BoxDecoration _panel() => BoxDecoration(
    color: const Color(0xFF0E0E0E),
    border: Border.all(color: const Color(0xFF222222)),
    borderRadius: BorderRadius.circular(14));

class _DayTile extends StatelessWidget {
  final String label, muscle;
  final bool selected, today, done;
  final VoidCallback? onTap;
  const _DayTile(
      {required this.label,
      required this.muscle,
      required this.selected,
      required this.today,
      required this.done,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      selected: selected,
      label:
          '$label, ${groups[muscle]}${today ? ', hoy' : ''}${done ? ', registrado' : ''}',
      child: Material(
        color: selected ? orange.withAlpha(24) : const Color(0xFF0D0D0D),
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 1),
              decoration: BoxDecoration(
                  border: Border.all(
                      color: selected
                          ? orange
                          : today || done
                              ? orange.withAlpha(65)
                              : const Color(0xFF222222)),
                  borderRadius: BorderRadius.circular(13)),
              child: Column(children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: selected || today || done ? orange : _muted)),
                const SizedBox(height: 5),
                MuscleGroupIcon(group: muscle, size: 22),
                const SizedBox(height: 3),
                SizedBox(
                    height: 14,
                    child: done
                        ? const Icon(Icons.check_circle,
                            color: orange, size: 14)
                        : today
                            ? const Icon(Icons.circle, color: orange, size: 5)
                            : null),
              ]),
            )),
      ));
}

class _Stat extends StatelessWidget {
  final String value, label;
  final bool accent;
  const _Stat({required this.value, required this.label, this.accent = false});
  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        Text(value,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: accent ? orange : Colors.white70)),
        Text(label,
            style:
                const TextStyle(fontSize: 9, color: _muted, letterSpacing: .4)),
      ]);
}

class _ExerciseRow extends StatelessWidget {
  final Exercise exercise;
  final int index;
  final String goalSets, goalReps;
  final String? weight;
  final TrainingStats stats;
  final bool done, next;
  final VoidCallback? onTap, onEdit;
  const _ExerciseRow(
      {required this.exercise,
      required this.index,
      required this.goalSets,
      required this.goalReps,
      required this.weight,
      required this.stats,
      required this.done,
      required this.next,
      required this.onEdit,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 7),
      child: Material(
        color: const Color(0xFF0D0D0D),
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            decoration: next
                ? _panel().copyWith(border: Border.all(color: orange))
                : _panel(),
            padding: const EdgeInsets.fromLTRB(0, 10, 8, 10),
            child: Row(children: [
              Container(
                  width: 3,
                  height: 45,
                  color: difficultyColor(exercise.difficulty)),
              const SizedBox(width: 8),
              Container(
                  width: 25,
                  height: 27,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: const Color(0xFF191919),
                      borderRadius: BorderRadius.circular(7)),
                  child: done
                      ? const Icon(Icons.check, color: orange, size: 16)
                      : Text('$index',
                          style: const TextStyle(color: _muted, fontSize: 12))),
              const SizedBox(width: 8),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(exercise.name,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    if (next)
                      const Text('SIGUIENTE',
                          style: TextStyle(
                              color: orange,
                              fontSize: 10,
                              fontWeight: FontWeight.w700)),
                    Text('$goalSets series · $goalReps',
                        style: const TextStyle(color: _muted, fontSize: 11)),
                    Row(children: [
                      MuscleGroupIcon(group: exercise.muscleGroup, size: 14),
                      const SizedBox(width: 4),
                      Flexible(
                          child: Text(
                              groups[exercise.muscleGroup] ??
                                  exercise.muscleGroup,
                              style: const TextStyle(
                                  color: _muted, fontSize: 10))),
                    ]),
                    if (weight != null)
                      Text(weight!,
                          style: const TextStyle(
                              color: orange,
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                  ])),
              const SizedBox(width: 5),
              _Stat(value: '${stats.minutes}', label: 'MIN'),
              const SizedBox(width: 9),
              _Stat(value: '${stats.calories}', label: 'KCAL', accent: true),
              if (onEdit != null)
                IconButton(
                    tooltip: 'Editar series',
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 19),
                    visualDensity: VisualDensity.compact)
              else
                const Icon(Icons.chevron_right, size: 16, color: _muted),
            ]),
          ),
        ),
      ));
}
