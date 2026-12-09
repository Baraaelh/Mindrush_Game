import 'dart:async';

import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../ui/material.dart';
import 'audio_backend.dart';
import 'sounds.dart';

/// Decides what plays: effects when Sound effects is on, the menu or game
/// loop when Music is on, nothing while the app is in the background.
class AudioController {
  AudioController(this._backend, {required this._sound, required this._music}) {
    _workers = [ever<bool>(_music, (_) => _apply())];
    _lifecycle = AppLifecycleListener(
      onHide: () => _setBackground(true),
      onShow: () => _setBackground(false),
    );
    _apply();
  }

  /// Routes that play the game loop; every other screen plays the menu loop.
  static const gameRoutes = {AppRoutes.game, AppRoutes.roomGame};

  /// Routes that open with the finish fanfare.
  static const resultRoutes = {AppRoutes.results, AppRoutes.roomResults};

  final AudioBackend _backend;
  final RxBool _sound;
  final RxBool _music;
  late final List<Worker> _workers;
  late final AppLifecycleListener _lifecycle;

  MusicTrack _wanted = MusicTrack.menu;
  MusicTrack? _playing;
  bool _background = false;
  bool _paused = false;
  bool _starting = false;

  MusicTrack get wanted => _wanted;

  void play(Sfx sfx) {
    if (_sound.value && !_background) _backend.playSfx(sfx);
    // Browsers only start audio after a tap; sounds follow taps, so retry.
    if (_playing == null) _apply();
  }

  /// Called on every route change.
  void onRoute(String? route) {
    if (route == null) return;
    _wanted = gameRoutes.contains(route) ? MusicTrack.game : MusicTrack.menu;
    if (resultRoutes.contains(route)) play(Sfx.finish);
    _apply();
  }

  void _setBackground(bool value) {
    _background = value;
    _apply();
  }

  void _apply() {
    if (!_music.value) {
      if (_playing != null) _backend.stopMusic();
      _playing = null;
      _paused = false;
      return;
    }
    if (_background) {
      if (_playing != null && !_paused) {
        _backend.pauseMusic();
        _paused = true;
      }
      return;
    }
    if (_playing == _wanted) {
      if (_paused) {
        _backend.resumeMusic();
        _paused = false;
      }
      return;
    }
    if (_starting) return;
    _starting = true;
    final track = _wanted;
    unawaited(
      _backend.playMusic(track).then((ok) {
        _starting = false;
        _playing = ok ? track : null;
        _paused = false;
        // The wish may have changed while starting.
        if (ok && (_wanted != track || !_music.value || _background)) {
          _apply();
        }
      }),
    );
  }

  Future<void> dispose() async {
    for (final w in _workers) {
      w.dispose();
    }
    _lifecycle.dispose();
    await _backend.dispose();
  }
}

/// Plays an effect from widgets and helpers that have no controller. Silent
/// when audio is not set up (tests, previews).
abstract final class Sounds {
  static void play(Sfx sfx) {
    if (Get.isRegistered<AudioController>()) {
      Get.find<AudioController>().play(sfx);
    }
  }
}
