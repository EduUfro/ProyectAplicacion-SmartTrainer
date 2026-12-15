class TrainingSet {
  final int exerciseId, number, reps;
  final double kg;
  const TrainingSet(this.exerciseId, this.number, this.reps, this.kg);
  factory TrainingSet.fromJson(Map<String, dynamic> j) => TrainingSet(
      j['ejercicioId'] as int,
      j['numeroSerie'] as int,
      j['repeticiones'] as int,
      (j['pesoKg'] as num).toDouble());
  Map<String, dynamic> toJson() => {
        'ejercicioId': exerciseId,
        'numeroSerie': number,
        'repeticiones': reps,
        'pesoKg': kg
      };
}

bool validTrainingDate(String date) {
  final parsed = DateTime.tryParse(date);
  return parsed != null &&
      parsed.year >= 2000 &&
      parsed.year <= 2100 &&
      RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) &&
      parsed.toIso8601String().substring(0, 10) == date;
}

bool validTrainingSets(List<TrainingSet> sets) {
  if (sets.isEmpty || sets.length > 500) return false;
  final numbers = <int, Set<int>>{};
  for (final s in sets) {
    if (s.exerciseId <= 0 ||
        s.number < 1 ||
        s.number > 20 ||
        s.reps < 1 ||
        s.reps > 1000 ||
        !s.kg.isFinite ||
        s.kg < 0 ||
        s.kg > 999.99 ||
        (s.kg * 100 - (s.kg * 100).round()).abs() > 0.000001) return false;
    if (!numbers.putIfAbsent(s.exerciseId, () => <int>{}).add(s.number))
      return false;
  }
  return numbers.values
      .every((ns) => List.generate(ns.length, (i) => i + 1).every(ns.contains));
}

class TrainingSession {
  final String date;
  final List<TrainingSet> sets;
  TrainingSession(this.date, List<TrainingSet> sets)
      : sets = List.unmodifiable(sets);
  factory TrainingSession.fromJson(Map<String, dynamic> j) {
    final date = j['fecha'] as String;
    final sets = (j['series'] as List)
        .map((e) => TrainingSet.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    if (!validTrainingDate(date) || !validTrainingSets(sets))
      throw const FormatException('Jornada inválida');
    return TrainingSession(date, sets);
  }
  Map<String, dynamic> toJson() =>
      {'fecha': date, 'series': sets.map((s) => s.toJson()).toList()};
  Set<String> get exerciseKeys => sets.map((s) => 'db:${s.exerciseId}').toSet();
}

// Las fechas que no están en el servidor se mantienen como registros locales.
Map<String, List<String>> mergeTrainingLogs(
    Map<String, List<String>> local, Iterable<TrainingSession> remote) {
  final result = <String, List<String>>{...local};
  for (final day in remote) {
    result[day.date] = {...?local[day.date], ...day.exerciseKeys}
        .where((id) => !id.startsWith('db:') || day.exerciseKeys.contains(id))
        .toList();
  }
  return result;
}
