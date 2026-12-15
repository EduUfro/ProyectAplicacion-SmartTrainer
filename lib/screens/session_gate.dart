import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../controllers/smartfit_controller.dart';
import '../models/auth_session.dart';
import '../models/exercise.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/exercise_repository.dart';
import '../services/local_storage_service.dart';
import '../services/token_storage_service.dart';
import '../smartfit.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';

class SessionGate extends StatefulWidget {
  final SharedPreferences prefs;
  final List<Exercise> exercises;
  const SessionGate({super.key, required this.prefs, required this.exercises});
  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> with WidgetsBindingObserver {
  final _auth = AuthService(), _tokens = TokenStorageService();
  SmartFitController? _controller;
  AuthSession? _session;
  Timer? _expiry;
  bool _loading = true, _register = false, _guestOnly = false, _leaving = false;
  String? _message;
  LocalStorageService get _legacy => LocalStorageService(widget.prefs);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _expiry?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _session?.expired == true)
      _expire();
  }

  String _scope(RemoteProfile profile) =>
      'account.${base64Url.encode(utf8.encode(jsonEncode([
            ApiConfig.baseUrl,
            profile.id,
            profile.email.toLowerCase()
          ])))}';
  Future<void> _restore() async {
    if (mounted)
      setState(() {
        _loading = true;
        _message = null;
      });
    try {
      final session = await _tokens.read();
      if (session != null) {
        if (session.expired) {
          await _tokens.clear();
          _message = 'Tu sesión expiró. Inicia sesión nuevamente.';
        } else {
          final remote = await _auth.profile(session);
          await _enterRemote(session, remote);
        }
      }
    } on SessionException catch (e) {
      if (e.unauthorized) {
        try {
          await _tokens.clear();
        } catch (_) {/* No abrir una sesión rechazada. */}
        _message = 'Tu sesión no es válida. Inicia sesión nuevamente.';
      } else {
        _message =
            'No se pudo verificar la sesión guardada. Reintenta con el backend activo.';
      }
    } catch (_) {
      _message =
          'No se pudo recuperar la sesión. Intenta iniciar sesión nuevamente.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _enterRemote(AuthSession session, RemoteProfile remote,
      {UserProfile? physical}) async {
    final storage = LocalStorageService(widget.prefs, scope: _scope(remote));
    final data = storage.load();
    // No se importan datos de un perfil local anterior por coincidencia de correo.
    await storage
        .save(data.copyWith(profile: remote.toLocal(physical ?? data.profile)));
    if (session.expired)
      throw const SessionException('La sesión expiró. Inicia sesión otra vez.',
          unauthorized: true);
    final catalog = await ExerciseRepository().loadForSession(
        session, widget.prefs, _scope(remote), widget.exercises);
    if (session.expired)
      throw const SessionException('La sesión expiró. Inicia sesión otra vez.',
          unauthorized: true);
    String planStatus = 'pending';
    try {
      final plan = await _auth.weeklyPlan(session);
      if (plan == null) {
        planStatus = 'new';
      } else {
        await storage.save(storage.load().copyWith(plan: plan));
        planStatus = 'remote';
      }
    } on SessionException catch (e) {
      if (e.unauthorized) rethrow;
    } catch (_) {/* Mantener el plan local si falla la lectura. */}
    if (session.expired)
      throw const SessionException('La sesión expiró.', unauthorized: true);
    await _tokens.save(session);
    if (!mounted) return;
    _enter(storage, session, catalog: catalog, planStatus: planStatus);
  }

  void _enter(LocalStorageService storage, AuthSession? session,
      {ExerciseCatalog? catalog, String planStatus = 'local'}) {
    final controller = SmartFitController(
        storage: storage,
        exercises: catalog?.exercises ?? widget.exercises,
        historicalExercises: widget.exercises,
        catalogSource: catalog?.source ?? 'local',
        authSession: session,
        initialPlanStatus: planStatus);
    _expiry?.cancel();
    setState(() {
      _controller = controller;
      _session = session;
      _register = false;
      _message = null;
    });
    if (session != null) {
      final remaining = session.expiresAt.difference(DateTime.now());
      _expiry =
          Timer(remaining.isNegative ? Duration.zero : remaining, _expire);
      unawaited(controller.refreshHistory());
    }
  }

  Future<void> _login(String email, String password) async {
    final session = await _auth.login(email, password);
    final remote = await _auth.profile(session);
    if (remote.email.trim().toLowerCase() != email.trim().toLowerCase()) {
      throw const SessionException(
          'El perfil recibido no corresponde al correo ingresado.');
    }
    await _enterRemote(session, remote);
  }

  Future<void> _openLocal() async {
    // El perfil local es explícito. No reutilizar tokens ni datos remotos.
    await _tokens.clear();
    if (!mounted) return;
    if (_legacy.load().profile != null) {
      _enter(_legacy, null);
    } else {
      setState(() {
        _register = true;
        _guestOnly = true;
        _message = null;
      });
    }
  }

  Future<void> _registerProfile(UserProfile profile, String? password) async {
    if (password == null) {
      await _tokens.clear();
      final data = _legacy.load();
      if (data.profile != null)
        throw const RegistrationException(
            'Ya existe un perfil local. Regresa e ingresa a ese perfil.');
      await _legacy.save(data.copyWith(profile: profile));
      if (mounted) _enter(_legacy, null);
      return;
    }
    await _auth.register(profile, password);
    // Si el registro se confirmó pero falla el login, no repetir el POST de registro.
    try {
      final session = await _auth.login(profile.email, password);
      final remote = await _auth.profile(session);
      if (remote.email.trim().toLowerCase() !=
          profile.email.trim().toLowerCase())
        throw const SessionException('Perfil inesperado.');
      await _enterRemote(session, remote, physical: profile);
    } catch (_) {
      if (mounted)
        setState(() {
          _register = false;
          _message =
              'La cuenta fue creada. Inicia sesión para continuar. Los datos personales se recuperarán al iniciar sesión.';
        });
    }
  }

  Future<void> _leave({bool expired = false}) async {
    if (_leaving || _controller == null) return;
    _leaving = true;
    try {
      // No borrar el historial al cerrar sesión.
      await _controller!.flushPending();
      try {
        await _tokens.clear();
      } catch (_) {
        if (!expired) rethrow;
      }
      if (!mounted) return;
      _expiry?.cancel();
      setState(() {
        _controller = null;
        _session = null;
        _register = false;
        _message =
            expired ? 'Tu sesión expiró. Inicia sesión nuevamente.' : null;
      });
    } finally {
      _leaving = false;
      // Si el cierre manual falló justo al expirar, cerrar igualmente.
      if (!expired && _session?.expired == true) _expire();
    }
  }

  void _expire() {
    unawaited(_leave(expired: true));
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller != null)
      return SmartFit(
          key: ObjectKey(controller),
          controller: controller,
          remote: _session != null,
          onSignOut: () => _leave());
    if (_loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
        body: SafeArea(
            child: _register
                ? OnboardingScreen(
                    guestOnly: _guestOnly,
                    onSave: _registerProfile,
                    onBack: () => setState(() => _register = false))
                : LoginScreen(
                    onLogin: _login,
                    onRegister: () => setState(() {
                          _register = true;
                          _guestOnly = false;
                          _message = null;
                        }),
                    onLocal: _openLocal,
                    onRetry: _restore,
                    hasLocal: _legacy.load().profile != null,
                    message: _message)));
  }
}
