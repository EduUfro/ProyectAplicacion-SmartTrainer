// IDs del servidor y del catálogo anterior pertenecen a espacios distintos.
String normalizeExerciseText(String value) {
  var text = value.trim().toLowerCase();
  const accents = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n'
  };
  accents.forEach((from, to) {
    text = text.replaceAll(from, to);
  });
  return text;
}

class Exercise {
  final String id, name, muscleGroup, difficulty, description, sets, reps;
  final bool equipment, equipmentKnown;
  final int? remoteId;
  final List<String> labels, muscleGroups;
  final String? mediaFile;

  const Exercise(
      {required this.id,
      required this.name,
      required this.muscleGroup,
      required this.difficulty,
      required this.description,
      required this.sets,
      required this.reps,
      required this.equipment,
      this.equipmentKnown = true,
      this.remoteId,
      this.labels = const [],
      this.muscleGroups = const [],
      this.mediaFile});

  bool get canSetWeight => equipment || !equipmentKnown;
  bool matchesGroup(String group) =>
      group == 'all' || muscleGroup == group || muscleGroups.contains(group);

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      muscleGroup: json['muscleGroup'] as String,
      difficulty: json['difficulty'] as String,
      description: json['description'] as String,
      sets: json['sets'].toString(),
      reps: json['reps'].toString(),
      equipment: json['equipment'] == true);

  factory Exercise.fromRemoteJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final name = (json['nombre'] as String).trim();
    final labels = List<String>.from(json['etiquetas'] as List);
    if (id <= 0 || name.isEmpty)
      throw const FormatException('Ejercicio inválido');
    const mapping = {
      'pecho': 'chest',
      'espalda': 'back',
      'hombros': 'shoulders',
      'biceps': 'arms',
      'triceps': 'arms',
      'antebrazos': 'arms',
      'cuadriceps': 'legs',
      'isquiosurales': 'legs',
      'gluteos': 'legs',
      'pantorrillas': 'legs',
      'aductores': 'legs',
      'abdomen': 'core',
      'core': 'core',
      'cardio': 'cardio',
      'cuerpo completo': 'fullbody'
    };
    final mapped = labels
        .map((e) => mapping[normalizeExerciseText(e)])
        .whereType<String>()
        .toSet();
    // El servidor no distingue músculo principal: prioridad local para el plan.
    const priority = [
      'cardio',
      'legs',
      'chest',
      'back',
      'shoulders',
      'arms',
      'core',
      'fullbody'
    ];
    final ordered = priority.where(mapped.contains).toList();
    final difficulty =
        switch (normalizeExerciseText(json['dificultad'] as String)) {
      'principiante' => 'beginner',
      'intermedio' => 'intermediate',
      'avanzado' => 'advanced',
      _ => 'unknown',
    };
    return Exercise(
        id: 'db:$id',
        remoteId: id,
        name: name,
        description: json['descripcion'] as String? ?? '',
        mediaFile: json['nombreArchivoGif'] as String?,
        muscleGroup: ordered.isEmpty ? 'unknown' : ordered.first,
        muscleGroups: List.unmodifiable(ordered),
        labels: List.unmodifiable(labels),
        difficulty: difficulty,
        sets: '3',
        reps: '10',
        equipment: false,
        equipmentKnown: false);
  }
}
