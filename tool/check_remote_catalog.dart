import '../lib/models/exercise.dart';

void check(bool ok, String name) { if (!ok) throw StateError(name); }
void main() {
  final remote = Exercise.fromRemoteJson({'id': 1, 'nombre': 'Press de banca',
    'descripcion': 'Ejemplo', 'dificultad': 'Intermedio',
    'nombreArchivoGif': 'press.mp4', 'etiquetas': ['Pecho','Tríceps','Hombros']});
  check(remote.id == 'db:1' && remote.remoteId == 1, 'ID remoto');
  check(remote.matchesGroup('chest') && remote.matchesGroup('arms') && remote.matchesGroup('shoulders'), 'Grupos múltiples');
  check(remote.difficulty == 'intermediate' && !remote.equipmentKnown && remote.canSetWeight, 'Campos remotos');
  check(normalizeExerciseText('TRÍCEPS') == 'triceps', 'Acentos');
  final legacy = Exercise.fromJson({'id':'bench-press','name':'Press','muscleGroup':'chest','difficulty':'intermediate','description':'','sets':'4','reps':'8','equipment':true});
  check(legacy.id != remote.id && legacy.matchesGroup('chest') && legacy.equipmentKnown, 'Compatibilidad local');
  print('Comprobaciones del modelo correctas');
}
