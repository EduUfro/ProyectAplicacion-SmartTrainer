import '../models/exercise.dart';
import '../models/run_record.dart';
import 'constants.dart';
import 'training_stats.dart';

const monthNames = <String>[
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

/// Calendar starts on Monday. Null cells are padding, not dates.
List<DateTime?> monthCells(DateTime month) {
  final first = DateTime(month.year, month.month, 1);
  final length = DateTime(month.year, month.month + 1, 0).day;
  final cells = <DateTime?>[
    ...List<DateTime?>.filled(first.weekday - 1, null),
    for (var day = 1; day <= length; day++)
      DateTime(month.year, month.month, day),
  ];
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return cells;
}

String historyDateLabel(DateTime date) =>
    '${days[date.weekday - 1]}, ${date.day} de ${monthNames[date.month - 1].toLowerCase()} de ${date.year}';

/// Read-only projection of confirmed records. No plan, goals or draft extras.
class WorkoutHistory {
  final Map<String, List<String>> _logs;
  final List<RunRecord> _runs;
  final Map<String, Exercise> _catalog;

  WorkoutHistory(
      {required Map<String, List<String>> logs,
      required List<RunRecord> runs,
      required List<Exercise> exercises})
      : _logs = logs,
        _runs = runs,
        _catalog = {for (final exercise in exercises) exercise.id: exercise};

  List<String> exerciseIds(String date) =>
      (_logs[date] ?? const <String>[]).toSet().toList();
  Exercise? exercise(String id) => _catalog[id];
  List<RunRecord> runsOn(String date) =>
      _runs.where((r) => r.date == date).toList();
  bool hasWorkout(String date) => exerciseIds(date).isNotEmpty;
  bool hasRun(String date) => _runs.any((r) => r.date == date);
  int get sessions => _logs.keys.where(hasWorkout).length;
  int get totalExercises =>
      _logs.keys.fold(0, (sum, date) => sum + exerciseIds(date).length);

  // Historical records contain IDs only. Use catalog estimates, never today's goals.
  TrainingStats statsOn(String date) {
    var stats = const TrainingStats(0, 0);
    for (final id in exerciseIds(date)) {
      final item = exercise(id);
      if (item != null) {
        stats = stats + TrainingStats.estimate(item, null);
      }
    }
    return stats;
  }

  TrainingStats get totalStats => _logs.keys
      .fold(const TrainingStats(0, 0), (sum, date) => sum + statsOn(date));
}
