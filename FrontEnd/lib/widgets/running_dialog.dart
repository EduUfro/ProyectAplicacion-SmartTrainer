import 'package:flutter/material.dart';
import '../models/run_record.dart';
import '../utils/constants.dart';
import 'ui_helpers.dart';

class RunningDialog extends StatefulWidget {
  final ValueChanged<RunRecord> onSave;
  const RunningDialog({super.key, required this.onSave});

  @override
  State<RunningDialog> createState() => _RunningDialogState();
}

class _RunningDialogState extends State<RunningDialog> {
  final d = TextEditingController(), m = TextEditingController();

  @override
  void dispose() {
    d.dispose();
    m.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Registrar carrera'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          field(d, 'Distancia (m)', numeric: true),
          field(m, 'Duración (min)', numeric: true),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () {
                final dist = double.tryParse(d.text),
                    min = double.tryParse(m.text);
                if (dist == null ||
                    min == null ||
                    !dist.isFinite ||
                    !min.isFinite ||
                    dist <= 0 ||
                    min <= 0) {
                  return;
                }
                widget.onSave(RunRecord(
                    date: dateKey(DateTime.now()),
                    distanceM: dist,
                    durationMin: min));
                Navigator.pop(context);
              },
              child: const Text('Guardar')),
        ],
      );
}
