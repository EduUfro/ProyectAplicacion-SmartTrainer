import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../theme/app_colors.dart';
import 'exercise_indicators.dart';

class ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final VoidCallback onTap;
  const ExerciseCard({super.key, required this.exercise, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = difficultyColor(exercise.difficulty);
    return Material(
      color: const Color(0xFF111111),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF252525)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(children: [
          Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              child: ColoredBox(color: color, child: const SizedBox(width: 3))),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
            child: Row(children: [
              ExerciseMuscleIcon(exercise: exercise),
              const SizedBox(width: 11),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.name,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 5),
                  Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        DifficultyBadge(difficulty: exercise.difficulty),
                        Text(muscleLabel(exercise),
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFFB0B0B0))),
                      ]),
                ],
              )),
              if (requiresEquipment(exercise)) ...[
                const SizedBox(width: 6),
                Tooltip(
                    message: equipmentLabel(exercise),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                          color: orange.withAlpha(22),
                          borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.fitness_center,
                          color: orange, size: 18),
                    )),
              ],
              const SizedBox(width: 3),
              const Icon(Icons.chevron_right,
                  color: Color(0xFF777777), size: 20),
            ]),
          ),
        ]),
      ),
    );
  }
}
