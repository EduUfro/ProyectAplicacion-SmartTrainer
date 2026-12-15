import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/user_profile.dart';
import '../models/auth_session.dart';
import '../models/weekly_plan.dart';
import '../models/training_session.dart';

class RegistrationException implements Exception {
  final String message;
  const RegistrationException(this.message);
}

String? validateRegistrationPassword(String? value) {
  final password = value ?? '';
  if (password.length < 8 || password.trim().isEmpty) {
    return 'Introduce al menos 8 caracteres';
  }
  if (utf8.encode(password).length > 72) {
    return 'La contraseña no puede superar 72 bytes (BCrypt)';
  }
  return null;
}

class SessionException implements Exception {
  final String message;
  final bool unauthorized;
  const SessionException(this.message, {this.unauthorized = false});
}

class AuthService {
  Uri _uri(String path) {
    final uri = Uri.parse(ApiConfig.baseUrl + path);
    if (uri.scheme != 'https' &&
        !(kDebugMode &&
            uri.scheme == 'http' &&
            uri.host == '10.0.2.2' &&
            uri.port == 8080)) {
      throw const SessionException(
          'Usa HTTPS o el servidor local de desarrollo.');
    }
    return uri;
  }

  Future<dynamic> _request(String path,
      {Map<String, dynamic>? body, String? token, String? method}) async {
    final client = http.Client();
    try {
      final request =
          http.Request(method ?? (body == null ? 'GET' : 'POST'), _uri(path));
      request.followRedirects = false;
      request.headers['Accept'] = 'application/json';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json; charset=UTF-8';
        request.body = jsonEncode(body);
      }
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const SessionException(
            'Credenciales incorrectas o sesión no válida.',
            unauthorized: true);
      }
      if (response.statusCode != 200) {
        throw SessionException(
            'No se pudo acceder al servidor (HTTP ${response.statusCode}).');
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on SessionException {
      rethrow;
    } on TimeoutException {
      throw const SessionException('Tiempo de espera agotado.');
    } on http.ClientException {
      throw const SessionException('No se pudo conectar con Spring Boot.');
    } catch (_) {
      throw const SessionException('Respuesta del servidor no válida.');
    } finally {
      client.close();
    }
  }

  Future<AuthSession> login(String email, String password) async {
    final started = DateTime.now();
    final data = Map<String, dynamic>.from(await _request(ApiConfig.login,
            body: {'email': email.trim().toLowerCase(), 'password': password})
        as Map);
    final token = data['token'];
    final seconds = data['expiresIn'];
    if (data['okono'] != 'ok' ||
        data['tokenType'] != 'Bearer' ||
        token is! String ||
        token.isEmpty ||
        seconds is! int ||
        seconds <= 0 ||
        seconds > 3600) {
      throw const SessionException(
          'El backend no devolvió una sesión JWT válida.');
    }
    return AuthSession(token, started.add(Duration(seconds: seconds)));
  }

  Future<RemoteProfile> profile(AuthSession session) async {
    if (session.expired)
      throw const SessionException('Sesión expirada.', unauthorized: true);
    return _parseProfile(await _request(ApiConfig.me, token: session.token));
  }

  RemoteProfile _parseProfile(dynamic data) {
    try {
      final profile =
          RemoteProfile.fromJson(Map<String, dynamic>.from(data as Map));
      if (profile.id <= 0 ||
          profile.email.isEmpty ||
          profile.name.isEmpty ||
          !profile.weight.isFinite ||
          !profile.initialWeight.isFinite ||
          !profile.height.isFinite ||
          profile.weight <= 0 ||
          profile.initialWeight <= 0 ||
          profile.height <= 0) {
        throw const FormatException();
      }
      return profile;
    } catch (_) {
      throw const SessionException('Perfil remoto no válido.');
    }
  }

  Future<RemoteProfile> updateProfile(AuthSession session,
      {required String name,
      required int height,
      required int? age,
      required String sex}) async {
    if (session.expired)
      throw const SessionException('Sesión expirada.', unauthorized: true);
    return _parseProfile(await _request(ApiConfig.me,
        method: 'PUT',
        token: session.token,
        body: {
          'nombre': name.trim(),
          'altura': height,
          'edad': age,
          'sexo': sex
        }));
  }

  Future<RemoteProfile> recordWeight(AuthSession session, double kg) async {
    if (session.expired)
      throw const SessionException('Sesión expirada.', unauthorized: true);
    return _parseProfile(await _request(ApiConfig.weightHistory,
        token: session.token, body: {'pesoKg': kg}));
  }

  Future<List<WeightRecord>> weightHistory(AuthSession session) async {
    if (session.expired)
      throw const SessionException('Sesión expirada.', unauthorized: true);
    final data = await _request(ApiConfig.weightHistory, token: session.token);
    try {
      return (data as List)
          .map(
              (e) => WeightRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      throw const SessionException('Historial de peso no válido.');
    }
  }

  Future<List<String>?> weeklyPlan(AuthSession session) async {
    if (session.expired)
      throw const SessionException('Sesión expirada.', unauthorized: true);
    final result = await _request(ApiConfig.weeklyPlan, token: session.token);
    try {
      return parseWeeklyPlan(result);
    } catch (_) {
      throw const SessionException('Plan remoto no válido.');
    }
  }

  Future<List<String>> saveWeeklyPlan(
      AuthSession session, List<String> plan) async {
    if (session.expired)
      throw const SessionException('Sesión expirada.', unauthorized: true);
    if (!validWeeklyPlan(plan))
      throw const SessionException('El plan debe tener siete grupos válidos.');
    final result = await _request(ApiConfig.weeklyPlan,
        method: 'PUT', token: session.token, body: {'dias': plan});
    try {
      final saved = parseWeeklyPlan(result);
      if (saved == null || !listEquals(saved, plan))
        throw const FormatException();
      return saved;
    } catch (_) {
      throw const SessionException('No se pudo confirmar el plan remoto.');
    }
  }

  Future<List<TrainingSession>> trainingHistory(AuthSession session) async {
    if (session.expired)
      throw const SessionException('Sesión expirada.', unauthorized: true);
    final data =
        await _request(ApiConfig.trainingHistory, token: session.token);
    try {
      final days = (data as List)
          .map((e) =>
              TrainingSession.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (days.map((e) => e.date).toSet().length != days.length)
        throw const FormatException();
      return days;
    } catch (_) {
      throw const SessionException('Historial remoto no válido.');
    }
  }

  Future<TrainingSession> saveTraining(
      AuthSession session, TrainingSession day) async {
    if (session.expired)
      throw const SessionException('Sesión expirada.', unauthorized: true);
    if (!validTrainingDate(day.date) || !validTrainingSets(day.sets))
      throw const SessionException('Jornada inválida.');
    final data = await _request('${ApiConfig.trainingHistory}/${day.date}',
        method: 'PUT', token: session.token, body: day.toJson());
    try {
      final saved =
          TrainingSession.fromJson(Map<String, dynamic>.from(data as Map));
      if (saved.date != day.date ||
          saved.sets.length != day.sets.length ||
          !day.sets.every((s) => saved.sets.any((t) =>
              s.exerciseId == t.exerciseId &&
              s.number == t.number &&
              s.reps == t.reps &&
              s.kg == t.kg))) throw const FormatException();
      return saved;
    } catch (_) {
      throw const SessionException('No se pudo confirmar la jornada.');
    }
  }

  Future<void> register(UserProfile profile, String password) async {
    final uri = Uri.parse(ApiConfig.baseUrl + ApiConfig.register);
    // HTTP sin TLS solamente en la prueba local del emulador.
    if (uri.scheme != 'https' &&
        !(kDebugMode &&
            uri.scheme == 'http' &&
            uri.host == '10.0.2.2' &&
            uri.port == 8080)) {
      throw const RegistrationException(
          'Usa HTTPS o el servidor local de desarrollo.');
    }
    final passwordError = validateRegistrationPassword(password);
    if (passwordError != null) throw RegistrationException(passwordError);
    if (!profile.height.isFinite ||
        profile.height <= 0 ||
        profile.height != profile.height.roundToDouble() ||
        profile.height > 2147483647 ||
        !profile.weight.isFinite ||
        profile.weight <= 0 ||
        profile.weight > 3.4e38) {
      throw const RegistrationException(
          'Peso o altura fuera del formato admitido.');
    }
    final client = http.Client();
    try {
      final response = await client
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'nombre': profile.name,
              'email': profile.email,
              'password': password,
              'pesoInicial': profile.weight,
              'altura': profile.height.toInt(),
              'edad': profile.age > 0 ? profile.age.toInt() : null,
              'sexo': profile.sex,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 201) return;
      if (response.statusCode == 409) {
        throw const RegistrationException('Este correo ya está registrado.');
      }
      if (response.statusCode == 400) {
        throw const RegistrationException(
            'El servidor rechazó los datos del registro.');
      }
      throw RegistrationException(
          'No se pudo confirmar el registro (HTTP ${response.statusCode}). Comprueba el servidor antes de volver a intentar.');
    } on TimeoutException {
      throw const RegistrationException(
          'Tiempo de espera agotado. Comprueba si el usuario se creó antes de reintentar.');
    } on http.ClientException {
      throw const RegistrationException(
          'No se pudo comunicar con el servidor. Verifica que el backend esté activo.');
    } finally {
      client.close();
    }
  }
}
