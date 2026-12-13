import 'dart:convert';
import '../lib/models/user_profile.dart';
import '../lib/utils/onboarding_validation.dart';

void check(bool ok, String description) {
  if (!ok) {
    throw StateError(description);
  }
}

void main() {
  check(validateProfileName('  ') != null, 'Nombre vacío');
  check(validateProfileName('Ana') == null, 'Nombre válido');
  check(validateProfileEmail('') != null, 'Correo obligatorio en Continuar');
  check(
      validateProfileEmail('') != null &&
          validateProfileEmail('', skip: true) == null,
      'Ruta sin correo');
  check(validateProfileEmail('ana@ejemplo.com') == null, 'Correo válido');
  check(validateProfileEmail('ana@') != null, 'Correo incorrecto');
  check(
      validateProfileEmail('ana @ejemplo.com') != null, 'Correo con espacios');
  check(parseProfileMeasurement('75,5') == 75.5, 'Decimal con coma');
  check(parseProfileMeasurement('175.2') == 175.2, 'Decimal con punto');
  for (final value in ['', '0', '-1', 'NaN', 'Infinity', '1e999', 'abc']) {
    check(parseProfileMeasurement(value) == null, 'Medición inválida: $value');
  }
  check(parseProfileAge('22') == 22, 'Edad válida');
  for (final value in ['', '0', '-1', '22.5', 'NaN', 'abc']) {
    check(parseProfileAge(value) == null, 'Edad inválida: $value');
  }
  const profile = UserProfile(
      name: 'Ana', email: '', weight: 75.5, height: 175, age: 22, sex: 'other');
  final restored = UserProfile.fromJson(
      jsonDecode(jsonEncode(profile.toJson())) as Map<String, dynamic>);
  check(
      restored.name == 'Ana' &&
          restored.email.isEmpty &&
          restored.weight == 75.5 &&
          restored.height == 175 &&
          restored.age == 22 &&
          restored.sex == 'other',
      'Compatibilidad JSON del perfil');
  print('Validaciones de bienvenida y perfil correctas.');
}
