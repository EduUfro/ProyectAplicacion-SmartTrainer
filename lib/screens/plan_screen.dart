import 'package:flutter/material.dart';
import '../controllers/smartfit_controller.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../widgets/muscle_group_icon.dart';

const _muted = Color(0xFF999999);
const _surface = Color(0xFF111111);
const _border = Color(0xFF252525);
const _shortDays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
const _shortGroups = {
  'chest': 'Pecho',
  'back': 'Esp.',
  'shoulders': 'Hom.',
  'arms': 'Braz.',
  'core': 'Core',
  'legs': 'Pier.',
  'cardio': 'Card.',
  'rest': 'Des.',
};

class _Preset {
  final String name, tag, description;
  final Color color;
  final List<String> plan;
  const _Preset(this.name, this.tag, this.description, this.color, this.plan);
}

// Distribuciones semanales del prototipo original de Figma Make.
const _presets = [
  _Preset(
      'Volumen',
      'HIPERTROFIA',
      'División clásica por grupos musculares, orientada al crecimiento muscular.',
      orange,
      ['chest', 'back', 'legs', 'shoulders', 'arms', 'core', 'rest']),
  _Preset(
      'Fuerza',
      'POWERLIFTING',
      'Enfoque en movimientos compuestos y desarrollo de la fuerza.',
      Color(0xFFEF4444),
      ['chest', 'legs', 'rest', 'back', 'legs', 'shoulders', 'rest']),
  _Preset(
      'Cardio',
      'RESISTENCIA',
      'Combina sesiones de cardio con trabajo muscular para priorizar la resistencia.',
      Color(0xFF22C55E),
      ['cardio', 'legs', 'cardio', 'core', 'cardio', 'back', 'rest']),
];

bool _samePlan(List<String> a, List<String> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

BoxDecoration _panel({Color color = _surface, Color border = _border}) =>
    BoxDecoration(
        color: color,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(16));

class PlanScreen extends StatefulWidget {
  final SmartFitController controller;
  const PlanScreen({super.key, required this.controller});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  SmartFitController get controller => widget.controller;
  List<String>? _draft;
  int _selectedDay = DateTime.now().weekday - 1;
  bool _saving = false;
  bool get _editing => _draft != null;

  void _startEditing() {
    setState(() {
      _draft = List<String>.of(controller.plan);
      _selectedDay = DateTime.now().weekday - 1;
    });
  }

  Future<void> _save(List<String> plan) async {
    if (_saving || controller.planBusy) {
      return;
    }
    setState(() => _saving = true);
    final saved = await controller.setPlan(List<String>.of(plan));
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      if (saved) {
        _draft = null;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(saved
            ? (controller.planError ??
                (controller.authSession == null
                    ? 'Plan semanal guardado.'
                    : 'Plan semanal guardado en PostgreSQL.'))
            : (controller.planError ??
                'No se pudo confirmar el guardado. Inténtalo de nuevo.'))));
  }

  Future<void> _applyPreset(_Preset preset) async {
    if (_saving || _editing || controller.planBusy) {
      return;
    }
    final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              backgroundColor: _surface,
              title: Text('¿Aplicar plan ${preset.name}?'),
              content: const Text(
                  'Se reemplazará la distribución semanal. Los entrenamientos registrados, los ejercicios extra por fecha y tus objetivos se conservarán.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Cancelar')),
                FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    style: FilledButton.styleFrom(
                        backgroundColor: orange, foregroundColor: Colors.black),
                    child: const Text('Aplicar plan')),
              ],
            ));
    if (!mounted || ok != true) {
      return;
    }
    await _save(preset.plan);
  }

  Future<void> _openDay(int index) async {
    final focus = controller.plan[index];
    final exercises = controller.trainingExercises(index);
    final completed =
        (controller.logs[controller.dateForDay(index)] ?? const <String>[])
            .toSet();
    final goToTraining = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _surface,
      builder: (sheetContext) => SafeArea(
          top: false,
          child: FractionallySizedBox(
            heightFactor: .72,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      MuscleGroupIcon(group: focus, size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(days[index].toUpperCase(),
                                style: const TextStyle(
                                    color: orange,
                                    fontSize: 11,
                                    letterSpacing: 1)),
                            Text(groups[focus] ?? focus,
                                style: const TextStyle(
                                    fontSize: 23, fontWeight: FontWeight.w800)),
                          ])),
                      IconButton(
                          tooltip: 'Cerrar',
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close)),
                    ]),
                    const SizedBox(height: 12),
                    const Text('Ejercicios de la jornada',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 5),
                    const Text(
                        'Vista de Entreno para esta fecha, incluidos los ejercicios extra y los ya registrados.',
                        style: TextStyle(color: _muted, fontSize: 12)),
                    const SizedBox(height: 10),
                    Expanded(
                        child: exercises.isEmpty
                            ? Center(
                                child: Text(
                                    focus == 'rest'
                                        ? 'Día de descanso'
                                        : 'Sin ejercicios para esta jornada.',
                                    style: const TextStyle(color: _muted)))
                            : ListView.separated(
                                itemCount: exercises.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 7),
                                itemBuilder: (context, i) {
                                  final e = exercises[i];
                                  final goal = controller.goals[e.id];
                                  return Container(
                                      decoration: _panel(
                                          color: const Color(0xFF171717)),
                                      child: ListTile(
                                        leading: MuscleGroupIcon(
                                            group: e.muscleGroup, size: 24),
                                        title: Text(e.name,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600)),
                                        subtitle: Text(
                                            '${groups[e.muscleGroup] ?? e.muscleGroup} · ${goal?.sets ?? e.sets} series · ${goal?.reps ?? e.reps}',
                                            style: const TextStyle(
                                                color: _muted, fontSize: 12)),
                                        trailing: completed.contains(e.id)
                                            ? const Icon(Icons.check_circle,
                                                color: orange, size: 19)
                                            : null,
                                      ));
                                },
                              )),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                        onPressed: () => Navigator.pop(sheetContext, true),
                        style: FilledButton.styleFrom(
                            backgroundColor: orange,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14)),
                        icon: const Icon(Icons.fitness_center, size: 19),
                        label: const Text('Ir a Entreno')),
                  ]),
            ),
          )),
    );
    if (!mounted || goToTraining != true) {
      return;
    }
    controller.setDay(index);
    controller.setTab(1);
  }

  @override
  Widget build(BuildContext context) {
    final plan = _draft ?? controller.plan;
    final today = DateTime.now().weekday - 1;
    final activeName = _presets
        .where((p) => _samePlan(p.plan, controller.plan))
        .map((p) => p.name)
        .toList();
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            const Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('RUTINA',
                      style: TextStyle(
                          color: _muted, fontSize: 11, letterSpacing: 1.4)),
                  SizedBox(height: 3),
                  Text('Plan de Entreno',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                ])),
            if (!_editing)
              OutlinedButton.icon(
                  onPressed:
                      (_saving || controller.planBusy) ? null : _startEditing,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: _border),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 9)),
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text('Editar')),
          ]),
          if (controller.authSession != null) ...[
            const SizedBox(height: 12),
            Container(
              decoration: _panel(),
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        controller.planBusy
                            ? 'Sincronizando...'
                            : controller.planStatus == 'remote'
                                ? 'Plan sincronizado con PostgreSQL'
                                : controller.planStatus == 'new'
                                    ? 'Plan local: aún no guardado en el servidor'
                                    : 'Copia local: sincronización pendiente',
                        style: TextStyle(
                            color: controller.planStatus == 'remote'
                                ? const Color(0xFF22C55E)
                                : orange)),
                    if (controller.planError != null)
                      Text(controller.planError!,
                          style: const TextStyle(color: _muted, fontSize: 12)),
                    Wrap(spacing: 8, children: [
                      TextButton.icon(
                          onPressed: (_editing ||
                                  _saving ||
                                  controller.planBusy)
                              ? null
                              : () async {
                                  final ok = await controller.refreshPlan();
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                      content: Text(ok
                                          ? (controller.planError ??
                                              'Consulta del plan completada.')
                                          : (controller.planError ??
                                              'No se pudo consultar el plan.'))));
                                },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Actualizar desde servidor')),
                      if (controller.planStatus == 'new')
                        TextButton(
                            onPressed:
                                (_editing || _saving || controller.planBusy)
                                    ? null
                                    : () => _save(controller.plan),
                            child: const Text('Guardar plan actual')),
                    ]),
                    if (_editing && controller.planStatus == 'pending')
                      const Text(
                          'Cancela la edición y actualiza desde el servidor antes de guardar.',
                          style: TextStyle(color: _muted, fontSize: 12)),
                  ]),
            ),
          ],
          const SizedBox(height: 16),
          Container(
              decoration: _panel(),
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DISTRIBUCIÓN SEMANAL',
                        style: TextStyle(
                            color: _muted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: .8)),
                    const SizedBox(height: 4),
                    Text(
                        _editing
                            ? 'Toca un día para cambiar su enfoque'
                            : 'Toca un día para ver sus ejercicios',
                        style: const TextStyle(color: _muted, fontSize: 12)),
                    const SizedBox(height: 12),
                    _WeekGrid(
                        plan: plan,
                        selectedDay: _editing ? _selectedDay : null,
                        today: today,
                        enabled: !_saving,
                        onTap: (index) {
                          if (_editing) {
                            setState(() => _selectedDay = index);
                          } else {
                            _openDay(index);
                          }
                        }),
                    if (_editing) ...[
                      const SizedBox(height: 16),
                      const Divider(color: _border),
                      const SizedBox(height: 8),
                      Text(
                          '${days[_selectedDay]} · ${groups[plan[_selectedDay]]}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 7),
                      Wrap(spacing: 6, runSpacing: 5, children: [
                        for (final group in groups.entries)
                          ChoiceChip(
                            label:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              MuscleGroupIcon(group: group.key, size: 18),
                              const SizedBox(width: 5),
                              Text(group.value,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: plan[_selectedDay] == group.key
                                          ? orange
                                          : Colors.white70)),
                            ]),
                            selected: plan[_selectedDay] == group.key,
                            selectedColor: orange.withAlpha(30),
                            side: BorderSide(
                                color: plan[_selectedDay] == group.key
                                    ? orange
                                    : _border),
                            showCheckmark: false,
                            onSelected: _saving
                                ? null
                                : (selected) {
                                    if (selected) {
                                      setState(() =>
                                          _draft![_selectedDay] = group.key);
                                    }
                                  },
                          ),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: OutlinedButton(
                                onPressed: _saving
                                    ? null
                                    : () => setState(() => _draft = null),
                                style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white70,
                                    side: const BorderSide(color: _border)),
                                child: const Text('Cancelar'))),
                        const SizedBox(width: 8),
                        Expanded(
                            child: FilledButton(
                                onPressed:
                                    _saving ? null : () => _save(_draft!),
                                style: FilledButton.styleFrom(
                                    backgroundColor: orange,
                                    foregroundColor: Colors.black),
                                child:
                                    Text(_saving ? 'Guardando…' : 'Guardar'))),
                      ]),
                      const SizedBox(height: 5),
                      const Text(
                          'Guarda los cambios antes de salir de esta pestaña.',
                          style: TextStyle(color: _muted, fontSize: 11)),
                    ] else ...[
                      const SizedBox(height: 12),
                      Row(children: [
                        const Icon(Icons.calendar_today_outlined,
                            color: orange, size: 15),
                        const SizedBox(width: 7),
                        Expanded(
                            child: Text(
                                'Plan activo: ${activeName.isEmpty ? 'Personalizado' : activeName.first}',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12))),
                      ]),
                    ],
                  ])),
          const SizedBox(height: 20),
          const Text('PLANES PREDETERMINADOS',
              style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
          const SizedBox(height: 10),
          if (_editing)
            const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                    'Guarda o cancela la edición para aplicar otro plan.',
                    style: TextStyle(color: _muted, fontSize: 12))),
          for (final preset in _presets)
            Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _PresetCard(
                    preset: preset,
                    active: _samePlan(preset.plan, controller.plan),
                    onApply: _saving || _editing
                        ? null
                        : () => _applyPreset(preset))),
          const Text(
              'Los planes definen el grupo muscular de cada día. Las series, repeticiones y pesos se mantienen según tus objetivos de ejercicio.',
              style: TextStyle(color: _muted, fontSize: 11)),
        ]);
  }
}

class _WeekGrid extends StatelessWidget {
  final List<String> plan;
  final int? selectedDay, today;
  final bool enabled, compact;
  final void Function(int)? onTap;
  const _WeekGrid(
      {required this.plan,
      this.selectedDay,
      this.today,
      this.enabled = true,
      this.compact = false,
      this.onTap});

  @override
  Widget build(BuildContext context) => Row(children: [
        for (var i = 0; i < 7; i++)
          Expanded(
              child: Padding(
            padding: EdgeInsets.only(right: i == 6 ? 0 : 4),
            child: Tooltip(
                message: '${days[i]} · ${groups[plan[i]]}',
                child: Semantics(
                  button: onTap != null,
                  selected: selectedDay == i,
                  label: '${days[i]}, ${groups[plan[i]]}',
                  child: Material(
                    color: selectedDay == i
                        ? orange.withAlpha(25)
                        : const Color(0xFF0D0D0D),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: !enabled || onTap == null ? null : () => onTap!(i),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            vertical: compact ? 6 : 9, horizontal: 1),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: selectedDay == i
                                    ? orange
                                    : today == i
                                        ? orange.withAlpha(100)
                                        : _border)),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(_shortDays[i],
                              style: TextStyle(
                                  color: selectedDay == i || today == i
                                      ? orange
                                      : _muted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 5),
                          MuscleGroupIcon(
                              group: plan[i], size: compact ? 18 : 22),
                          if (!compact) ...[
                            const SizedBox(height: 4),
                            FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(_shortGroups[plan[i]] ?? '',
                                    maxLines: 1,
                                    style: const TextStyle(
                                        color: _muted, fontSize: 9))),
                          ],
                        ]),
                      ),
                    ),
                  ),
                )),
          )),
      ]);
}

class _PresetCard extends StatelessWidget {
  final _Preset preset;
  final bool active;
  final VoidCallback? onApply;
  const _PresetCard(
      {required this.preset, required this.active, required this.onApply});

  @override
  Widget build(BuildContext context) => Container(
        decoration: _panel(border: preset.color.withAlpha(active ? 140 : 45)),
        clipBehavior: Clip.antiAlias,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
              height: 3,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [preset.color, preset.color.withAlpha(75)]))),
          Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(preset.name,
                              style: const TextStyle(
                                  fontSize: 19, fontWeight: FontWeight.w800)),
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                  color: preset.color.withAlpha(28),
                                  borderRadius: BorderRadius.circular(20)),
                              child: Text(preset.tag,
                                  style: TextStyle(
                                      color: preset.color,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: .5))),
                          if (active)
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.check_circle,
                                  color: preset.color, size: 14),
                              const SizedBox(width: 4),
                              Text('Activo',
                                  style: TextStyle(
                                      color: preset.color,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600)),
                            ]),
                        ]),
                    const SizedBox(height: 8),
                    Text(preset.description,
                        style: const TextStyle(
                            color: _muted, fontSize: 12, height: 1.4)),
                    const SizedBox(height: 12),
                    _WeekGrid(plan: preset.plan, compact: true),
                    const SizedBox(height: 12),
                    FilledButton(
                        onPressed: onApply,
                        style: FilledButton.styleFrom(
                            backgroundColor: preset.color.withAlpha(25),
                            foregroundColor: preset.color,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        child: Text('Aplicar plan ${preset.name}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700))),
                  ])),
        ]),
      );
}
