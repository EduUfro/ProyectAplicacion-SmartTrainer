import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../controllers/smartfit_controller.dart';
import '../models/run_record.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../utils/weekly_muscle_load.dart';
import '../widgets/body_visualization.dart';
import '../widgets/running_dialog.dart';
import '../widgets/muscle_group_icon.dart';

class HomeScreen extends StatefulWidget {
  final SmartFitController controller;
  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selected;
  SmartFitController get controller => widget.controller;
  static const _muted = Color(0xFF999999);

  void _select(String? group) => setState(() => _selected = group);

  void _showWeeklyWarning(String group, int series) {
    final label = groups[group] ?? group;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFFFFC107)),
        title: Text('Carga semanal elevada · $label'),
        content: Text(
          'Durante esta semana has trabajado $label con un volumen elevado: '
          '$series series registradas en ejercicios asociados a esta zona. '
          'El umbral orientativo de SmartTrainer es de '
          '$weeklyMuscleSeriesThreshold series por semana.\n\n'
          'Revisa tu planificación y deja tiempo para recuperarte. '
          'La alerta incluye músculos secundarios y no determina '
          'si existe sobreentrenamiento.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final levels = controller.levels;
    final muscleGroups = groups.keys.where((g) => g != 'rest').toList();
    final counts = {for (final g in muscleGroups) g: controller.count(g)};
    final maxCount = counts.values.fold<int>(1, (a, b) => math.max(a, b));
    final values = {
      for (final g in muscleGroups)
        g: levels ? controller.level(counts[g]!) : counts[g]!
    };
    // Weekly colors are relative to the most trained muscle, as in Figma.
    final intensities = {
      for (final g in muscleGroups)
        g: levels ? values[g]! / 10 : counts[g]! / maxCount
    };
    final now = DateTime.now();
    final weeklySeries = weeklyMuscleSeries(
      sessions: controller.recordedSessions,
      catalog: controller.historyCatalog,
      now: now,
    );
    final warningGroups = controller.historyReady
        ? weeklyMuscleWarnings(weeklySeries)
        : const <String>{};
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final sunday = DateTime(monday.year, monday.month, monday.day + 7);
    final weeklyRuns = controller.runs.where((r) {
      final date = DateTime.tryParse(r.date);
      return date != null && !date.isBefore(monday) && date.isBefore(sunday);
    }).toList();
    final selected = _selected;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text.rich(
                    TextSpan(children: [
                      TextSpan(text: 'SMART', style: TextStyle(color: _muted)),
                      TextSpan(text: 'FIT', style: TextStyle(color: orange)),
                    ]),
                    style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(levels ? 'Mis niveles' : 'Esta semana',
                    style: const TextStyle(
                        fontSize: 26,
                        height: 1.1,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text('Hola, ${controller.profile!.name}',
                    style: const TextStyle(color: _muted, fontSize: 13)),
              ])),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => controller.setLevels(!levels),
            style: OutlinedButton.styleFrom(
                foregroundColor: orange,
                side: const BorderSide(color: orange),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            icon: Icon(levels ? Icons.calendar_today_outlined : Icons.bolt,
                size: 16),
            label: Text(levels ? 'Semana' : 'Niveles'),
          ),
        ]),
        const SizedBox(height: 16),
        // Integration is not implemented yet: never display a fake sync success.
        const _SmartwatchCard(),
        const SizedBox(height: 12),
        SizedBox(
            height: 42,
            child: Center(
                child: selected == null
                    ? Text(
                        levels
                            ? 'Selecciona un músculo'
                            : 'Toca un grupo para ver su actividad',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _muted, fontSize: 12))
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                              color: const Color(0xFF1A1A1A),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: orange.withAlpha(70))),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            _MuscleDot(intensity: intensities[selected]!),
                            const SizedBox(width: 5),
                            MuscleGroupIcon(group: selected, size: 18),
                            const SizedBox(width: 6),
                            Text(
                                '${groups[selected]} · ${levels ? 'Nivel ${values[selected]}' : '${values[selected]} ejercicios esta semana'}',
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600)),
                          ]),
                        )))),
        LayoutBuilder(builder: (context, constraints) {
          final bodyWidth = math.min(192.0, constraints.maxWidth * .59);
          return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(
                width: bodyWidth,
                child: BodyVisualization(
                    intensities: intensities,
                    selectedGroup: selected,
                    onSelected: _select,
                    warningGroups: warningGroups,
                    onWarning: (group) =>
                        _showWeeklyWarning(group, weeklySeries[group]!))),
            const SizedBox(width: 8),
            Expanded(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final g in muscleGroups)
                _LegendRow(
                    group: g,
                    label: groups[g]!,
                    value: values[g]!,
                    intensity: intensities[g]!,
                    selected: selected == g,
                    onTap: () => _select(selected == g ? null : g)),
            ])),
          ]);
        }),
        if (warningGroups.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'Toca el signo ! para revisar la carga semanal de esa zona.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFFFC107), fontSize: 12),
            ),
          ),
        if (controller.authSession != null && !controller.historyReady)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              controller.historyBusy
                  ? 'Cargando series para las alertas semanales…'
                  : 'Alertas semanales no disponibles. Actualiza el historial en Entreno.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 11),
            ),
          ),
        if (counts.values.every((v) => v == 0))
          Text(
              levels
                  ? 'Entrena para subir de nivel'
                  : 'Sin entrenamientos esta semana',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 12)),
        const SizedBox(height: 8),
        Text(
            levels
                ? 'Nivel acumulado · escala de 0 a 10'
                : 'Color relativo a los ejercicios registrados esta semana',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: _muted)),
        const SizedBox(height: 16),
        _RunningCard(
            runs: weeklyRuns,
            onAdd: () => showDialog<void>(
                context: context,
                builder: (_) => RunningDialog(onSave: controller.addRun))),
        if (controller.runs.isNotEmpty) ...[
          const SizedBox(height: 8),
          ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('Carreras recientes',
                  style: TextStyle(fontSize: 13)),
              children: [
                for (final r in controller.runs.reversed.take(5))
                  ListTile(
                      dense: true,
                      title: Text(r.date),
                      subtitle: Text(
                          '${_distance(r.distanceM)} · ${_number(r.durationMin)} min'))
              ]),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
            onPressed: () => controller.setTab(1),
            style: FilledButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.black,
                minimumSize: const Size(0, 50)),
            icon: const Icon(Icons.fitness_center),
            label: const Text('Iniciar entrenamiento')),
      ],
    );
  }
}

class _MuscleDot extends StatelessWidget {
  final double intensity;
  const _MuscleDot({required this.intensity});
  @override
  Widget build(BuildContext context) => Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color:
              intensity > 0 ? muscleColor(intensity) : const Color(0xFF505050),
          boxShadow: intensity > 0
              ? [
                  BoxShadow(
                      color: muscleColor(intensity).withAlpha(100),
                      blurRadius: 5)
                ]
              : null));
}

class _LegendRow extends StatelessWidget {
  final String group;
  final String label;
  final int value;
  final double intensity;
  final bool selected;
  final VoidCallback onTap;
  const _LegendRow(
      {required this.group,
      required this.label,
      required this.value,
      required this.intensity,
      required this.selected,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      selected: selected,
      child: Material(
          color: selected ? const Color(0xFF2A180F) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(9),
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 10),
                  child: Row(children: [
                    _MuscleDot(intensity: intensity),
                    const SizedBox(width: 4),
                    MuscleGroupIcon(group: group, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                        child: Text(label,
                            style: TextStyle(
                                fontSize: 12,
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFFAAAAAA),
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w400))),
                    const SizedBox(width: 3),
                    Text('$value',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                                selected ? orange : const Color(0xFFAAAAAA))),
                  ])))));
}

BoxDecoration _cardDecoration() => BoxDecoration(
    color: const Color(0xFF111111),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFF262626)));

class _SmartwatchCard extends StatelessWidget {
  const _SmartwatchCard();
  @override
  Widget build(BuildContext context) => Container(
      decoration: _cardDecoration(),
      padding: const EdgeInsets.all(12),
      child: const Row(children: [
        _TileIcon(icon: Icons.watch_outlined),
        SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Smartwatch', style: TextStyle(fontWeight: FontWeight.w700)),
          Text('Integración pendiente',
              style: TextStyle(color: Color(0xFF999999), fontSize: 12)),
        ])),
        Icon(Icons.link_off, color: Color(0xFF777777), size: 18),
      ]));
}

class _TileIcon extends StatelessWidget {
  final IconData icon;
  const _TileIcon({required this.icon});
  @override
  Widget build(BuildContext context) => Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
          color: const Color(0xFF24170F),
          borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, size: 20, color: orange));
}

String _number(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(1);
String _distance(double meters) => meters >= 1000
    ? '${(meters / 1000).toStringAsFixed(2)} km'
    : '${_number(meters)} m';

class _RunningCard extends StatelessWidget {
  final List<RunRecord> runs;
  final VoidCallback onAdd;
  const _RunningCard({required this.runs, required this.onAdd});
  @override
  Widget build(BuildContext context) {
    final distance = runs.fold<double>(0, (a, r) => a + r.distanceM);
    final minutes = runs.fold<double>(0, (a, r) => a + r.durationMin);
    final speed = minutes > 0 ? distance / 1000 / (minutes / 60) : 0.0;
    return Container(
        decoration: _cardDecoration(),
        child: Column(children: [
          Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                const _TileIcon(icon: Icons.directions_run),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('Carrera',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                          'Esta semana · ${runs.length} ${runs.length == 1 ? 'sesión' : 'sesiones'}',
                          style: const TextStyle(
                              color: Color(0xFF999999), fontSize: 11)),
                    ])),
                TextButton(
                    onPressed: onAdd,
                    style: TextButton.styleFrom(foregroundColor: orange),
                    child: const Text('+ Registrar')),
              ])),
          const Divider(height: 1, color: Color(0xFF262626)),
          Row(children: [
            _Stat(label: 'DISTANCIA', value: _distance(distance)),
            _Stat(label: 'TIEMPO', value: '${_number(minutes)} min'),
            _Stat(
                label: 'VEL. MEDIA',
                value: minutes > 0 ? '${speed.toStringAsFixed(1)} km/h' : '—'),
          ]),
          if (runs.isNotEmpty) ...[
            const Divider(height: 1, color: Color(0xFF262626)),
            for (final r in runs.reversed.take(3))
              Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(children: [
                    const Icon(Icons.circle, size: 6, color: orange),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(r.date,
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF999999)))),
                    Text(
                        '${_distance(r.distanceM)} · ${_number(r.durationMin)} min',
                        style: const TextStyle(fontSize: 11)),
                  ])),
            const SizedBox(height: 6),
          ],
        ]));
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Expanded(
      child: Padding(
          padding: const EdgeInsets.all(9),
          child: Column(children: [
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800))),
            const SizedBox(height: 4),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF999999)))),
          ])));
}
