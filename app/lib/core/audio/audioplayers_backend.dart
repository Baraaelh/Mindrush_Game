import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'audio_backend.dart';
import 'sounds.dart';

/// [AudioBackend] on the audioplayers package. One low-latency player per
/// effect, one looping player for music. All players mix with each other
/// (and with other apps), so an effect never stops the music.
class AudioPlayersBackend implements AudioBackend {
  AudioPlayersBackend() {
    unawaited(_init());
  }

  static const musicVolume = 0.35;

  final _sfx = <Sfx, AudioPlayer>{};
  final _music = AudioPlayer(playerId: 'music');

  Future<void> _init() async {
    await _guard(() async {
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
            .build(),
      );
      await _music.setReleaseMode(ReleaseMode.loop);
      if (!kIsWeb) {
        await AudioCache.instance.loadAll([
          for (final s in Sfx.values) s.asset,
        ]);
      }
    });
  }

  @override
  void playSfx(Sfx sfx) {
    unawaited(
      _guard(() async {
        final p = _sfx[sfx] ??= await _player(sfx);
        await p.stop();
        await p.play(AssetSource(sfx.asset), volume: sfx.volume);
      }),
    );
  }

  Future<AudioPlayer> _player(Sfx sfx) async {
    final p = AudioPlayer(playerId: 'sfx-${sfx.file}');
    if (!kIsWeb) await p.setPlayerMode(PlayerMode.lowLatency);
    await p.setReleaseMode(ReleaseMode.stop);
    return p;
  }

  @override
  Future<bool> playMusic(MusicTrack track) => _guard(() async {
    await _music.stop();
    await _music.setReleaseMode(ReleaseMode.loop);
    await _music.play(AssetSource(track.asset), volume: musicVolume);
    return true;
  }, fallback: false);

  @override
  void stopMusic() => unawaited(_guard(_music.stop));

  @override
  void pauseMusic() => unawaited(_guard(_music.pause));

  @override
  void resumeMusic() => unawaited(_guard(_music.resume));

  @override
  Future<void> dispose() async {
    for (final p in [..._sfx.values, _music]) {
      await _guard(p.dispose);
    }
  }

  /// Audio must never crash the game: a missing codec, a browser autoplay
  /// block or a busy audio device only means silence.
  static Future<T> _guard<T>(Future<T> Function() f, {T? fallback}) async {
    try {
      return await f();
    } on Object catch (e) {
      debugPrint('audio: $e');
      return fallback as T;
    }
  }
}
