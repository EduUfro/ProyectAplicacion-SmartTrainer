import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/auth_session.dart';
import '../models/exercise.dart';
import 'auth_service.dart';

class ExerciseCatalog {
  final List<Exercise> exercises;
  final String source;
  const ExerciseCatalog(this.exercises, this.source);
}

class ExerciseRepository {
  Future<List<Exercise>> load() async {
    final json =
        jsonDecode(await rootBundle.loadString('assets/exercises.json'))
            as List;
    return json
        .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static List<Exercise> parseRemote(String body) {
    final decoded = jsonDecode(body) as List;
    final list = decoded
        .map(
            (e) => Exercise.fromRemoteJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    if (list.isEmpty || list.map((e) => e.id).toSet().length != list.length) {
      throw const FormatException('Catálogo vacío o con IDs duplicados');
    }
    return list;
  }

  Future<ExerciseCatalog> loadForSession(AuthSession session,
      SharedPreferences prefs, String scope, List<Exercise> local) async {
    final cacheKey = '$scope.exerciseCatalog.v1';
    final uri = Uri.parse(ApiConfig.baseUrl + ApiConfig.exercises);
    if (session.expired)
      throw const SessionException('Sesión expirada.', unauthorized: true);
    if (uri.scheme != 'https' &&
        !(kDebugMode &&
            uri.scheme == 'http' &&
            uri.host == '10.0.2.2' &&
            uri.port == 8080)) {
      throw const SessionException(
          'Usa HTTPS o el servidor local de desarrollo.');
    }
    final client = http.Client();
    try {
      final request = http.Request('GET', uri)..followRedirects = false;
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer ${session.token}'
      });
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const SessionException(
            'Sesión no autorizada para consultar ejercicios.',
            unauthorized: true);
      }
      if (response.statusCode != 200)
        throw const FormatException('Catálogo no disponible');
      final body = utf8.decode(response.bodyBytes);
      final exercises = parseRemote(body);
      // La caché no contiene tokens, contraseñas ni registros de entrenamiento.
      try {
        await prefs.setString(cacheKey, body);
      } catch (_) {/* El catálogo recibido sigue disponible. */}
      return ExerciseCatalog(exercises, 'remote');
    } on SessionException {
      rethrow;
    } catch (_) {
      try {
        final cached = prefs.getString(cacheKey);
        if (cached != null)
          return ExerciseCatalog(parseRemote(cached), 'cache');
      } catch (_) {/* Caché ausente o inválida. */}
      return ExerciseCatalog(local, 'fallback');
    } finally {
      client.close();
    }
  }
}
