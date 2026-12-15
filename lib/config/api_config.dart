class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL', defaultValue: 'http://10.0.2.2:8080');
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/api/usuarios/me';
  static const String exercises = '/api/ejercicios';
}
