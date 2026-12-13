import 'package:flutter/material.dart';
import '../controllers/smartfit_controller.dart';
import '../models/exercise.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../widgets/exercise_card.dart';
import '../widgets/exercise_detail.dart';
import '../widgets/exercise_indicators.dart';

class ExercisesScreen extends StatelessWidget {
  final SmartFitController controller;
  const ExercisesScreen({super.key, required this.controller});

  void _openExercise(BuildContext context, Exercise exercise) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF111111),
      builder: (_) => ExerciseDetail(
        exercise: exercise,
        goal: controller.goals[exercise.id],
        onSave: (goal) => controller.saveGoal(exercise.id, goal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = controller.exercises
        .where((exercise) =>
            controller.filter == 'all' ||
            exercise.muscleGroup == controller.filter)
        .toList();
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
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final group in [
              'all',
              ...groups.keys.where((g) => g != 'rest')
            ])
              Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(group == 'all' ? 'Todos' : groups[group]!),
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
            for (final difficulty in difficulties.keys)
              DifficultyBadge(difficulty: difficulty),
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
              child: Center(child: Text('No hay ejercicios para este grupo.'))),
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
