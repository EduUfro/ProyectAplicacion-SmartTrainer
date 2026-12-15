import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../models/exercise_goal.dart';
import '../theme/app_colors.dart';
import '../utils/training_stats.dart';
import 'exercise_indicators.dart';

class ExerciseDetail extends StatefulWidget {
  final Exercise exercise;
  final ExerciseGoal? goal;
  final ValueChanged<ExerciseGoal> onSave;
  const ExerciseDetail(
      {super.key,
      required this.exercise,
      required this.goal,
      required this.onSave});

  @override
  State<ExerciseDetail> createState() => _ExerciseDetailState();
}

class _ExerciseDetailState extends State<ExerciseDetail> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController s, r, w;
  late String unit;

  @override
  void initState() {
    super.initState();
    s = TextEditingController(text: widget.goal?.sets ?? widget.exercise.sets);
    r = TextEditingController(text: widget.goal?.reps ?? widget.exercise.reps);
    w = TextEditingController(text: '${widget.goal?.weight ?? ''}');
    unit = widget.goal?.unit == 'lb' ? 'lb' : 'kg';
  }

  @override
  void dispose() {
    s.dispose();
    r.dispose();
    w.dispose();
    super.dispose();
  }

  double? _weight(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  void _save() {
    if (!_form.currentState!.validate()) {
      return;
    }
    final weight =
        widget.exercise.canSetWeight ? _weight(w.text) : widget.goal?.weight;
    widget.onSave(ExerciseGoal(
        sets: s.text.trim(), reps: r.text.trim(), weight: weight, unit: unit));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final currentSets =
        (int.tryParse(s.text.trim()) ?? 0) > 0 ? s.text.trim() : exercise.sets;
    final currentReps = r.text.trim().isEmpty ? exercise.reps : r.text.trim();
    final stats = TrainingStats.estimate(
        exercise,
        ExerciseGoal(
            sets: currentSets,
            reps: currentReps,
            weight: _weight(w.text),
            unit: unit));
    final equipment = requiresEquipment(exercise);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 8, 20, 24 + MediaQuery.of(context).viewInsets.bottom),
        child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              DifficultyBadge(difficulty: exercise.difficulty),
                              Text(
                                  '${exerciseMuscleIcons[exercise.muscleGroup] ?? ''} ${muscleLabel(exercise)}',
                                  style: const TextStyle(
                                      color: Color(0xFFBBBBBB), fontSize: 13)),
                            ]),
                        const SizedBox(height: 8),
                        Text(exercise.name,
                            style: const TextStyle(
                                fontSize: 25, fontWeight: FontWeight.w800)),
                      ])),
                  IconButton(
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Cerrar',
                      icon: const Icon(Icons.close)),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: _Stat(label: 'Series', value: currentSets)),
                  const SizedBox(width: 6),
                  Expanded(
                      child: _Stat(label: 'Reps / dur.', value: currentReps)),
                  const SizedBox(width: 6),
                  Expanded(
                      child:
                          _Stat(label: 'Tiempo', value: '~${stats.minutes} m')),
                  const SizedBox(width: 6),
                  Expanded(
                      child: _Stat(label: 'Kcal', value: '~${stats.calories}')),
                ]),
                const SizedBox(height: 6),
                const Text('Tiempo y calorías estimados, no mediciones reales.',
                    style: TextStyle(fontSize: 11, color: Color(0xFF999999))),
                const SizedBox(height: 16),
                const _VideoPlaceholder(),
                if (exercise.mediaFile != null && exercise.mediaFile!.isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 6), child: Text('Archivo previsto: ${exercise.mediaFile}', style: const TextStyle(fontSize: 11, color: Colors.white54))),
                if (exercise.remoteId != null)
                  const Padding(padding: EdgeInsets.only(top: 6), child: Text('Series y repeticiones iniciales editables; no proceden del servidor.', style: TextStyle(fontSize: 11, color: Colors.white54))),
                const SizedBox(height: 16),
                Row(children: [
                  Icon(
                      !exercise.equipmentKnown ? Icons.help_outline : equipment
                          ? Icons.fitness_center
                          : Icons.accessibility_new,
                      color: !exercise.equipmentKnown ? Colors.white54 : equipment ? orange : const Color(0xFF22C55E),
                      size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(equipmentLabel(exercise),
                          style: TextStyle(
                              color:
                                  !exercise.equipmentKnown ? Colors.white54 : equipment ? orange : const Color(0xFF22C55E),
                              fontWeight: FontWeight.w600))),
                ]),
                const SizedBox(height: 16),
                const Text('Descripción y técnica',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(exercise.description,
                    style: const TextStyle(
                        fontSize: 14, height: 1.5, color: Color(0xFFBBBBBB))),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: const Color(0xFF0D0D0D),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF282828))),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('MIS OBJETIVOS',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                letterSpacing: 1.0,
                                color: Color(0xFFBBBBBB))),
                        const SizedBox(height: 8),
                        Text(
                            'Referencia del catálogo: ${exercise.sets} × ${exercise.reps}',
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF999999))),
                        if (widget.goal != null) ...[
                          const SizedBox(height: 8),
                          Text(
                              'Último objetivo: ${widget.goal!.sets} × ${widget.goal!.reps}'
                              '${widget.goal!.weight == null ? '' : ' · ${widget.goal!.weight} ${widget.goal!.unit}'}',
                              style:
                                  const TextStyle(color: orange, fontSize: 13)),
                        ],
                        const SizedBox(height: 14),
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                  child: TextFormField(
                                      controller: s,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                          labelText: 'Series',
                                          border: OutlineInputBorder()),
                                      validator: (value) =>
                                          (int.tryParse(value?.trim() ?? '') ??
                                                      0) <=
                                                  0
                                              ? 'Entero positivo'
                                              : null,
                                      onChanged: (_) => setState(() {}))),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: TextFormField(
                                      controller: r,
                                      decoration: const InputDecoration(
                                          labelText: 'Reps / duración',
                                          border: OutlineInputBorder()),
                                      validator: (value) =>
                                          (value ?? '').trim().isEmpty
                                              ? 'Completa el campo'
                                              : null,
                                      onChanged: (_) => setState(() {}))),
                            ]),
                        if (exercise.canSetWeight) ...[
                          const SizedBox(height: 12),
                          Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                    child: TextFormField(
                                        controller: w,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(
                                            labelText: 'Peso (opcional)',
                                            border: OutlineInputBorder()),
                                        validator: (value) {
                                          if ((value ?? '').trim().isEmpty) {
                                            return null;
                                          }
                                          final parsed = _weight(value!);
                                          return parsed == null ||
                                                  !parsed.isFinite ||
                                                  parsed < 0
                                              ? 'Peso no válido'
                                              : null;
                                        })),
                                const SizedBox(width: 12),
                                DropdownButton<String>(
                                    value: unit,
                                    items: const [
                                      DropdownMenuItem(
                                          value: 'kg', child: Text('kg')),
                                      DropdownMenuItem(
                                          value: 'lb', child: Text('lb'))
                                    ],
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() => unit = value);
                                      }
                                    }),
                              ]),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                            onPressed: _save,
                            style: FilledButton.styleFrom(
                                backgroundColor: orange,
                                foregroundColor: Colors.black,
                                minimumSize: const Size.fromHeight(48)),
                            child: const Text('Guardar objetivos',
                                style: TextStyle(fontWeight: FontWeight.w700))),
                      ]),
                ),
              ],
            )),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        decoration: BoxDecoration(
            color: const Color(0xFF161616),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF292929))),
        child: Column(children: [
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 10)),
          const SizedBox(height: 5),
          FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  maxLines: 1,
                  style: const TextStyle(
                      color: orange,
                      fontWeight: FontWeight.w800,
                      fontSize: 17))),
        ]),
      );
}

// Espacio reservado: no simula reproducción ni requiere un plugin de vídeo.
class _VideoPlaceholder extends StatelessWidget {
  const _VideoPlaceholder();

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          decoration: BoxDecoration(
              color: const Color(0xFF0D0D0D),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF292929))),
          child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                    color: orange.withAlpha(28),
                    shape: BoxShape.circle,
                    border: Border.all(color: orange.withAlpha(80))),
                child: const Icon(Icons.play_arrow_rounded,
                    color: orange, size: 32)),
            const SizedBox(height: 10),
            const Text('Vídeo ilustrativo',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text('Próximamente',
                style: TextStyle(color: Color(0xFF999999), fontSize: 12)),
          ])),
        ),
      );
}
