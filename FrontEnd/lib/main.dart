import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/exercise_repository.dart';
import 'screens/session_gate.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final exercises = await ExerciseRepository().load();
  runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: SessionGate(prefs: prefs, exercises: exercises)));
}
