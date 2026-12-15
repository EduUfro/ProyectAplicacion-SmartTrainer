import 'training_session.dart';

/// Actual measured series, independent of remote or local exercise identifiers.
class ExerciseSeries {
  final int reps;
  final double kg;
  const ExerciseSeries(this.reps, this.kg);

  factory ExerciseSeries.fromJson(Map<String, dynamic> json) =>
      ExerciseSeries(json['reps'] as int, (json['kg'] as num).toDouble());

  Map<String, dynamic> toJson() => {'reps': reps, 'kg': kg};
}

bool validExerciseSeries(List<ExerciseSeries> series) => validTrainingSets([
      for (var i = 0; i < series.length; i++)
        TrainingSet(1, i + 1, series[i].reps, series[i].kg),
    ]);

/// Replace only the selected exercise, keeping the rest of the day's actual data.
List<TrainingSet> mergeExerciseSeries(List<TrainingSet> previous,
        int exerciseId, List<ExerciseSeries> series) =>
    [
      ...previous.where((s) => s.exerciseId != exerciseId),
      for (var i = 0; i < series.length; i++)
        TrainingSet(exerciseId, i + 1, series[i].reps, series[i].kg),
    ];

/// The next exercise is derived from persisted records, not a volatile counter.
String? nextExerciseKey(Iterable<String> ordered, Set<String> completed) {
  for (final id in ordered) {
    if (!completed.contains(id)) return id;
  }
  return null;
}
