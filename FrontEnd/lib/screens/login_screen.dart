import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../utils/onboarding_validation.dart';

class LoginScreen extends StatefulWidget {
  final Future<void> Function(String, String) onLogin;
  final VoidCallback onRegister;
  final Future<void> Function() onLocal;
  final Future<void> Function() onRetry;
  final bool hasLocal;
  final String? message;
  const LoginScreen(
      {super.key,
      required this.onLogin,
      required this.onRegister,
      required this.onLocal,
      required this.onRetry,
      required this.hasLocal,
      this.message});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(), _password = TextEditingController();
  bool _busy = false, _hidden = true;
  String? _error;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on SessionException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted)
        setState(() =>
            _error = 'No se pudo completar la operación. Inténtalo otra vez.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (_form.currentState?.validate() != true) return;
    _run(() => widget.onLogin(_email.text, _password.text));
  }

  @override
  Widget build(BuildContext context) => Center(
      child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                  key: _form,
                  child: AutofillGroup(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                        const Row(children: [
                          Icon(Icons.monitor_heart_outlined,
                              color: orange, size: 32),
                          SizedBox(width: 10),
                          Text.rich(TextSpan(
                              text: 'SMART',
                              style: TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.w800),
                              children: [
                                TextSpan(
                                    text: 'FIT',
                                    style: TextStyle(color: orange))
                              ]))
                        ]),
                        const SizedBox(height: 35),
                        const Text('Bienvenido de nuevo',
                            style: TextStyle(
                                fontSize: 28, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        const Text(
                            'Inicia sesión para continuar tu entrenamiento.',
                            style: TextStyle(color: Colors.white60)),
                        const SizedBox(height: 28),
                        TextFormField(
                            controller: _email,
                            enabled: !_busy,
                            validator: (value) => validateProfileEmail(value),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.username],
                            decoration: const InputDecoration(
                                labelText: 'Correo electrónico',
                                prefixIcon: Icon(Icons.mail_outline),
                                border: OutlineInputBorder())),
                        const SizedBox(height: 16),
                        TextFormField(
                            controller: _password,
                            enabled: !_busy,
                            obscureText: _hidden,
                            autocorrect: false,
                            enableSuggestions: false,
                            validator: (value) => value == null || value.isEmpty
                                ? 'Ingresa tu contraseña'
                                : null,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (value) => _submit(),
                            autofillHints: const [AutofillHints.password],
                            decoration: InputDecoration(
                                labelText: 'Contraseña',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                    onPressed: _busy
                                        ? null
                                        : () =>
                                            setState(() => _hidden = !_hidden),
                                    tooltip: _hidden
                                        ? 'Mostrar contraseña'
                                        : 'Ocultar contraseña',
                                    icon: Icon(_hidden
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined)))),
                        if (_error != null || widget.message != null) ...[
                          const SizedBox(height: 12),
                          Text(_error ?? widget.message!,
                              style: TextStyle(
                                  color: _error != null
                                      ? Colors.redAccent
                                      : Colors.white70))
                        ],
                        const SizedBox(height: 24),
                        FilledButton(
                            onPressed: _busy ? null : _submit,
                            style: FilledButton.styleFrom(
                                backgroundColor: orange,
                                foregroundColor: Colors.black,
                                minimumSize: const Size.fromHeight(50)),
                            child: _busy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))
                                : const Text('Iniciar sesión')),
                        TextButton(
                            onPressed: _busy ? null : widget.onRegister,
                            child: const Text('¿No tienes cuenta? Regístrate')),
                        const Divider(),
                        OutlinedButton(
                            onPressed:
                                _busy ? null : () => _run(widget.onLocal),
                            child: Text(widget.hasLocal
                                ? 'Abrir perfil local anterior'
                                : 'Continuar como invitado')),
                        if (widget.hasLocal)
                          const Text(
                              'Los datos locales anteriores no se vinculan automáticamente a ninguna cuenta.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white54, fontSize: 12)),
                        TextButton(
                            onPressed:
                                _busy ? null : () => _run(widget.onRetry),
                            child: const Text('Reintentar sesión guardada')),
                      ]))))));
}
