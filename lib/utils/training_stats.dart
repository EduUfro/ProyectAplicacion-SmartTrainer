import 'dart:math' as math;
import '../models/exercise.dart';
import '../models/exercise_goal.dart';

/// Estimaciones orientativas del prototipo de Figma, no mediciones reales.
class TrainingStats {
  final int minutes, calories;
  const TrainingStats(this.minutes, this.calories);

  TrainingStats operator +(TrainingStats other) =>
      TrainingStats(minutes + other.minutes, calories + other.calories);

  static TrainingStats estimate(Exercise exercise, ExerciseGoal? goal) {
    final sets = math.max(1, int.tryParse(goal?.sets ?? exercise.sets) ?? 3);
    final reps = (goal?.reps ?? exercise.reps).toLowerCase();
    final number =
        int.tryParse(RegExp(r'^\s*(\d+)').firstMatch(reps)?.group(1) ?? '');
    if (exercise.muscleGroup == 'cardio') {
      if (reps.contains('min')) {
        final minutes = math.max(1, (number ?? 1) * sets);
        return TrainingStats(minutes, minutes * 10);
      }
      if (reps.contains('s')) {
        final minutes = math.max(1, ((number ?? 30) * sets / 60).round());
        return TrainingStats(minutes, minutes * 13);
      }
      final minutes = math.max(5, (sets * (number ?? 15) * .07 + sets).round());
      return TrainingStats(minutes, minutes * 12);
    }
    final perSet = switch (exercise.difficulty) {
      'beginner' => 2.5,
      'advanced' => 5.0,
      _ => 3.5,
    };
    final rate = switch (exercise.difficulty) {
      'beginner' => 5.0,
      'advanced' => 8.0,
      _ => 6.5,
    };
    final minutes = (sets * perSet).round();
    return TrainingStats(minutes, (minutes * rate).round());
  }
}
