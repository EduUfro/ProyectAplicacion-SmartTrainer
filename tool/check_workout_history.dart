import 'dart:convert';
import 'dart:io';
import '../lib/models/exercise.dart';
import '../lib/models/run_record.dart';
import '../lib/utils/workout_history.dart';
import '../lib/utils/training_stats.dart';

void check(bool condition, String label) {
  if (!condition) {
    throw StateError(label);
  }
}

void main() {
  final catalog =
      (jsonDecode(File('assets/exercises.json').readAsStringSync()) as List)
          .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
  final exercise = catalog.first;
  final history = WorkoutHistory(logs: {
    '2026-12-10': [exercise.id, exercise.id],
    '2026-12-11': [],
    '2026-12-12': ['unknown-id'],
  }, runs: [
    const RunRecord(date: '2026-12-11', distanceM: 3000, durationMin: 20)
  ], exercises: catalog);
  check(history.sessions == 2, 'Solo cuentan días con ejercicios');
  check(history.totalExercises == 2, 'No duplicar IDs dentro de una jornada');
  check(history.hasRun('2026-12-11') && !history.hasWorkout('2026-12-11'),
      'Carreras independientes');
  check(
      history.statsOn('2026-12-10').calories ==
          TrainingStats.estimate(exercise, null).calories,
      'Usar referencia de catálogo');
  check(history.totalStats.calories == history.statsOn('2026-12-10').calories,
      'No inventar datos desconocidos');
  check(history.exerciseIds('2026-12-12').single == 'unknown-id',
      'Conservar identificador histórico');
  check(monthCells(DateTime(2026, 12)).first == null,
      'Diciembre 2026 empieza martes');
  check(monthCells(DateTime(2026, 12)).whereType<DateTime>().length == 31,
      'Diciembre completo');
  check(monthCells(DateTime(2024, 2)).whereType<DateTime>().length == 29,
      'Febrero bisiesto');
  check(monthCells(DateTime(2026, 2)).whereType<DateTime>().length == 28,
      'Febrero no bisiesto');
  check(monthCells(DateTime(2026, 12)).length % 7 == 0, 'Semanas completas');
  check(DateTime(2026, 12 + 1).year == 2027, 'Cambio de año');
  print('Calendario e historial correctos.');
}
