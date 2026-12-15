import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exercise_goal.dart';
import '../models/exercise_series.dart';
import '../models/run_record.dart';
import '../models/user_profile.dart';
import '../models/workout_data.dart';
import '../utils/constants.dart';

class LocalStorageService {
  final SharedPreferences _prefs;
  final String scope;
  LocalStorageService(this._prefs, {this.scope = ''});
  String _key(String key) => scope.isEmpty ? key : '$scope.$key';

  Map<String, dynamic> _readMap(String key) => Map<String, dynamic>.from(
      jsonDecode(_prefs.getString(_key(key)) ?? '{}') as Map);

  WorkoutData load() {
    final profile = _readMap('profile');
    final goals = _readMap('goals');
    final logs = _readMap('logs');
    final localSeries = _readMap('localSeries');
    final extras = _readMap('trainingExtras');
    final runs = jsonDecode(_prefs.getString(_key('runs')) ?? '[]') as List;
    return WorkoutData(
      profile: profile.isEmpty ? null : UserProfile.fromJson(profile),
      goals: goals.map((id, value) => MapEntry(
          id, ExerciseGoal.fromJson(Map<String, dynamic>.from(value as Map)))),
      logs: logs.map(
          (date, value) => MapEntry(date, List<String>.from(value as List))),
      trainingExtras: extras.map(
          (date, value) => MapEntry(date, List<String>.from(value as List))),
      localSeries: {
        for (final day in localSeries.entries)
          day.key: {
            for (final exercise
                in Map<String, dynamic>.from(day.value as Map).entries)
              exercise.key: [
                for (final row in exercise.value as List)
                  ExerciseSeries.fromJson(Map<String, dynamic>.from(row as Map))
              ],
          },
      },
      plan: _prefs.getStringList(_key('plan')) ?? defaultPlan,
      runs: runs
          .map((value) =>
              RunRecord.fromJson(Map<String, dynamic>.from(value as Map)))
          .toList(),
    );
  }

  Future<void> save(WorkoutData data) async {
    final results = await Future.wait<bool>([
      _prefs.setString(
          _key('profile'), jsonEncode(data.profile?.toJson() ?? {})),
      _prefs.setString(
          _key('goals'),
          jsonEncode(
              data.goals.map((id, goal) => MapEntry(id, goal.toJson())))),
      _prefs.setString(_key('logs'), jsonEncode(data.logs)),
      _prefs.setString(_key('trainingExtras'), jsonEncode(data.trainingExtras)),
      _prefs.setString(
          _key('localSeries'),
          jsonEncode({
            for (final day in data.localSeries.entries)
              day.key: {
                for (final exercise in day.value.entries)
                  exercise.key:
                      exercise.value.map((row) => row.toJson()).toList(),
              },
          })),
      _prefs.setStringList(_key('plan'), data.plan),
      _prefs.setString(
          _key('runs'), jsonEncode(data.runs.map((r) => r.toJson()).toList())),
    ]);
    if (results.contains(false)) {
      throw StateError('No se pudo guardar todo el estado local.');
    }
  }
}
