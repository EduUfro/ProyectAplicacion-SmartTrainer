import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../models/exercise_series.dart';

class TrainingSetsEditor extends StatefulWidget {
  final Exercise exercise;
  final List<ExerciseSeries> previous;
  final bool editing;
  const TrainingSetsEditor(
      {super.key,
      required this.exercise,
      this.previous = const [],
      this.editing = false});
  @override
  State<TrainingSetsEditor> createState() => _TrainingSetsEditorState();
}

class _Row {
  String reps, kg;
  _Row([this.reps = '', this.kg = '']);
}

class _TrainingSetsEditorState extends State<TrainingSetsEditor> {
  final _form = GlobalKey<FormState>();
  late final List<_Row> _rows;

  @override
  void initState() {
    super.initState();
    _rows = [for (final s in widget.previous) _Row('${s.reps}', '${s.kg}')];
    if (_rows.isEmpty) _rows.add(_Row());
  }

  double? _weight(String? v) =>
      double.tryParse((v ?? '').trim().replaceAll(',', '.'));
  String? _validateReps(String? v) {
    final n = int.tryParse((v ?? '').trim());
    return n == null || n < 1 || n > 1000 ? '1–1000' : null;
  }

  String? _validateWeight(String? v) {
    final n = _weight(v);
    return n == null ||
            !n.isFinite ||
            n < 0 ||
            n > 999.99 ||
            (n * 100 - (n * 100).round()).abs() > 0.000001
        ? '0–999,99 kg'
        : null;
  }

  void _save() {
    if (!(_form.currentState?.validate() ?? false) ||
        _rows.any((r) =>
            _validateReps(r.reps) != null || _validateWeight(r.kg) != null)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Completa repeticiones y peso de todas las series.')));
      return;
    }
    final series = [
      for (final row in _rows)
        ExerciseSeries(int.parse(row.reps.trim()), _weight(row.kg)!)
    ];
    if (validExerciseSeries(series)) Navigator.pop(context, series);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
          child: FractionallySizedBox(
        heightFactor: .92,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
                child: Form(
                    key: _form,
                    child: ListView(children: [
                      Text(
                          widget.editing
                              ? 'Editar ejercicio'
                              : 'Registrar ejercicio',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(widget.exercise.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      const Text(
                          'Ingresa los valores reales de cada serie. Usa 0 kg si no utilizaste peso adicional.'),
                      const SizedBox(height: 12),
                      for (var i = 0; i < _rows.length; i++)
                        Padding(
                            key: ObjectKey(_rows[i]),
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(children: [
                              Text('${i + 1}'),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: TextFormField(
                                      initialValue: _rows[i].reps,
                                      decoration: const InputDecoration(
                                          labelText: 'Reps'),
                                      keyboardType: TextInputType.number,
                                      validator: _validateReps,
                                      onChanged: (v) => _rows[i].reps = v)),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: TextFormField(
                                      initialValue: _rows[i].kg,
                                      decoration: const InputDecoration(
                                          labelText: 'kg'),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      validator: _validateWeight,
                                      onChanged: (v) => _rows[i].kg = v)),
                              IconButton(
                                  tooltip: 'Quitar serie',
                                  onPressed: _rows.length <= 1
                                      ? null
                                      : () => setState(() => _rows.removeAt(i)),
                                  icon:
                                      const Icon(Icons.remove_circle_outline)),
                            ])),
                      TextButton.icon(
                          onPressed: _rows.length >= 20
                              ? null
                              : () => setState(() => _rows.add(_Row())),
                          icon: const Icon(Icons.add),
                          label: const Text('Añadir serie')),
                    ]))),
            FilledButton(
                onPressed: _save,
                child: Text(
                    widget.editing ? 'Guardar cambios' : 'Guardar ejercicio')),
          ]),
        ),
      ));
}
