import 'package:flutter/foundation.dart';
import '../models/exercise.dart';
import '../models/exercise_goal.dart';
import '../models/run_record.dart';
import '../models/user_profile.dart';
import '../models/workout_data.dart';
import '../services/local_storage_service.dart';
import '../utils/constants.dart';

class SmartFitController extends ChangeNotifier {
  final LocalStorageService _storage;
  final List<Exercise> exercises;
  final List<Exercise> historicalExercises;
  final String catalogSource;
  List<Exercise> get historyCatalog => {for (final e in historicalExercises) e.id: e, for (final e in exercises) e.id: e}.values.toList();
  WorkoutData _data;
  int _tab = 0;
  int _day = DateTime.now().weekday - 1;
  String _filter = 'all';
  bool _levels = false;
  Future<void> _pendingSave = Future<void>.value();

  SmartFitController(
      {required LocalStorageService storage, required List<Exercise> exercises,
      List<Exercise> historicalExercises = const [], this.catalogSource = 'local'})
      : _storage = storage,
        exercises = List.unmodifiable(exercises),
        historicalExercises = List.unmodifiable(historicalExercises),
        _data = storage.load();

  UserProfile? get profile => _data.profile;
  Map<String, ExerciseGoal> get goals => _data.goals;
  Map<String, List<String>> get logs => _data.logs;
  List<String> get plan => _data.plan;
  List<RunRecord> get runs => _data.runs;
  int get tab => _tab;
  int get day => _day;
  String get filter => _filter;
  bool get levels => _levels;

  void setTab(int value) {
    _tab = value;
    notifyListeners();
  }

  void setDay(int value) {
    _day = value;
    notifyListeners();
  }

  void setFilter(String value) {
    _filter = value;
    notifyListeners();
  }

  void setLevels(bool value) {
    _levels = value;
    notifyListeners();
  }

  Future<bool> _commit(WorkoutData data) {
    _data = data;
    // Guardar en orden para evitar que cambios rápidos sobrescriban datos nuevos.
    final result = _pendingSave.then((_) async {
      try {
        await _storage.save(data);
        return true;
      } catch (error) {
        debugPrint('SmartFit: error de almacenamiento: $error');
        return false;
      }
    });
    _pendingSave = result.then<void>((_) {});
    notifyListeners();
    return result;
  }

  void saveProfile(UserProfile value) {
    _commit(_data.copyWith(profile: value));
  }

  void addRun(RunRecord value) {
    _commit(_data.copyWith(runs: [...runs, value]));
  }

  void saveGoal(String id, ExerciseGoal value) {
    _commit(_data.copyWith(goals: {...goals, id: value}));
  }

  Future<bool> setPlan(List<String> value) {
    if (value.length != days.length ||
        value.any((g) => !groups.containsKey(g))) {
      return Future<bool>.value(false);
    }
    return _commit(_data.copyWith(plan: value));
  }

  void setPlanDay(int index, String value) {
    final next = List<String>.of(plan)..[index] = value;
    setPlan(next);
  }

  String dateForDay(int index) {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    return dateKey(DateTime(monday.year, monday.month, monday.day + index));
  }

  String get trainingDate => dateForDay(day);

  List<Exercise> trainingExercises(int index) {
    final date = dateForDay(index);
    final ids = <String>{
      for (final e in exercises.where((e) => e.muscleGroup == plan[index]))
        e.id,
      ...?_data.trainingExtras[date],
      ...?logs[date],
    };
    final byId = {for (final e in historyCatalog) e.id: e};
    return [
      for (final id in ids)
        if (byId.containsKey(id)) byId[id]!
    ];
  }

  Future<bool> addTrainingExercises(String date, Iterable<String> ids) {
    final valid = exercises.map((e) => e.id).toSet();
    final extras = <String>{
      ...?_data.trainingExtras[date],
      ...ids.where(valid.contains)
    };
    return _commit(_data.copyWith(trainingExtras: {
      ..._data.trainingExtras,
      date: extras.toList(),
    }));
  }

  Future<bool> finishTraining(String date, Iterable<String> ids) async {
    // Como en Figma, solo se registra la jornada de hoy.
    if (date != dateKey(DateTime.now()) || profile == null) {
      return false;
    }
    final allowed =
        trainingExercises(DateTime.now().weekday - 1).map((e) => e.id).toSet();
    final selected = ids.where(allowed.contains).toSet().toList();
    if (selected.isEmpty) {
      return false;
    }
    // Un registro por fecha; editar no duplica los ejercicios ni los niveles.
    return _commit(_data.copyWith(logs: {...logs, date: selected}));
  }

  void setExerciseDone(String date, String id, bool done) {
    final selected = List<String>.of(logs[date] ?? []);
    if (done) {
      if (!selected.contains(id)) {
        selected.add(id);
      }
    } else {
      selected.remove(id);
    }
    _commit(_data.copyWith(logs: {...logs, date: selected}));
  }

  int count(String group) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    int n = 0;
    for (final entry in logs.entries) {
      if (!levels && DateTime.parse(entry.key).isBefore(start)) {
        continue;
      }
      for (final id in entry.value) {
        if (historyCatalog.any((e) => e.id == id && e.muscleGroup == group)) {
          n++;
        }
      }
    }
    return n;
  }

  int level(int n) =>
      [0, 5, 12, 22, 35, 50, 70, 95, 125, 160, 200]
          .where((x) => x <= n)
          .length -
      1;

  Future<void> flushPending() => _pendingSave;

  // Mantiene el comportamiento de la versión actual: borrar datos al confirmar.
  void clearProfile() {
    _tab = 0;
    _commit(WorkoutData());
  }
}
