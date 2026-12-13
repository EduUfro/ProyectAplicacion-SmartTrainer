// Ejecutar desde la raíz: dart run tool/check_models.dart
import 'dart:convert';
import 'dart:io';
import '../lib/models/exercise.dart';
import '../lib/models/exercise_goal.dart';
import '../lib/models/run_record.dart';
import '../lib/models/user_profile.dart';
import '../lib/models/workout_data.dart';
import '../lib/utils/constants.dart';

void check(bool condition, String message) {
  if (!condition) {
    throw StateError(message);
  }
}

Map<String, dynamic> roundTrip(Map<String, dynamic> value) =>
    Map<String, dynamic>.from(jsonDecode(jsonEncode(value)) as Map);

void main() {
  final catalog =
      jsonDecode(File('assets/exercises.json').readAsStringSync()) as List;
  final exercises = catalog
      .map(
          (value) => Exercise.fromJson(Map<String, dynamic>.from(value as Map)))
      .toList();
  check(exercises.isNotEmpty, 'Catálogo vacío');
  check(exercises.map((e) => e.id).toSet().length == exercises.length,
      'IDs repetidos');
  check(
      exercises.every((e) =>
          groups.containsKey(e.muscleGroup) &&
          difficulties.containsKey(e.difficulty)),
      'Grupo o dificultad desconocidos');
  const profile = UserProfile(
      name: 'Prueba',
      email: '',
      weight: 70,
      height: 175,
      age: 22,
      sex: 'other');
  final restoredProfile = UserProfile.fromJson(roundTrip(profile.toJson()));
  check(
      restoredProfile.name == profile.name &&
          restoredProfile.weight == profile.weight &&
          restoredProfile.sex == profile.sex,
      'Perfil incompatible');
  const goal = ExerciseGoal(sets: '3', reps: '12', weight: 25, unit: 'kg');
  final restoredGoal = ExerciseGoal.fromJson(roundTrip(goal.toJson()));
  check(
      restoredGoal.sets == '3' &&
          restoredGoal.reps == '12' &&
          restoredGoal.weight == 25 &&
          restoredGoal.unit == 'kg',
      'Objetivo incompatible');
  const run = RunRecord(date: '2026-01-01', distanceM: 1000, durationMin: 8);
  final restoredRun = RunRecord.fromJson(roundTrip(run.toJson()));
  check(
      restoredRun.date == run.date &&
          restoredRun.distanceM == 1000 &&
          restoredRun.durationMin == 8,
      'Carrera incompatible');
  final data = WorkoutData(profile: restoredProfile, goals: {
    'push-up': restoredGoal
  }, logs: {
    '2026-01-01': ['push-up']
  }, runs: [
    restoredRun
  ]);
  final updated = data
      .copyWith(plan: ['rest', 'rest', 'rest', 'rest', 'rest', 'rest', 'rest']);
  check(
      data.plan.first == defaultPlan.first &&
          updated.plan.first == 'rest' &&
          updated.profile == restoredProfile &&
          updated.logs['2026-01-01']!.single == 'push-up',
      'Estado incompatible');
  print('Modelos correctos. Ejercicios: ${exercises.length}.');
}
