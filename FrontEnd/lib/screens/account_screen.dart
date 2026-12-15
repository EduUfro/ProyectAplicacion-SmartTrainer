import 'package:flutter/material.dart';
import '../controllers/smartfit_controller.dart';
import '../models/user_profile.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../utils/training_stats.dart';
import '../utils/workout_history.dart';
import '../widgets/exercise_indicators.dart';
import '../widgets/workout_calendar.dart';
import '../widgets/profile_sync_panel.dart';

const _muted = Color(0xFFAAAAAA);
BoxDecoration _panel({Color border = const Color(0xFF252525)}) => BoxDecoration(
    color: const Color(0xFF111111),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: border));
String _number(double value) =>
    value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);

class AccountScreen extends StatefulWidget {
  final SmartFitController controller;
  final Future<void> Function() onSignOut;
  final bool remote;
  const AccountScreen(
      {super.key,
      required this.controller,
      required this.onSignOut,
      required this.remote});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late DateTime _month, _selected;
  bool _signingOut = false;
  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month, now.day);
    _month = DateTime(now.year, now.month);
  }

  void _changeMonth(DateTime month) {
    setState(() {
      _month = month;
      final now = DateTime.now();
      _selected = month.year == now.year && month.month == now.month
          ? DateTime(now.year, now.month, now.day)
          : month;
    });
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const Text('¿Cerrar sesión?'),
              content: const Text(
                  'Tu historial y planificación locales se conservarán en este dispositivo.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancelar')),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Cerrar sesión',
                        style: TextStyle(color: Color(0xFFEF4444)))),
              ],
            ));
    if (ok == true && mounted) {
      setState(() => _signingOut = true);
      try {
        await widget.onSignOut();
      } catch (_) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text(
                  'No se pudo cerrar la sesión de forma segura. Inténtalo otra vez.')));
      } finally {
        if (mounted) setState(() => _signingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final profile = controller.profile;
    if (profile == null) {
      return const SizedBox.shrink();
    }
    final history = WorkoutHistory(
        logs: controller.logs,
        runs: controller.runs,
        exercises: controller.historyCatalog);
    final total = history.totalStats;
    return ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          const Text.rich(
              TextSpan(children: [
                TextSpan(text: 'SMART', style: TextStyle(color: _muted)),
                TextSpan(text: 'FIT', style: TextStyle(color: orange)),
              ]),
              style: TextStyle(
                  fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Mi Cuenta',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _ProfileCard(profile: profile, remote: widget.remote),
          if (widget.remote && controller.authSession != null) ...[
            const SizedBox(height: 12),
            ProfileSyncPanel(controller: controller),
          ],
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: _StatCard(
                    label: 'Calorías estimadas',
                    value: '${total.calories}',
                    subtitle: 'kcal · ejercicios',
                    color: orange)),
            const SizedBox(width: 10),
            Expanded(
                child: _StatCard(
                    label: 'Sesiones',
                    value: '${history.sessions}',
                    subtitle: 'días entrenados',
                    color: Colors.white)),
          ]),
          const SizedBox(height: 6),
          const Text(
              'Estimación según el catálogo; no incluye carreras registradas por separado.',
              style: TextStyle(color: _muted, fontSize: 11)),
          const SizedBox(height: 20),
          Row(children: [
            const Expanded(
                child: Text('Calendario de entrenamientos',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
            TextButton(
                onPressed: () => _changeMonth(
                    DateTime(DateTime.now().year, DateTime.now().month)),
                child: const Text('Hoy')),
          ]),
          const SizedBox(height: 6),
          WorkoutCalendar(
              month: _month,
              selected: _selected,
              history: history,
              onMonthChanged: _changeMonth,
              onDateSelected: (date) => setState(() => _selected = date)),
          const SizedBox(height: 16),
          _DayHistory(date: _selected, history: history),
          const SizedBox(height: 24),
          OutlinedButton.icon(
              onPressed: _signingOut ? null : _signOut,
              icon: const Icon(Icons.logout),
              style: OutlinedButton.styleFrom(
                  foregroundColor: _muted,
                  side: const BorderSide(color: Color(0xFF333333)),
                  minimumSize: const Size.fromHeight(48)),
              label: const Text('Cerrar sesión')),
        ]);
  }
}

class _ProfileCard extends StatelessWidget {
  final UserProfile profile;
  final bool remote;
  const _ProfileCard({required this.profile, required this.remote});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: _panel(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          CircleAvatar(
              radius: 27,
              backgroundColor: orange.withAlpha(28),
              child: Text(
                  profile.sex == 'female'
                      ? '👩'
                      : profile.sex == 'male'
                          ? '👨'
                          : '🧑',
                  style: const TextStyle(fontSize: 24))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(profile.name,
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800)),
                Text(
                    profile.email.trim().isEmpty
                        ? 'Sin correo asociado'
                        : profile.email,
                    style: const TextStyle(color: _muted, fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                    '${remote ? 'Cuenta verificada' : 'Perfil local'} · ${profile.sex == 'female' ? 'Femenino' : profile.sex == 'male' ? 'Masculino' : profile.sex == 'other' ? 'Otro' : 'Sexo no registrado'}',
                    style: const TextStyle(color: _muted, fontSize: 11)),
              ])),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: _ProfileMetric(
                  label: remote ? 'Peso actual' : 'Peso',
                  value: '${_number(profile.weight)} kg')),
          const SizedBox(width: 6),
          Expanded(
              child: _ProfileMetric(
                  label: 'Altura', value: '${_number(profile.height)} cm')),
          const SizedBox(width: 6),
          Expanded(
              child: _ProfileMetric(
                  label: 'Edad',
                  value: profile.age > 0
                      ? '${_number(profile.age)} años'
                      : 'Sin datos')),
        ]),
      ]));
}

class _ProfileMetric extends StatelessWidget {
  final String label, value;
  const _ProfileMetric({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      decoration: BoxDecoration(
          color: const Color(0xFF0D0D0D),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF252525))),
      child: Column(children: [
        Text(label.toUpperCase(),
            style: const TextStyle(color: _muted, fontSize: 10)),
        const SizedBox(height: 4),
        FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 15))),
      ]));
}

class _StatCard extends StatelessWidget {
  final String label, value, subtitle;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.subtitle,
      required this.color});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(13),
      decoration: _panel(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
        const SizedBox(height: 4),
        FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: TextStyle(
                    color: color, fontSize: 25, fontWeight: FontWeight.w800))),
        Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11)),
      ]));
}

class _DayHistory extends StatelessWidget {
  final DateTime date;
  final WorkoutHistory history;
  const _DayHistory({required this.date, required this.history});
  @override
  Widget build(BuildContext context) {
    final key = dateKey(date);
    final ids = history.exerciseIds(key);
    final runs = history.runsOn(key);
    final stats = history.statsOn(key);
    return Container(
        padding: const EdgeInsets.all(14),
        decoration: _panel(border: orange.withAlpha(70)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(historyDateLabel(date),
              style: const TextStyle(
                  color: orange, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('${ids.length} ejercicios realizados',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          if (ids.isEmpty && runs.isEmpty) ...[
            const SizedBox(height: 14),
            const Icon(Icons.event_available, size: 32, color: _muted),
            const SizedBox(height: 8),
            const Text('No hay actividades registradas para este día.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _muted, fontSize: 13)),
          ],
          if (ids.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text('~${stats.minutes} min · ~${stats.calories} kcal (estimación)',
                style: const TextStyle(color: _muted, fontSize: 12)),
            const SizedBox(height: 12),
            for (final id in ids) ...[
              _HistoryExercise(id: id, history: history),
              const SizedBox(height: 7),
            ],
            const Text(
                'Series, repeticiones y calorías de referencia del catálogo. No son mediciones históricas.',
                style: TextStyle(color: _muted, fontSize: 11)),
          ],
          if (runs.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Carreras registradas (${runs.length})',
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: WorkoutCalendar.runColor)),
            for (final run in runs)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(children: [
                    const Icon(Icons.directions_run,
                        color: WorkoutCalendar.runColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(
                            '${_number(run.distanceM / 1000)} km · ${_number(run.durationMin)} min')),
                  ])),
          ],
        ]));
  }
}

class _HistoryExercise extends StatelessWidget {
  final String id;
  final WorkoutHistory history;
  const _HistoryExercise({required this.id, required this.history});
  @override
  Widget build(BuildContext context) {
    final exercise = history.exercise(id);
    if (exercise == null) {
      return Text('Ejercicio registrado ($id) · no disponible en catálogo',
          style: const TextStyle(color: _muted));
    }
    final stats = TrainingStats.estimate(exercise, null);
    return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: const Color(0xFF0D0D0D),
            borderRadius: BorderRadius.circular(8),
            border: Border(
                left: BorderSide(
                    color: difficultyColor(exercise.difficulty), width: 3))),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(exercise.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(muscleLabel(exercise),
                    style: const TextStyle(color: _muted, fontSize: 12)),
                Text(
                    '${exercise.sets} × ${exercise.reps} · ~${stats.minutes} min',
                    style: const TextStyle(color: _muted, fontSize: 11)),
                const SizedBox(height: 4),
                DifficultyBadge(difficulty: exercise.difficulty),
              ])),
          const SizedBox(width: 6),
          Column(children: [
            Text('~${stats.calories}',
                style: const TextStyle(
                    color: orange, fontWeight: FontWeight.w700)),
            const Text('kcal', style: TextStyle(color: _muted, fontSize: 10))
          ]),
        ]));
  }
}
