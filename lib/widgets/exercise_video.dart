import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import '../config/api_config.dart';
import '../models/auth_session.dart';
import '../models/exercise.dart';
import '../theme/app_colors.dart';

class ExerciseVideo extends StatefulWidget {
  final Exercise exercise;
  final AuthSession? session;
  const ExerciseVideo(
      {super.key, required this.exercise, required this.session});

  @override
  State<ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<ExerciseVideo>
    with WidgetsBindingObserver {
  VideoPlayerController? _player;
  Timer? _expiry;
  bool _loading = false;
  bool _loop = false;
  String? _message;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _release() {
    _generation++;
    _expiry?.cancel();
    final old = _player;
    _player = null;
    if (old != null) {
      old.removeListener(_changed);
      unawaited(old.dispose());
    }
  }

  void _changed() {
    if (!mounted) return;
    final player = _player;
    if (player?.value.hasError == true) {
      _fail(
          'No se pudo reproducir el MP4. Comprueba el archivo y la conexión.');
    } else {
      setState(() {});
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    _release();
    setState(() {
      _loading = false;
      _message = message;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      final player = _player;
      if (player != null && player.value.isInitialized) {
        unawaited(player.pause());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _release();
    super.dispose();
  }

  Future<void> _load() async {
    final session = widget.session;
    final id = widget.exercise.remoteId;
    if (session == null || id == null || session.expired) {
      _fail('Inicia sesión nuevamente para acceder al vídeo.');
      return;
    }
    _release();
    final generation = _generation;
    setState(() {
      _loading = true;
      _message = null;
    });
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/ejercicios/$id/video');
    if (uri.userInfo.isNotEmpty ||
        (uri.scheme != 'https' &&
            !(kDebugMode &&
                uri.scheme == 'http' &&
                uri.host == '10.0.2.2' &&
                uri.port == 8080))) {
      _fail('Usa HTTPS o el servidor local de desarrollo.');
      return;
    }
    _expiry = Timer(session.expiresAt.difference(DateTime.now()),
        () => _fail('Tu sesión expiró. Inicia sesión nuevamente.'));
    final headers = {'Authorization': 'Bearer ${session.token}'};
    final client = http.Client();
    try {
      final request = http.Request('HEAD', uri)
        ..followRedirects = false
        ..headers.addAll(headers);
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 12));
      if (!mounted || generation != _generation) return;
      if (response.statusCode != 200) {
        _fail(switch (response.statusCode) {
          404 => 'Vídeo todavía no disponible.',
          401 || 403 => 'Sesión no válida. Inicia sesión nuevamente.',
          _ => 'No se pudo consultar el vídeo (HTTP ${response.statusCode}).',
        });
        return;
      }
      if (!(response.headers['content-type'] ?? '').startsWith('video/mp4')) {
        _fail('El servidor no devolvió un vídeo MP4.');
        return;
      }
      if (session.expired) {
        _fail('Tu sesión expiró. Inicia sesión nuevamente.');
        return;
      }
      final player =
          VideoPlayerController.networkUrl(uri, httpHeaders: headers);
      _player = player;
      await player.initialize().timeout(const Duration(seconds: 25));
      if (!mounted || generation != _generation) return;
      await player.setLooping(_loop);
      if (!mounted || generation != _generation) return;
      player.addListener(_changed);
      setState(() {
        _loading = false;
      });
    } catch (_) {
      if (mounted && generation == _generation) {
        _fail('No se pudo cargar el vídeo. Comprueba el backend y el MP4.');
      }
    } finally {
      client.close();
    }
  }

  Future<void> _action(Future<void> Function() action) async {
    final generation = _generation;
    try {
      await action();
    } catch (_) {
      if (mounted && generation == _generation) {
        _fail('No se pudo controlar la reproducción. Reintenta.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    final available = widget.exercise.remoteId != null &&
        (widget.exercise.mediaFile ?? '').isNotEmpty;
    final canLoad =
        available && widget.session != null && !widget.session!.expired;
    final ready = player != null && player.value.isInitialized && !_loading;
    return Container(
      decoration: BoxDecoration(
          color: const Color(0xFF0D0D0D),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF292929))),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        AspectRatio(
            aspectRatio: 16 / 9,
            child: ready && player != null
                ? Center(
                    child: AspectRatio(
                        aspectRatio: player.value.aspectRatio > 0
                            ? player.value.aspectRatio
                            : 16 / 9,
                        child: VideoPlayer(player)))
                : Center(
                    child: _loading
                        ? const CircularProgressIndicator(color: orange)
                        : Column(mainAxisSize: MainAxisSize.min, children: [
                            Icon(
                                canLoad
                                    ? Icons.play_circle_outline
                                    : Icons.videocam_off_outlined,
                                size: 40,
                                color: orange),
                            const SizedBox(height: 8),
                            Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                    _message ??
                                        (!available
                                            ? 'Vídeo todavía no disponible'
                                            : !canLoad
                                                ? 'Inicia sesión para ver el vídeo'
                                                : 'Vídeo demostrativo'),
                                    textAlign: TextAlign.center)),
                            if (canLoad)
                              TextButton(
                                  onPressed: _load,
                                  child: Text(_message == null
                                      ? 'Cargar vídeo'
                                      : 'Reintentar')),
                          ]))),
        if (ready && player != null) ...[
          VideoProgressIndicator(player,
              allowScrubbing: true,
              colors: const VideoProgressColors(playedColor: orange)),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(
                tooltip: player.value.isPlaying ? 'Pausa' : 'Reproducir',
                icon: Icon(
                    player.value.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () => _action(() async {
                      if (player.value.isPlaying) {
                        await player.pause();
                      } else {
                        if (player.value.position >= player.value.duration) {
                          await player.seekTo(Duration.zero);
                        }
                        await player.play();
                      }
                    })),
            IconButton(
                tooltip: 'Volver al inicio',
                icon: const Icon(Icons.replay),
                onPressed: () => _action(() => player.seekTo(Duration.zero))),
            IconButton(
                tooltip: _loop ? 'Desactivar repetición' : 'Activar repetición',
                color: _loop ? orange : Colors.white70,
                icon: const Icon(Icons.repeat),
                onPressed: () => _action(() async {
                      await player.setLooping(!_loop);
                      if (mounted && identical(player, _player))
                        setState(() => _loop = !_loop);
                    })),
          ]),
        ],
      ]),
    );
  }
}
