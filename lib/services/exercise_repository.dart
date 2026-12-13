import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/exercise.dart';

class ExerciseRepository {
  Future<List<Exercise>> load() async {
    final json =
        jsonDecode(await rootBundle.loadString('assets/exercises.json'))
            as List;
    return json
        .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
