import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mindrush/app/routes/app_routes.dart';
import 'package:mindrush/core/audio/audio_backend.dart';
import 'package:mindrush/core/audio/audio_controller.dart';
import 'package:mindrush/core/audio/sounds.dart';
import 'package:mindrush/core/config/app_settings_controller.dart';

/// Refuses music until [allow] is set, like a browser before the first tap.
class _BlockedBackend extends SilentAudioBackend {
  bool allow = false;
  int attempts = 0;

  @override
  Future<bool> playMusic(MusicTrack track) async {
    attempts++;
    if (!allow) return false;
    return super.playMusic(track);
  }
}

void main() {
  late SilentAudioBackend backend;
  late RxBool sound;
  late RxBool music;
  late AudioController audio;
  var made = false;

  AudioController make([SilentAudioBackend? b]) {
    backend = b ?? SilentAudioBackend();
    made = true;
    return audio = AudioController(backend, sound: sound, music: music);
  }

  setUp(() {
    made = false;
    sound = true.obs;
    music = true.obs;
  });
  tearDown(() async {
    if (made) await audio.dispose();
  });

  testWidgets('starts the menu loop and plays effects', (t) async {
    make();
    await t.pump();
    expect(backend.music, MusicTrack.menu);
    audio.play(Sfx.tap);
    expect(backend.sfx, [Sfx.tap]);
  });

  testWidgets('switches to the game loop on game routes', (t) async {
    make();
    await t.pump();
    audio.onRoute(AppRoutes.game);
    await t.pump();
    expect(backend.music, MusicTrack.game);
    audio.onRoute(AppRoutes.roomGame);
    await t.pump();
    expect(backend.music, MusicTrack.game);
    audio.onRoute(AppRoutes.shell);
    await t.pump();
    expect(backend.music, MusicTrack.menu);
  });

  testWidgets('results routes play the finish fanfare', (t) async {
    make();
    audio
      ..onRoute(AppRoutes.results)
      ..onRoute(AppRoutes.roomResults);
    expect(backend.sfx, [Sfx.finish, Sfx.finish]);
  });

  testWidgets('Sound effects off: no effects, music unaffected', (t) async {
    sound.value = false;
    make();
    await t.pump();
    audio.play(Sfx.correct);
    expect(backend.sfx, isEmpty);
    expect(backend.music, MusicTrack.menu);
  });

  testWidgets('Music off stops the loop; on starts it again', (t) async {
    make();
    await t.pump();
    music.value = false;
    await t.pump();
    expect(backend.music, isNull);
    audio.onRoute(AppRoutes.game);
    await t.pump();
    expect(backend.music, isNull);
    music.value = true;
    await t.pump();
    expect(backend.music, MusicTrack.game);
  });

  testWidgets('pauses in the background and resumes', (t) async {
    make();
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await t.pump();
    expect(backend.paused, isTrue);
    audio.play(Sfx.tap);
    expect(backend.sfx, isEmpty, reason: 'silent in the background');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(backend.paused, isFalse);
  });

  testWidgets('retries music after a refused start (browser autoplay)', (
    t,
  ) async {
    final blocked = _BlockedBackend();
    make(blocked);
    await t.pump();
    expect(blocked.music, isNull);
    blocked.allow = true;
    audio.play(Sfx.tap); // first user tap
    await t.pump();
    expect(blocked.music, MusicTrack.menu);
    expect(blocked.attempts, 2);
  });

  testWidgets('Sounds.play is silent without audio set up', (t) async {
    make();
    Sounds.play(Sfx.coin);
    expect(backend.sfx, isEmpty);
    Get.put<AudioController>(audio);
    Sounds.play(Sfx.coin);
    expect(backend.sfx, [Sfx.coin]);
    Get.reset();
  });

  test('music is on by default', () {
    expect(AppSettingsController().musicEnabled.value, isTrue);
  });

  test('every sound has a bundled asset', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- assets/audio/'));
    for (final asset in [
      for (final s in Sfx.values) s.asset,
      for (final m in MusicTrack.values) m.asset,
    ]) {
      expect(File('assets/$asset').existsSync(), isTrue, reason: asset);
    }
  });
}
