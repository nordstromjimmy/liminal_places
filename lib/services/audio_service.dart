import 'dart:math' as math;
import 'package:just_audio/just_audio.dart';

class AudioService {
  final AudioPlayer _ambient = AudioPlayer();
  final AudioPlayer _cue = AudioPlayer();
  final math.Random _rand = math.Random();

  // You can change these later / make configurable
  String ambientAsset = 'assets/audio/meditation_001.mp3';
  List<String> cueAssets = const [
    'assets/audio/chime_1.mp3',
    'assets/audio/chime_2.mp3',
  ];

  bool _ambientReady = false;

  Future<void> startAmbient({
    double targetVolume = 0.25,
    Duration fadeDuration = const Duration(milliseconds: 1200),
  }) async {
    try {
      if (!_ambientReady) {
        await _ambient.setAsset(ambientAsset);
        await _ambient.setLoopMode(LoopMode.one);
        _ambientReady = true;
      }

      // Start silent
      await _ambient.setVolume(0.0);
      _ambient.play();

      // Fade in
      const steps = 20;
      final stepDuration = Duration(
        milliseconds: (fadeDuration.inMilliseconds / steps).round(),
      );
      final stepVol = targetVolume / steps;

      for (int i = 0; i < steps; i++) {
        final v = (stepVol * (i + 1)).clamp(0.0, targetVolume);
        await _ambient.setVolume(v);
        await Future.delayed(stepDuration);
      }
    } catch (_) {
      // Fail silently during development
    }
  }

  Future<void> stopAmbient() async {
    try {
      await _ambient.pause();
    } catch (_) {}
  }

  Future<void> playRandomCue({double volume = 0.35}) async {
    if (cueAssets.isEmpty) return;
    final asset = cueAssets[_rand.nextInt(cueAssets.length)];
    try {
      await _cue.setAsset(asset);
      await _cue.setVolume(volume);
      _cue.play();
    } catch (_) {
      // Fail silently if missing during early testing
    }
  }

  Future<void> fadeOutAndStopAmbient({
    Duration duration = const Duration(milliseconds: 900),
  }) async {
    try {
      // If nothing is playing, just stop.
      final currentVol = _ambient.volume;
      if (currentVol <= 0.001) {
        await _ambient.pause();
        return;
      }

      const steps = 18; // smooth enough without being heavy
      final stepDuration = Duration(
        milliseconds: (duration.inMilliseconds / steps).round(),
      );
      final stepVol = currentVol / steps;

      for (int i = 0; i < steps; i++) {
        final v = (currentVol - stepVol * (i + 1)).clamp(0.0, 1.0);
        await _ambient.setVolume(v);
        await Future.delayed(stepDuration);
      }

      await _ambient.pause();
      await _ambient.setVolume(currentVol); // reset for next session
    } catch (_) {
      // fail silently during early dev
    }
  }

  Future<void> dispose() async {
    await _ambient.dispose();
    await _cue.dispose();
  }
}
