import '../lib/models/exercise.dart';
import '../lib/models/training_session.dart';
import '../lib/utils/weekly_muscle_load.dart';

Exercise exercise(int id, String primary, List<String> related) => Exercise(
  id: 'db:$id', remoteId: id, name: 'Prueba $id', muscleGroup: primary,
  muscleGroups: related, difficulty: 'beginner', description: '',
  sets: '3', reps: '10', equipment: false,
);

TrainingSession day(String date, int exerciseId, int count) => TrainingSession(
  date, List.generate(count, (i) => TrainingSet(exerciseId, i + 1, 10, 20)),
);

void check(bool value, String description) {
  if (!value) throw StateError(description);
}

void main() {
  final catalog = [
    exercise(1, 'chest', ['chest', 'arms', 'arms']),
    exercise(2, 'cardio', ['cardio', 'legs']),
    exercise(3, 'legs', ['legs']),
  ];
  final now = DateTime(2026, 12, 16, 12);
  final sessions = [
    day('2026-12-13', 1, 10), // Previous Sunday.
    day('2026-12-14', 1, 20), // At threshold.
    day('2026-12-15', 1, 1), // Above threshold.
    day('2026-12-16', 2, 20), // Cardio does not count.
    day('2026-12-16', 3, 3), // Leg work.
    day('2026-12-16', 999, 20), // Unknown exercise.
    day('2026-12-17', 1, 20), // Future date.
  ];
  final totals = weeklyMuscleSeries(sessions: sessions, catalog: catalog, now: now);
  check(totals['chest'] == 21, 'Conteo semanal incorrecto');
  check(totals['arms'] == 21, 'Etiquetas secundarias duplicadas');
  check(totals['legs'] == 3, 'Cardio no debe alterar la carga muscular');
  final warnings = weeklyMuscleWarnings(totals);
  check(warnings.length == 2 && warnings.containsAll(['chest', 'arms']), 'Alertas incorrectas');
  check(weeklyMuscleWarnings({'chest': weeklyMuscleSeriesThreshold}).isEmpty, 'No debe alertar en el límite');
  check(weeklyMuscleWarnings(weeklyMuscleSeries(sessions: [], catalog: catalog, now: now)).isEmpty, 'No debe alertar sin historial');
  final nextWeek = weeklyMuscleSeries(sessions: sessions, catalog: catalog, now: DateTime(2026, 12, 21, 12));
  check(weeklyMuscleWarnings(nextWeek).isEmpty, 'Las alertas deben reiniciarse el lunes');
  print('Comprobaciones de alertas musculares correctas');
}
