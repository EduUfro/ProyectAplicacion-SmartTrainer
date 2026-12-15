import 'package:flutter/material.dart';
import '../controllers/smartfit_controller.dart';
import '../models/auth_session.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';

String _number(double value) => value.toStringAsFixed(1).replaceAll('.', ',');
String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
String _time(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
double? _measurement(String value) =>
    double.tryParse(value.trim().replaceAll(',', '.'));

class ProfileSyncPanel extends StatefulWidget {
  final SmartFitController controller;
  const ProfileSyncPanel({super.key, required this.controller});
  @override
  State<ProfileSyncPanel> createState() => _ProfileSyncPanelState();
}

class _ProfileSyncPanelState extends State<ProfileSyncPanel> {
  final _api = AuthService();
  RemoteProfile? _remote;
  List<WeightRecord> _history = [];
  bool _busy = true;
  String? _error;
  String? _notice;
  AuthSession get _session => widget.controller.authSession!;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  Future<void> _apply(RemoteProfile remote, {bool keepLocal = true}) async {
    if (!mounted || _session.expired) return;
    // Nunca cambiar el ámbito ni asociar datos de otra cuenta.
    final previous = widget.controller.profile;
    if (previous == null ||
        previous.email.toLowerCase() != remote.email.toLowerCase()) {
      throw const SessionException(
          'El servidor devolvió un perfil inesperado.');
    }
    _remote = remote;
    final saved = await widget.controller
        .saveProfile(remote.toLocal(keepLocal ? previous : null));
    if (mounted && !saved)
      _notice =
          'Perfil guardado en el servidor; no se pudo guardar la copia local.';
  }

  String _message(Object error) => error is SessionException
      ? error.message
      : 'No se pudo sincronizar. Verifica la conexión.';
  Future<void> _refresh() async {
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final remote = await _api.profile(_session);
      if (!mounted) return;
      await _apply(remote);
      if (!mounted) return;
      final history = await _api.weightHistory(_session);
      if (mounted) _history = history;
    } catch (e) {
      if (mounted) _error = _message(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit() async {
    final profile = widget.controller.profile;
    if (_busy || profile == null) return;
    final edit = await showDialog<_ProfileEdit>(
        context: context, builder: (_) => _EditProfileDialog(profile: profile));
    if (!mounted || edit == null || _session.expired) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final result = await _api.updateProfile(_session,
          name: edit.name, height: edit.height, age: edit.age, sex: edit.sex);
      if (!mounted) return;
      await _apply(result, keepLocal: false);
      if (mounted) _notice ??= 'Perfil actualizado en PostgreSQL.';
    } catch (e) {
      if (mounted)
        _error = '${_message(e)} Actualiza el perfil antes de reintentar.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _record() async {
    if (_busy) return;
    final kg = await showDialog<double>(
        context: context,
        builder: (_) =>
            _WeightDialog(initial: widget.controller.profile!.weight));
    if (!mounted || kg == null || _session.expired) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final result = await _api.recordWeight(_session, kg);
      if (!mounted) return;
      await _apply(result);
      if (!mounted) return;
      _notice ??= 'Peso registrado en PostgreSQL.';
      try {
        final history = await _api.weightHistory(_session);
        if (mounted) _history = history;
      } catch (e) {
        if (mounted)
          _error = 'Peso guardado. Actualiza para consultar el historial.';
      }
    } catch (e) {
      if (mounted)
        _error =
            '${_message(e)} Comprueba el historial antes de volver a registrar el peso.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.controller.profile!;
    final bmi = profile.height > 0
        ? profile.weight / ((profile.height / 100) * (profile.height / 100))
        : null;
    final history = _history.reversed.toList();
    final chronological =
        history.length > 30 ? history.sublist(history.length - 30) : history;
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF252525))),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Expanded(
                child: Text('Datos físicos',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
            IconButton(
                onPressed: _busy ? null : _refresh,
                tooltip: 'Actualizar desde PostgreSQL',
                icon: const Icon(Icons.refresh))
          ]),
          if (_busy) const LinearProgressIndicator(color: orange),
          if (_remote != null)
            Text('Peso inicial: ${_number(_remote!.initialWeight)} kg'),
          if (bmi != null && bmi.isFinite)
            Text('IMC: ${_number(bmi)} (referencia, no diagnóstico)',
                style: const TextStyle(color: Colors.grey)),
          if (_remote != null && (_remote!.age == null || _remote!.sex == null))
            const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                    'Guarda el formulario para sincronizar edad y sexo que antes eran locales.',
                    style: TextStyle(color: Colors.grey, fontSize: 12))),
          const SizedBox(height: 12),
          FilledButton.icon(
              onPressed: _busy || _remote == null ? null : _edit,
              icon: const Icon(Icons.edit),
              label: const Text('Editar perfil')),
          OutlinedButton.icon(
              onPressed: _busy || _remote == null ? null : _record,
              icon: const Icon(Icons.monitor_weight_outlined),
              label: const Text('Registrar nuevo peso')),
          if (_notice != null)
            Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_notice!,
                    style: const TextStyle(color: Colors.greenAccent))),
          if (_error != null)
            Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!,
                    style: const TextStyle(color: Colors.orangeAccent))),
          const SizedBox(height: 16),
          const Text('Evolución del peso',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          if (history.isEmpty)
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(_busy
                    ? 'Cargando historial...'
                    : 'Aún no hay mediciones disponibles. Registra un nuevo peso.')),
          if (history.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
                height: 145,
                child: CustomPaint(
                    painter: _WeightChart(chronological),
                    child: const SizedBox.expand())),
            Text(
                'Últimas ${chronological.length} mediciones (en orden) · ${_date(chronological.first.recordedAt)} – ${_date(chronological.last.recordedAt)}',
                style: const TextStyle(color: Colors.grey, fontSize: 11)),
            const SizedBox(height: 10),
            for (final item in _history.take(5))
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(children: [
                    Expanded(
                        child: Text(
                            '${_date(item.recordedAt)} ${_time(item.recordedAt)}')),
                    Text('${_number(item.kg)} kg',
                        style: const TextStyle(
                            color: orange, fontWeight: FontWeight.bold))
                  ])),
            TextButton(
                onPressed: _busy
                    ? null
                    : () => showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                                title: const Text('Historial de peso (hasta 100)'),
                                content: SizedBox(
                                    width: 320,
                                    height: 360,
                                    child: ListView(children: [
                                      for (final item in _history)
                                        ListTile(
                                            title:
                                                Text('${_number(item.kg)} kg'),
                                            subtitle: Text(
                                                '${_date(item.recordedAt)} ${_time(item.recordedAt)}'))
                                    ])),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Cerrar'))
                                ])),
                child: const Text('Ver historial')),
          ],
        ]));
  }
}

class _ProfileEdit {
  final String name, sex;
  final int height;
  final int? age;
  const _ProfileEdit(this.name, this.height, this.age, this.sex);
}

class _EditProfileDialog extends StatefulWidget {
  final UserProfile profile;
  const _EditProfileDialog({required this.profile});
  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _height, _age;
  late String _sex;
  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _name = TextEditingController(text: p.name);
    _height = TextEditingController(text: p.height.round().toString());
    _age =
        TextEditingController(text: p.age > 0 ? p.age.round().toString() : '');
    _sex = ['male', 'female', 'other', 'unknown'].contains(p.sex)
        ? p.sex
        : 'unknown';
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _age.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
          title: const Text('Editar perfil'),
          content: Form(
              key: _form,
              child: SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    maxLength: 255,
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Ingresa el nombre' : null),
                TextFormField(
                    controller: _height,
                    decoration: const InputDecoration(labelText: 'Altura (cm)'),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return n == null || n < 1 || n > 300
                          ? 'Altura válida en cm'
                          : null;
                    }),
                TextFormField(
                    controller: _age,
                    decoration:
                        const InputDecoration(labelText: 'Edad (opcional)'),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if ((v ?? '').trim().isEmpty) return null;
                      final n = int.tryParse(v!);
                      return n == null || n < 1 || n > 130
                          ? 'Edad válida en años'
                          : null;
                    }),
                DropdownButtonFormField<String>(
                    initialValue: _sex,
                    decoration: const InputDecoration(labelText: 'Sexo'),
                    items: const [
                      DropdownMenuItem(value: 'male', child: Text('Masculino')),
                      DropdownMenuItem(
                          value: 'female', child: Text('Femenino')),
                      DropdownMenuItem(value: 'other', child: Text('Otro')),
                      DropdownMenuItem(
                          value: 'unknown', child: Text('Sin informar'))
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _sex = v);
                    }),
              ]))),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () {
                  if (_form.currentState!.validate())
                    Navigator.pop(
                        context,
                        _ProfileEdit(_name.text.trim(), int.parse(_height.text),
                            int.tryParse(_age.text), _sex));
                },
                child: const Text('Guardar'))
          ]);
}

class _WeightDialog extends StatefulWidget {
  final double initial;
  const _WeightDialog({required this.initial});
  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _weight;
  @override
  void initState() {
    super.initState();
    _weight = TextEditingController(text: _number(widget.initial));
  }

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
          title: const Text('Registrar peso actual'),
          content: Form(
              key: _form,
              child: TextFormField(
                  controller: _weight,
                  decoration: const InputDecoration(labelText: 'Peso (kg)'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    final n = _measurement(v ?? '');
                    return n == null || !n.isFinite || n < 1 || n > 1000
                        ? 'Ingresa un peso válido'
                        : null;
                  })),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () {
                  if (_form.currentState!.validate())
                    Navigator.pop(context, _measurement(_weight.text));
                },
                child: const Text('Registrar'))
          ]);
}

class _WeightChart extends CustomPainter {
  final List<WeightRecord> records;
  _WeightChart(this.records);
  @override
  void paint(Canvas canvas, Size size) {
    if (records.isEmpty || size.width < 70 || size.height < 50) return;
    double lo = records.first.kg, hi = lo;
    for (final r in records) {
      if (r.kg < lo) lo = r.kg;
      if (r.kg > hi) hi = r.kg;
    }
    if (hi - lo < 1) {
      final middle = (hi + lo) / 2;
      hi = middle + 0.5;
      lo = middle - 0.5;
    }
    const left = 53.0, top = 12.0;
    final width = size.width - left - 10, height = size.height - top - 12;
    final grid = Paint()
      ..color = const Color(0xFF333333)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + height * i / 3;
      canvas.drawLine(Offset(left, y), Offset(left + width, y), grid);
      final text = TextPainter(
          text: TextSpan(
              text: _number(hi - (hi - lo) * i / 3),
              style: const TextStyle(color: Colors.grey, fontSize: 10)),
          textDirection: TextDirection.ltr)
        ..layout(maxWidth: left - 4);
      text.paint(canvas, Offset(0, y - text.height / 2));
    }
    final points = <Offset>[
      for (var i = 0; i < records.length; i++)
        Offset(
            left +
                width * (records.length == 1 ? 0.5 : i / (records.length - 1)),
            top + height * (hi - records[i].kg) / (hi - lo))
    ];
    final line = Paint()
      ..color = orange
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, line);
    for (final p in points) {
      canvas.drawCircle(p, 3, Paint()..color = orange);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightChart oldDelegate) =>
      oldDelegate.records != records;
}
