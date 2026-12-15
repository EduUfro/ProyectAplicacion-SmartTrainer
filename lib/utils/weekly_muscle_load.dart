import '../models/exercise.dart';
import '../models/training_session.dart';
import 'constants.dart';

/// Configurable UI heuristic, not a medical or physiological limit.
const weeklyMuscleSeriesThreshold = 20;
const trackedMuscleGroups = [
  'chest',
  'back',
  'shoulders',
  'arms',
  'core',
  'legs',
];

/// Counts recorded sets in the current local calendar week through today.
/// Each set contributes once per associated group, including secondary labels.
/// Cardio and rest do not use this strength-training heuristic.
Map<String, int> weeklyMuscleSeries({
  required Iterable<TrainingSession> sessions,
  required Iterable<Exercise> catalog,
  required DateTime now,
}) {
  final local = now.toLocal();
  final monday =
      DateTime(local.year, local.month, local.day - local.weekday + 1);
  final first = dateKey(monday);
  final last = dateKey(local);
  final byId = <int, Exercise>{
    for (final exercise in catalog)
      if (exercise.remoteId != null) exercise.remoteId!: exercise,
  };
  final totals = {for (final group in trackedMuscleGroups) group: 0};
  for (final session in sessions) {
    if (!validTrainingDate(session.date) ||
        session.date.compareTo(first) < 0 ||
        session.date.compareTo(last) > 0) {
      continue;
    }
    for (final series in session.sets) {
      final exercise = byId[series.exerciseId];
      if (exercise == null ||
          series.reps <= 0 ||
          exercise.matchesGroup('cardio')) continue;
      for (final group in trackedMuscleGroups) {
        if (exercise.matchesGroup(group)) {
          totals[group] = totals[group]! + 1;
        }
      }
    }
  }
  return totals;
}

Set<String> weeklyMuscleWarnings(Map<String, int> totals) => {
      for (final group in trackedMuscleGroups)
        if ((totals[group] ?? 0) > weeklyMuscleSeriesThreshold) group,
    };
