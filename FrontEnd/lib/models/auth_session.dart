import 'user_profile.dart';

class AuthSession {
  final String token;
  final DateTime expiresAt;
  const AuthSession(this.token, this.expiresAt);
  bool get expired => !DateTime.now().isBefore(expiresAt);
  Map<String, dynamic> toJson() => {
        'token': token,
        'expiresAt': expiresAt.toUtc().toIso8601String(),
      };
  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
      json['token'] as String, DateTime.parse(json['expiresAt'] as String));
}

class RemoteProfile {
  final int id;
  final String name, email;
  final double weight, height, initialWeight;
  final int? age;
  final String? sex;
  const RemoteProfile(this.id, this.name, this.email, this.weight, this.height,
      {required this.initialWeight, this.age, this.sex});
  factory RemoteProfile.fromJson(Map<String, dynamic> json) => RemoteProfile(
      json['id'] as int,
      json['nombre'] as String,
      json['email'] as String,
      ((json['pesoActual'] ?? json['pesoInicial']) as num).toDouble(),
      (json['altura'] as num).toDouble(),
      initialWeight: (json['pesoInicial'] as num).toDouble(),
      age: json['edad'] as int?,
      sex: json['sexo'] as String?);
  UserProfile toLocal(UserProfile? physical) => UserProfile(
      name: name,
      email: email,
      weight: weight,
      height: height,
      age: age?.toDouble() ?? physical?.age ?? 0,
      sex: sex ?? physical?.sex ?? 'unknown');
}

class WeightRecord {
  final int id;
  final double kg;
  final DateTime recordedAt;
  const WeightRecord(this.id, this.kg, this.recordedAt);
  factory WeightRecord.fromJson(Map<String, dynamic> json) {
    final kg = (json['pesoKg'] as num).toDouble();
    if (!kg.isFinite || kg <= 0) throw const FormatException('Peso inválido');
    return WeightRecord(json['id'] as int, kg,
        DateTime.parse(json['registradoEn'] as String).toLocal());
  }
}
