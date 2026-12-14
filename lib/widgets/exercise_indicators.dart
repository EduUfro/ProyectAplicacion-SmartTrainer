import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';

const exerciseDifficultyColors = <String, Color>{
  'beginner': Color(0xFF22C55E),
  'intermediate': orange,
  'advanced': Color(0xFFEF4444),
};

const exerciseMuscleIcons = <String, String>{
  'chest': '🫱',
  'back': '🏋️',
  'shoulders': '🔼',
  'arms': '💪',
  'core': '🔥',
  'legs': '🦵',
  'cardio': '❤️',
};

Color difficultyColor(String difficulty) =>
    exerciseDifficultyColors[difficulty] ?? Colors.grey;

String muscleLabel(Exercise exercise) =>
    exercise.labels.isNotEmpty ? exercise.labels.join(' · ') :
    (groups[exercise.muscleGroup] ?? exercise.muscleGroup);

// En el catálogo original, equipment también habilita la edición del peso.
// Dominadas y fondos usan peso corporal, pero requieren una barra o paralelas.
// No se modifica el dato original ni se habilita peso adicional para ellos.
String equipmentLabel(Exercise exercise) {
  if (!exercise.equipmentKnown) return 'Equipamiento no informado por el servidor';
  if (exercise.id == 'pull-up') {
    return 'Barra de dominadas';
  }
  if (exercise.id == 'dips') {
    return 'Barras paralelas o soporte equivalente';
  }
  return exercise.equipment
      ? 'Requiere equipamiento'
      : 'Sin equipamiento obligatorio';
}

bool requiresEquipment(Exercise exercise) =>
    exercise.equipment || exercise.id == 'pull-up' || exercise.id == 'dips';

class DifficultyBadge extends StatelessWidget {
  final String difficulty;
  const DifficultyBadge({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final color = difficultyColor(difficulty);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        (difficulties[difficulty] ?? difficulty).toUpperCase(),
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class ExerciseMuscleIcon extends StatelessWidget {
  final Exercise exercise;
  const ExerciseMuscleIcon({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) => Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF161616),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF262626)),
        ),
        child: ExcludeSemantics(
          child: Text(exerciseMuscleIcons[exercise.muscleGroup] ?? '•',
              style: const TextStyle(fontSize: 20)),
        ),
      );
}
