import '../lib/models/training_session.dart';
void main() {
  final session = TrainingSession('2026-12-14',[const TrainingSet(1,1,10,20.5),const TrainingSet(1,2,8,22)]);
  if (!validTrainingDate(session.date)||!validTrainingSets(session.sets)) throw StateError('Jornada válida rechazada');
  if(validTrainingDate('2026-02-30')||validTrainingSets([const TrainingSet(1,2,10,0)])) throw StateError('Validación incorrecta');
  final restored=TrainingSession.fromJson(session.toJson());
  final merged=mergeTrainingLogs({'2026-12-13':['db:2'],'2026-12-14':['old','db:3']},[restored]);
  if(!merged['2026-12-14']!.contains('db:1')||merged['2026-12-14']!.contains('db:3')||!merged['2026-12-14']!.contains('old')||!merged['2026-12-13']!.contains('db:2')) throw StateError('Fallo de fusión');
  print('Comprobaciones de historial correctas');
}
