import 'package:flutter/material.dart';
import '../controllers/smartfit_controller.dart';
import '../models/exercise.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../widgets/exercise_card.dart';
import '../widgets/exercise_detail.dart';
import '../widgets/exercise_indicators.dart';
import '../widgets/muscle_group_icon.dart';

class ExercisesScreen extends StatefulWidget {
  final SmartFitController controller;
  const ExercisesScreen({super.key, required this.controller});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  SmartFitController get controller => widget.controller;
  String _query = '', _difficulty = 'all';

  void _openExercise(BuildContext context, Exercise exercise) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF111111),
      builder: (_) => ExerciseDetail(
        exercise: exercise,
        session: controller.authSession,
        goal: controller.goals[exercise.id],
        onSave: (goal) => controller.saveGoal(exercise.id, goal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = normalizeExerciseText(_query);
    final filtered = controller.exercises
        .where((exercise) =>
            exercise.matchesGroup(controller.filter) &&
            (_difficulty == 'all' || exercise.difficulty == _difficulty) &&
            normalizeExerciseText(
                    '${exercise.name} ${exercise.labels.join(' ')}')
                .contains(query))
        .toList();
    final source = switch (controller.catalogSource) {
      'remote' => 'Catálogo de PostgreSQL',
      'cache' =>
        'Copia guardada: API no disponible. Vuelve a iniciar sesión para actualizar.',
      'fallback' =>
        'Catálogo local de respaldo: API no disponible. Vuelve a iniciar sesión para actualizar.',
      _ => 'Catálogo local · perfil de invitado',
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      children: [
        const Text('BIBLIOTECA',
            style: TextStyle(
                fontSize: 11, color: Color(0xFF999999), letterSpacing: 1.4)),
        const Text('Ejercicios',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${controller.exercises.length} ejercicios disponibles',
            style: const TextStyle(fontSize: 13, color: Color(0xFF999999))),
        const SizedBox(height: 6),
        Text(source,
            style: TextStyle(
                fontSize: 12,
                color: controller.catalogSource == 'remote'
                    ? const Color(0xFF22C55E)
                    : const Color(0xFFBBBBBB))),
        const SizedBox(height: 14),
        TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
                hintText: 'Buscar ejercicio o músculo',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder())),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final group in [
              'all',
              ...groups.keys.where((g) => g != 'rest'),
              if (controller.exercises.any((e) => e.matchesGroup('fullbody')))
                'fullbody'
            ])
              Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (group != 'all') ...[
                        MuscleGroupIcon(group: group, size: 18),
                        const SizedBox(width: 5),
                      ],
                      Text(group == 'all'
                          ? 'Todos'
                          : group == 'fullbody'
                              ? 'Cuerpo completo'
                              : groups[group]!),
                    ]),
                    selected: controller.filter == group,
                    showCheckmark: false,
                    selectedColor: orange.withAlpha(28),
                    backgroundColor: const Color(0xFF111111),
                    side: BorderSide(
                        color: controller.filter == group
                            ? orange
                            : const Color(0xFF303030)),
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: controller.filter == group
                            ? orange
                            : const Color(0xFFBBBBBB)),
                    onSelected: (_) => controller.setFilter(group),
                  )),
          ]),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 7,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final difficulty in ['all', ...difficulties.keys])
              ChoiceChip(
                  label: Text(difficulty == 'all'
                      ? 'Toda dificultad'
                      : difficulties[difficulty]!),
                  selected: _difficulty == difficulty,
                  onSelected: (_) => setState(() => _difficulty = difficulty),
                  selectedColor: orange.withAlpha(40),
                  labelStyle: TextStyle(
                      color: difficulty == 'all'
                          ? Colors.white
                          : difficultyColor(difficulty))),
            const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.fitness_center, color: orange, size: 16),
              SizedBox(width: 5),
              Text('Equipamiento',
                  style: TextStyle(fontSize: 11, color: Color(0xFFBBBBBB))),
            ]),
          ],
        ),
        const SizedBox(height: 18),
        Text('${filtered.length} ejercicios',
            style: const TextStyle(
                color: Color(0xFF999999),
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (filtered.isEmpty)
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child:
                  Center(child: Text('No hay ejercicios para estos filtros.'))),
        for (final exercise in filtered)
          Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: ExerciseCard(
                  exercise: exercise,
                  onTap: () => _openExercise(context, exercise))),
      ],
    );
  }
}
