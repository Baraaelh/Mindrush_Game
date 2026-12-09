import 'sounds.dart';

/// Plays audio. The real one uses audioplayers; tests use a fake.
abstract interface class AudioBackend {
  void playSfx(Sfx sfx);

  /// Starts [track] looping. Completes with false if the platform refused
  /// (for example the browser before the first user tap).
  Future<bool> playMusic(MusicTrack track);
  void stopMusic();
  void pauseMusic();
  void resumeMusic();
  Future<void> dispose();
}

/// Plays nothing. Default for tests and unsupported platforms.
class SilentAudioBackend implements AudioBackend {
  final sfx = <Sfx>[];
  MusicTrack? music;
  bool paused = false;

  @override
  void playSfx(Sfx s) => sfx.add(s);

  @override
  Future<bool> playMusic(MusicTrack track) async {
    music = track;
    paused = false;
    return true;
  }

  @override
  void stopMusic() => music = null;

  @override
  void pauseMusic() => paused = true;

  @override
  void resumeMusic() => paused = false;

  @override
  Future<void> dispose() async {}
}
