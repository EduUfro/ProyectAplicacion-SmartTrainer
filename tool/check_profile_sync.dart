import '../lib/models/auth_session.dart';
void main() {
  final profile = RemoteProfile.fromJson({'id': 1, 'nombre': 'Usuario', 'email': 'prueba@example.com', 'pesoInicial': 75.5, 'pesoActual': 76.0, 'altura': 175, 'edad': 22, 'sexo': 'other'});
  if (profile.initialWeight != 75.5 || profile.toLocal(null).weight != 76 || profile.toLocal(null).age != 22 || profile.toLocal(null).sex != 'other') { throw StateError('Perfil remoto incorrecto'); }
  final old = RemoteProfile.fromJson({'id': 1, 'nombre': 'Usuario', 'email': 'prueba@example.com', 'pesoInicial': 75.5, 'altura': 175});
  if (old.weight != 75.5 || old.toLocal(null).age != 0) throw StateError('Perfil anterior incompatible');
  final record = WeightRecord.fromJson({'id': 1, 'pesoKg': 76, 'registradoEn': '2026-12-14T12:00:00Z'});
  if (record.kg != 76 || record.id != 1) throw StateError('Registro incorrecto');
  print('Comprobaciones de perfil correctas');
}
