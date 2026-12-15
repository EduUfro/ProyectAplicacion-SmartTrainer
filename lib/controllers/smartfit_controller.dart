import 'package:flutter/foundation.dart';
import '../models/exercise.dart';
import '../models/auth_session.dart';
import '../models/exercise_goal.dart';
import '../models/run_record.dart';
import '../models/user_profile.dart';
import '../models/workout_data.dart';
import '../services/local_storage_service.dart';
import '../services/auth_service.dart';
import '../models/weekly_plan.dart';
import '../models/training_session.dart';
import '../models/exercise_series.dart';
import '../utils/constants.dart';

class SmartFitController extends ChangeNotifier {
  final LocalStorageService _storage;
  final List<Exercise> exercises;
  final List<Exercise> historicalExercises;
  final String catalogSource;
  final AuthSession? authSession;
  List<Exercise> get historyCatalog => {
        for (final e in historicalExercises) e.id: e,
        for (final e in exercises) e.id: e
      }.values.toList();
  WorkoutData _data;
  String _planStatus;
  String get planStatus => _planStatus;
  String? _planError;
  String? get planError => _planError;
  bool _planBusy = false;
  bool get planBusy => _planBusy;
  bool _disposed = false;
  Future<bool>? _planPending;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notifyPlan() {
    if (!_disposed) notifyListeners();
  }

  final Map<String, TrainingSession> _history = {};
  TrainingSession? sessionFor(String date) => _history[date];
  List<TrainingSession> get recordedSessions =>
      _history.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  bool _historyReady = false, _historyBusy = false;
  bool get historyReady => _historyReady;
  bool get historyBusy => _historyBusy;
  String? _historyError;
  String? get historyError => _historyError;
  Future<bool>? _historyPending;

  Future<bool> refreshHistory() {
    if (authSession == null || _disposed || _historyBusy)
      return Future.value(false);
    return _runHistory(() async {
      final days = await AuthService().trainingHistory(authSession!);
      if (_disposed) return false;
      _history
        ..clear()
        ..addEntries(days.map((d) => MapEntry(d.date, d)));
      _historyReady = true;
      if (!await _commit(_data.copyWith(logs: mergeTrainingLogs(logs, days)))) {
        _historyError =
            'Historial descargado; no se pudo guardar la copia local.';
      }
      return true;
    });
  }

  Future<bool> saveRemoteTraining(String date, List<TrainingSet> sets) {
    if (authSession == null ||
        _disposed ||
        _historyBusy ||
        !_historyReady ||
        date != dateKey(DateTime.now()) ||
        !validTrainingSets(sets)) return Future.value(false);
    final allowed = trainingExercises(DateTime.now().weekday - 1)
        .map((e) => e.remoteId)
        .whereType<int>()
        .toSet();
    // Preserve previously recorded exercises even if their catalog entry changed.
    allowed.addAll((_history[date]?.sets ?? const <TrainingSet>[])
        .map((s) => s.exerciseId));
    if (sets.any((s) => !allowed.contains(s.exerciseId)))
      return Future.value(false);
    return _runHistory(() async {
      final saved = await AuthService()
          .saveTraining(authSession!, TrainingSession(date, sets));
      if (_disposed) return false;
      _history[date] = saved;
      if (!await _commit(
          _data.copyWith(logs: mergeTrainingLogs(logs, [saved])))) {
        _historyError =
            'Guardado en servidor; no se pudo guardar la copia local.';
      }
      return true;
    });
  }

  Set<String> recordedExerciseKeys(String date) => authSession != null
      ? (_history[date]?.exerciseKeys ?? <String>{})
      : (_data.localSeries[date]?.keys.toSet() ?? <String>{});

  List<ExerciseSeries> exerciseSeries(String date, Exercise exercise) {
    if (authSession == null) {
      return _data.localSeries[date]?[exercise.id] ?? const <ExerciseSeries>[];
    }
    final sets = (_history[date]?.sets ?? const <TrainingSet>[])
        .where((s) => s.exerciseId == exercise.remoteId)
        .toList()
      ..sort((a, b) => a.number.compareTo(b.number));
    return [for (final s in sets) ExerciseSeries(s.reps, s.kg)];
  }

  Future<bool> saveSingleExercise(
      String date, Exercise exercise, List<ExerciseSeries> series,
      {required bool editing}) async {
    if (_disposed ||
        date != dateKey(DateTime.now()) ||
        profile == null ||
        !validExerciseSeries(series) ||
        !trainingExercises(DateTime.now().weekday - 1)
            .any((e) => e.id == exercise.id)) {
      return false;
    }
    if (authSession != null) {
      if (exercise.remoteId == null || _historyBusy || !_historyReady)
        return false;
      // Pull latest confirmed history before the full-day PUT. No cross-device
      // atomic conflict protection exists in the current backend contract.
      if (!await refreshHistory() ||
          _disposed ||
          date != dateKey(DateTime.now())) return false;
      if (recordedExerciseKeys(date).contains(exercise.id) != editing)
        return false;
      final merged = mergeExerciseSeries(
          _history[date]?.sets ?? const <TrainingSet>[],
          exercise.remoteId!,
          series);
      return saveRemoteTraining(date, merged);
    }
    if (recordedExerciseKeys(date).contains(exercise.id) != editing)
      return false;
    final previous = _data;
    final next = _data.copyWith(
      localSeries: {
        ..._data.localSeries,
        date: {
          ...?_data.localSeries[date],
          exercise.id: List<ExerciseSeries>.of(series),
        }
      },
      logs: {
        ...logs,
        date: {...?logs[date], exercise.id}.toList()
      },
    );
    final saved = await _commit(next);
    if (!saved && identical(_data, next) && !_disposed) {
      await _commit(previous);
    }
    return saved;
  }

  Future<bool> _runHistory(Future<bool> Function() action) {
    _historyBusy = true;
    _historyError = null;
    final task = _executeHistory(action);
    _historyPending = task;
    _notifyPlan();
    return task;
  }

  Future<bool> _executeHistory(Future<bool> Function() action) async {
    try {
      return await action();
    } on SessionException catch (e) {
      _historyReady = false;
      _historyError = e.unauthorized
          ? 'Sesión no válida. Vuelve a iniciar sesión.'
          : '${e.message} Actualiza el historial antes de guardar.';
      return false;
    } catch (_) {
      _historyReady = false;
      _historyError =
          'No se pudo confirmar el historial. Actualiza desde el servidor.';
      return false;
    } finally {
      _historyBusy = false;
      _notifyPlan();
    }
  }

  int _tab = 0;
  int _day = DateTime.now().weekday - 1;
  String _filter = 'all';
  bool _levels = false;
  Future<void> _pendingSave = Future<void>.value();

  SmartFitController(
      {required LocalStorageService storage,
      required List<Exercise> exercises,
      List<Exercise> historicalExercises = const [],
      this.catalogSource = 'local',
      this.authSession,
      String initialPlanStatus = 'local'})
      : _planStatus = initialPlanStatus,
        _storage = storage,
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
    _notifyPlan();
    return result;
  }

  Future<bool> saveProfile(UserProfile value) =>
      _commit(_data.copyWith(profile: value));

  void addRun(RunRecord value) {
    _commit(_data.copyWith(runs: [...runs, value]));
  }

  void saveGoal(String id, ExerciseGoal value) {
    _commit(_data.copyWith(goals: {...goals, id: value}));
  }

  Future<bool> setPlan(List<String> value) {
    if (!validWeeklyPlan(value) || _disposed || _planBusy)
      return Future.value(false);
    final next = List<String>.of(value);
    if (authSession == null) return _commit(_data.copyWith(plan: next));
    if (_planStatus == 'pending') {
      _planError = 'Actualiza desde el servidor antes de guardar.';
      _notifyPlan();
      return Future.value(false);
    }
    return _runPlan(() async {
      final saved = await AuthService().saveWeeklyPlan(authSession!, next);
      if (_disposed) return false;
      _planStatus = 'remote';
      if (!await _commit(_data.copyWith(plan: saved))) {
        _planError = 'Guardado en servidor; no se pudo guardar la copia local.';
      }
      return true;
    });
  }

  Future<bool> refreshPlan() {
    if (authSession == null || _disposed || _planBusy)
      return Future.value(false);
    return _runPlan(() async {
      final result = await AuthService().weeklyPlan(authSession!);
      if (_disposed) return false;
      if (result == null) {
        _planStatus = 'new';
        return true;
      }
      _planStatus = 'remote';
      if (!await _commit(_data.copyWith(plan: result))) {
        _planError = 'Plan descargado; no se pudo guardar la copia local.';
      }
      return true;
    });
  }

  Future<bool> _runPlan(Future<bool> Function() action) {
    _planBusy = true;
    _planError = null;
    final task = _executePlan(action);
    _planPending = task;
    _notifyPlan();
    return task;
  }

  Future<bool> _executePlan(Future<bool> Function() action) async {
    try {
      return await action();
    } on SessionException catch (e) {
      _planStatus = 'pending';
      _planError = e.unauthorized
          ? 'Sesión no válida. Vuelve a iniciar sesión.'
          : '${e.message} Actualiza el plan antes de volver a guardar.';
      return false;
    } catch (_) {
      _planStatus = 'pending';
      _planError = 'No se pudo confirmar el plan. Actualiza desde el servidor.';
      return false;
    } finally {
      _planBusy = false;
      _notifyPlan();
    }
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
    if (authSession != null ||
        date != dateKey(DateTime.now()) ||
        profile == null) {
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

  Future<void> flushPending() async {
    await _planPending;
    await _historyPending;
    await _pendingSave;
  }

  // Mantiene el comportamiento de la versión actual: borrar datos al confirmar.
  void clearProfile() {
    _tab = 0;
    _commit(WorkoutData());
  }
}
