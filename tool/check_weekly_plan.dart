import '../lib/models/weekly_plan.dart';
import '../lib/utils/constants.dart';
void main() {
  if (!validWeeklyPlan(defaultPlan)) throw StateError('Plan por defecto inválido');
  if (parseWeeklyPlan({'dias': null}) != null) throw StateError('Plan ausente inválido');
  if (parseWeeklyPlan({'dias': defaultPlan})!.join(',') != defaultPlan.join(',')) throw StateError('Orden incorrecto');
  for (final invalid in [{'dias': ['rest']}, {'dias': List.filled(7, 'x')}, {'dias': List.filled(7, null)}, <String,dynamic>{}]) {
    try { parseWeeklyPlan(invalid); } on FormatException { continue; }
    throw StateError('Se aceptó un plan inválido');
  }
  print('Comprobaciones de planificación correctas');
}
