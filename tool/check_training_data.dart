import 'dart:convert';
import 'dart:io';
import '../lib/models/exercise.dart';
import '../lib/models/exercise_goal.dart';
import '../lib/models/workout_data.dart';
import '../lib/utils/training_stats.dart';

void check(bool value, String message) {
  if (!value) {
    throw StateError(message);
  }
}

void main() {
  final catalog =
      (jsonDecode(File('assets/exercises.json').readAsStringSync()) as List)
          .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
  final chest = catalog.firstWhere((e) => e.muscleGroup == 'chest');
  final legs = catalog.firstWhere((e) => e.muscleGroup == 'legs');
  const date = '2026-12-10';
  final original = WorkoutData(logs: {
    date: [chest.id]
  });
  check(original.trainingExtras.isEmpty, 'Compatibilidad con datos antiguos');
  final added = original.copyWith(trainingExtras: {
    date: [legs.id]
  });
  check(added.logs[date]!.length == 1 && added.logs[date]!.single == chest.id,
      'Añadir no debe registrar');
  check(added.plan.join(',') == original.plan.join(','),
      'Añadir no debe cambiar plan');
  final completed = added.copyWith(logs: {
    date: [chest.id, legs.id]
  });
  check(
      completed.trainingExtras[date]!.single == legs.id &&
          completed.logs[date]!.length == 2,
      'Confirmación de jornada');
  final edited = completed.copyWith(logs: {
    date: [legs.id]
  });
  check(
      edited.logs[date]!.single == legs.id && completed.logs[date]!.length == 2,
      'Edición sin duplicados');
  for (final e in catalog) {
    final stats = TrainingStats.estimate(e, null);
    check(stats.minutes > 0 && stats.calories > 0,
        'Estimación inválida: ${e.id}');
  }
  final base = TrainingStats.estimate(chest,
      const ExerciseGoal(sets: '2', reps: '10', weight: null, unit: 'kg'));
  final more = TrainingStats.estimate(chest,
      const ExerciseGoal(sets: '4', reps: '10', weight: null, unit: 'kg'));
  check(more.minutes > base.minutes,
      'La estimación debe considerar las series configuradas');
  print(
      'Datos de jornada y estimaciones correctos. Ejercicios: ${catalog.length}.');
}
