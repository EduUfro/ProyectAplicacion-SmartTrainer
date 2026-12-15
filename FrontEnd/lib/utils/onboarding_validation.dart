// Validaciones del perfil local; no requieren Flutter ni conexión a Internet.
String? validateProfileName(String? value) =>
    (value ?? '').trim().isEmpty ? 'Ingresa tu nombre' : null;

String? validateProfileEmail(String? value, {bool skip = false}) {
  if (skip) {
    return null;
  }
  final email = (value ?? '').trim();
  if (email.isEmpty) {
    return 'Ingresa tu correo o continúa sin correo';
  }
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'Ingresa un correo válido';
  }
  return null;
}

double? parseProfileMeasurement(String? value) {
  final number = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  return number != null && number.isFinite && number > 0 ? number : null;
}

String? validateProfileMeasurement(String? value, String label) =>
    parseProfileMeasurement(value) == null ? '$label no válido' : null;

int? parseProfileAge(String? value) {
  final age = int.tryParse((value ?? '').trim());
  return age != null && age > 0 ? age : null;
}

String? validateProfileAge(String? value) =>
    parseProfileAge(value) == null ? 'Ingresa una edad válida en años' : null;
