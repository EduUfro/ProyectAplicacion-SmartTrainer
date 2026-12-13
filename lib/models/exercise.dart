class Exercise {
  final String id, name, muscleGroup, difficulty, description, sets, reps;
  final bool equipment;

  const Exercise(
      {required this.id,
      required this.name,
      required this.muscleGroup,
      required this.difficulty,
      required this.description,
      required this.sets,
      required this.reps,
      required this.equipment});

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
        id: json['id'] as String,
        name: json['name'] as String,
        muscleGroup: json['muscleGroup'] as String,
        difficulty: json['difficulty'] as String,
        description: json['description'] as String,
        sets: json['sets'].toString(),
        reps: json['reps'].toString(),
        equipment: json['equipment'] == true,
      );
}
