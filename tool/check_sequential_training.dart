import '../lib/models/exercise_series.dart';
import '../lib/models/training_session.dart';
import '../lib/models/workout_data.dart';

void check(bool result, String message) {
  if (!result) throw StateError(message);
}

void main() {
  final order = ['db:2', 'db:1', 'db:3'];
  check(nextExerciseKey(order, {}) == 'db:2', 'Debe respetar el orden visible');
  final first = mergeExerciseSeries([], 2, [const ExerciseSeries(12, 40)]);
  check(validTrainingSets(first), 'Primera serie inválida');
  final saved = TrainingSession('2026-12-14', first);
  check(nextExerciseKey(order, saved.exerciseKeys) == 'db:1', 'No avanza al siguiente');
  final second = mergeExerciseSeries(first, 1, [const ExerciseSeries(10, 45), const ExerciseSeries(8, 50)]);
  check(second.length == 3 && second.first.exerciseId == 2 && second.first.kg == 40, 'Perdió ejercicio anterior');
  final edited = mergeExerciseSeries(second, 1, [const ExerciseSeries(9, 42.5)]);
  check(edited.length == 2 && edited.first.exerciseId == 2 && edited.last.reps == 9, 'Edición incorrecta');
  final third = mergeExerciseSeries(edited, 3, [const ExerciseSeries(20, 0)]);
  final restored = TrainingSession.fromJson(TrainingSession('2026-12-14', third).toJson());
  check(nextExerciseKey(order, restored.exerciseKeys) == null, 'Debe indicar rutina registrada');
  check(!validExerciseSeries([]) && !validExerciseSeries([const ExerciseSeries(0, 5)]) && !validExerciseSeries([const ExerciseSeries(10, -1)]), 'Aceptó datos inválidos');
  check(validExerciseSeries([const ExerciseSeries(10, 0)]), 'Debe aceptar peso corporal');
  final local = WorkoutData(localSeries: {'2026-12-14': {'push-up': [const ExerciseSeries(15, 0)]}});
  final copied = local.copyWith(logs: {'2026-12-14': ['push-up']});
  check(copied.localSeries['2026-12-14']!['push-up']!.single.reps == 15, 'Perdió series locales');
  check(ExerciseSeries.fromJson(const ExerciseSeries(8, 12.5).toJson()).kg == 12.5, 'Falló conversión JSON');
  print('Comprobaciones de registro secuencial correctas');
}
