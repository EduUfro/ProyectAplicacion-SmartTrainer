import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../utils/onboarding_validation.dart';

class OnboardingScreen extends StatefulWidget {
  final Future<void> Function(UserProfile, String?) onSave;
  final VoidCallback onBack;
  final bool guestOnly;
  const OnboardingScreen(
      {super.key,
      required this.onSave,
      required this.onBack,
      this.guestOnly = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _personalForm = GlobalKey<FormState>();
  final _physicalForm = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _scroll = ScrollController();
  int _step = 1;
  String _sex = 'male';
  bool _skipEmail = false;
  bool _submitted = false;
  String? _registrationError;

  static const _muted = Color(0xFF9A9A9A);
  static const _surface = Color(0xFF111111);
  static const _border = Color(0xFF282828);

  @override
  void dispose() {
    for (final controller in [
      _name,
      _email,
      _password,
      _age,
      _weight,
      _height
    ]) {
      controller.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _showStep(int value) {
    FocusScope.of(context).unfocus();
    setState(() => _step = value);
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  void _next({bool skip = false}) {
    _skipEmail = skip;
    if (!(_personalForm.currentState?.validate() ?? false)) {
      return;
    }
    if (skip) {
      _email.clear();
      _password.clear();
    }
    _showStep(2);
  }

  Future<void> _finish() async {
    if (_submitted || !(_physicalForm.currentState?.validate() ?? false)) {
      return;
    }
    final age = parseProfileAge(_age.text);
    final weight = parseProfileMeasurement(_weight.text);
    final height = parseProfileMeasurement(_height.text);
    if (age == null || weight == null || height == null) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _registrationError = null;
    });
    final profile = UserProfile(
      name: _name.text.trim(),
      email: _skipEmail ? '' : _email.text.trim().toLowerCase(),
      weight: weight,
      height: height,
      age: age.toDouble(),
      sex: _sex,
    );
    try {
      await widget.onSave(profile, _skipEmail ? null : _password.text);
      if (mounted) _password.clear();
    } on RegistrationException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitted = false;
        _registrationError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitted = false;
        _registrationError =
            'No se pudo guardar el perfil. Inténtalo nuevamente.';
      });
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(text.toUpperCase(),
            style: const TextStyle(
              color: _muted,
              fontSize: 11,
              letterSpacing: 1.0,
              fontWeight: FontWeight.w700,
            )),
      );

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboard = TextInputType.text,
    TextInputAction action = TextInputAction.next,
    Iterable<String>? autofillHints,
    TextCapitalization capitalization = TextCapitalization.none,
    bool obscure = false,
  }) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _label(label),
        TextFormField(
          controller: controller,
          enabled: !_submitted,
          obscureText: obscure,
          enableSuggestions: !obscure,
          autocorrect: !obscure,
          validator: validator,
          keyboardType: keyboard,
          textInputAction: action,
          autofillHints: autofillHints,
          textCapitalization: capitalization,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _muted),
            filled: true,
            fillColor: _surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            errorMaxLines: 3,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: orange)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFEF4444))),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFEF4444))),
          ),
        ),
      ]);

  Widget _brand() => Row(children: [
        Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: orange, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.monitor_heart_outlined,
                color: Colors.black, size: 24)),
        const SizedBox(width: 10),
        const Flexible(
            child: Text.rich(TextSpan(
          text: 'SMART',
          style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4),
          children: [TextSpan(text: 'FIT', style: TextStyle(color: orange))],
        ))),
      ]);

  Widget _progress() => Row(children: [
        for (var i = 1; i <= 2; i++) ...[
          if (i == 2) const SizedBox(width: 6),
          Expanded(
              child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 3,
                  decoration: BoxDecoration(
                      color: i <= _step ? orange : _border,
                      borderRadius: BorderRadius.circular(2)))),
        ],
      ]);

  Widget _personalFields() => Form(
      key: _personalForm,
      child: AutofillGroup(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _field(
              label: 'Nombre',
              hint: 'Tu nombre completo',
              controller: _name,
              validator: validateProfileName,
              autofillHints: const [AutofillHints.name],
              capitalization: TextCapitalization.words),
          if (!widget.guestOnly) ...[
            const SizedBox(height: 18),
            _field(
                label: 'Correo electrónico',
                hint: 'correo@ejemplo.com',
                controller: _email,
                validator: (v) => validateProfileEmail(v, skip: _skipEmail),
                keyboard: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email]),
            const SizedBox(height: 18),
            _field(
                label: 'Contraseña',
                hint: 'Mínimo 8 caracteres',
                controller: _password,
                obscure: true,
                action: TextInputAction.done,
                validator: (v) =>
                    _skipEmail ? null : validateRegistrationPassword(v)),
          ],
        ]),
      ));

  Widget _sexOption(String value, String label, String symbol) {
    final selected = _sex == value;
    final color = selected ? orange : _muted;
    return Expanded(
        child: Semantics(
            selected: selected,
            child: OutlinedButton(
              onPressed: _submitted ? null : () => setState(() => _sex = value),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
                foregroundColor: color,
                backgroundColor: selected ? orange.withAlpha(24) : _surface,
                side: BorderSide(color: selected ? orange : _border),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(symbol, style: const TextStyle(fontSize: 21)),
                const SizedBox(height: 3),
                Text(label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
              ]),
            )));
  }

  Widget _physicalFields() => Form(
      key: _physicalForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label('Sexo'),
          Row(children: [
            _sexOption('male', 'Hombre', '♂'),
            const SizedBox(width: 8),
            _sexOption('female', 'Mujer', '♀'),
            const SizedBox(width: 8),
            _sexOption('other', 'Otro', '⚬'),
          ]),
          const SizedBox(height: 18),
          _field(
              label: 'Edad',
              hint: 'años',
              controller: _age,
              validator: validateProfileAge,
              keyboard: TextInputType.number),
          const SizedBox(height: 18),
          LayoutBuilder(builder: (context, constraints) {
            final weight = _field(
                label: 'Peso inicial (kg)',
                hint: 'kg',
                controller: _weight,
                validator: (v) => validateProfileMeasurement(v, 'Peso'),
                keyboard: const TextInputType.numberWithOptions(decimal: true));
            final height = _field(
                label: 'Altura (cm)',
                hint: 'cm',
                controller: _height,
                validator: (v) {
                  final error = validateProfileMeasurement(v, 'Altura');
                  if (error != null || _skipEmail) return error;
                  final cm = parseProfileMeasurement(v)!;
                  return cm != cm.roundToDouble() || cm > 2147483647
                      ? 'Introduce la altura en centímetros enteros'
                      : null;
                },
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                action: TextInputAction.done);
            if (constraints.maxWidth < 280 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.3) {
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [weight, const SizedBox(height: 18), height]);
            }
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: weight),
              const SizedBox(width: 12),
              Expanded(child: height),
            ]);
          }),
        ],
      ));

  Widget _buttons() =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (_registrationError != null) ...[
          Text(_registrationError!,
              style: const TextStyle(color: Color(0xFFEF4444))),
          const SizedBox(height: 12),
        ],
        FilledButton(
          onPressed: _submitted
              ? null
              : (_step == 1 ? () => _next(skip: widget.guestOnly) : _finish),
          style: FilledButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(_submitted
                ? 'Guardando...'
                : (_step == 1 ? 'Continuar' : 'Empezar')),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 18),
          ]),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: _submitted
              ? null
              : (_step == 1 ? widget.onBack : () => _showStep(1)),
          style: OutlinedButton.styleFrom(
              foregroundColor: _muted,
              side: const BorderSide(color: _border),
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          child: Text(_step == 1 ? 'Volver al inicio de sesión' : '← Atrás',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        if (_step == 1) ...[
          const SizedBox(height: 12),
          Text(
              widget.guestOnly
                  ? 'Tu perfil de invitado permanece en este dispositivo.'
                  : 'Se creará una cuenta en el servidor.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 12)),
        ],
      ]);

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        return SingleChildScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
              child: ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth: 460,
                minHeight:
                    constraints.maxHeight.isFinite ? constraints.maxHeight : 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                    padding: const EdgeInsets.only(top: 36),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _brand(),
                        const SizedBox(height: 32),
                        _progress(),
                        const SizedBox(height: 28),
                        Text('PASO $_step DE 2',
                            style: const TextStyle(
                                color: orange,
                                fontSize: 12,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(_step == 1 ? 'Bienvenido' : 'Tu perfil físico',
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6)),
                        const SizedBox(height: 6),
                        Text(
                            _step == 1
                                ? 'Crea tu perfil para comenzar a registrar tu progreso.'
                                : 'Esto nos ayuda a calcular mejor tus estadísticas.',
                            style: const TextStyle(
                                color: _muted, fontSize: 14, height: 1.5)),
                        const SizedBox(height: 30),
                        if (_step == 1)
                          _personalFields()
                        else
                          _physicalFields(),
                      ],
                    )),
                Padding(
                    padding: const EdgeInsets.only(top: 32, bottom: 28),
                    child: _buttons()),
              ],
            ),
          )),
        );
      });
}
