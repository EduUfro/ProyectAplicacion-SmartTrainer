import 'exercise_series.dart';
import 'exercise_goal.dart';
import 'run_record.dart';
import 'user_profile.dart';
import '../utils/constants.dart';

/// Estado persistido. Las fechas y los identificadores conservan el formato original.
class WorkoutData {
  final UserProfile? profile;
  final Map<String, ExerciseGoal> goals;
  final Map<String, List<String>> logs;
  final List<String> plan;
  final Map<String, List<String>> trainingExtras;
  final List<RunRecord> runs;
  final Map<String, Map<String, List<ExerciseSeries>>> localSeries;

  WorkoutData(
      {this.profile,
      Map<String, ExerciseGoal>? goals,
      Map<String, List<String>>? logs,
      List<String>? plan,
      List<RunRecord>? runs,
      Map<String, List<String>>? trainingExtras,
      Map<String, Map<String, List<ExerciseSeries>>>? localSeries})
      : goals = Map.unmodifiable(goals ?? <String, ExerciseGoal>{}),
        logs = Map.unmodifiable((logs ?? <String, List<String>>{}).map(
            (key, value) => MapEntry(key, List<String>.unmodifiable(value)))),
        trainingExtras = Map.unmodifiable(
            (trainingExtras ?? <String, List<String>>{}).map((key, value) =>
                MapEntry(key, List<String>.unmodifiable(value)))),
        localSeries =
            Map<String, Map<String, List<ExerciseSeries>>>.unmodifiable({
          for (final day
              in (localSeries ?? <String, Map<String, List<ExerciseSeries>>>{})
                  .entries)
            day.key: Map<String, List<ExerciseSeries>>.unmodifiable({
              for (final exercise in day.value.entries)
                exercise.key: List<ExerciseSeries>.unmodifiable(exercise.value),
            }),
        }),
        plan = List.unmodifiable(plan ?? defaultPlan),
        runs = List.unmodifiable(runs ?? <RunRecord>[]);

  WorkoutData copyWith(
          {UserProfile? profile,
          Map<String, ExerciseGoal>? goals,
          Map<String, List<String>>? logs,
          List<String>? plan,
          List<RunRecord>? runs,
          Map<String, List<String>>? trainingExtras,
          Map<String, Map<String, List<ExerciseSeries>>>? localSeries}) =>
      WorkoutData(
          profile: profile ?? this.profile,
          goals: goals ?? this.goals,
          logs: logs ?? this.logs,
          plan: plan ?? this.plan,
          runs: runs ?? this.runs,
          trainingExtras: trainingExtras ?? this.trainingExtras,
          localSeries: localSeries ?? this.localSeries);
}
