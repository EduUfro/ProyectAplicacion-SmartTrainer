const groups = {
  'chest': 'Pecho',
  'back': 'Espalda',
  'shoulders': 'Hombros',
  'arms': 'Brazos',
  'core': 'Core',
  'legs': 'Piernas',
  'cardio': 'Cardio',
  'rest': 'Descanso',
};

const days = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

const defaultPlan = [
  'chest',
  'back',
  'legs',
  'shoulders',
  'arms',
  'core',
  'rest',
];

const difficulties = {
  'beginner': 'Principiante',
  'intermediate': 'Intermedio',
  'advanced': 'Avanzado',
};

String dateKey(DateTime d) {
  return d.toIso8601String().substring(0, 10);
}
