class ExerciseGoal {
  final String sets, reps, unit;
  final double? weight;

  const ExerciseGoal(
      {required this.sets,
      required this.reps,
      required this.weight,
      required this.unit});

  factory ExerciseGoal.fromJson(Map<String, dynamic> json) => ExerciseGoal(
        sets: json['sets'].toString(),
        reps: json['reps'].toString(),
        weight: (json['weight'] as num?)?.toDouble(),
        unit: json['unit'] as String? ?? 'kg',
      );

  Map<String, dynamic> toJson() => {
        'sets': sets,
        'reps': reps,
        'weight': weight,
        'unit': unit,
      };
}
