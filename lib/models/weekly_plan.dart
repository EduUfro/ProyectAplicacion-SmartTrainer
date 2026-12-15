import '../utils/constants.dart';

bool validWeeklyPlan(List<String> plan) =>
    plan.length == days.length && plan.every(groups.containsKey);

List<String>? parseWeeklyPlan(dynamic json) {
  if (json is! Map || !json.containsKey('dias')) {
    throw const FormatException('Respuesta de plan inválida');
  }
  final raw = json['dias'];
  if (raw == null) return null;
  if (raw is! List || raw.any((v) => v is! String)) {
    throw const FormatException('Grupos de plan inválidos');
  }
  final plan = List<String>.from(raw);
  if (!validWeeklyPlan(plan)) throw const FormatException('Plan inválido');
  return plan;
}
