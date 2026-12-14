import 'user_profile.dart';

class AuthSession {
  final String token;
  final DateTime expiresAt;
  const AuthSession(this.token, this.expiresAt);
  bool get expired => !DateTime.now().isBefore(expiresAt);
  Map<String, dynamic> toJson() => {
    'token': token, 'expiresAt': expiresAt.toUtc().toIso8601String(),
  };
  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    json['token'] as String, DateTime.parse(json['expiresAt'] as String));
}

class RemoteProfile {
  final int id;
  final String name, email;
  final double weight, height;
  const RemoteProfile(this.id, this.name, this.email, this.weight, this.height);
  factory RemoteProfile.fromJson(Map<String, dynamic> json) => RemoteProfile(
    json['id'] as int, json['nombre'] as String, json['email'] as String,
    (json['pesoInicial'] as num).toDouble(), (json['altura'] as num).toDouble());
  UserProfile toLocal(UserProfile? physical) => UserProfile(
    name: name, email: email, weight: weight, height: height,
    age: physical?.age ?? 0, sex: physical?.sex ?? 'unknown');
}
