import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'controllers/smartfit_controller.dart';
import 'services/exercise_repository.dart';
import 'services/local_storage_service.dart';
import 'smartfit.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final exercises = await ExerciseRepository().load();
  final controller = SmartFitController(
    storage: LocalStorageService(prefs),
    exercises: exercises,
  );
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.darkTheme,
    home: SmartFit(controller: controller),
  ));
}
