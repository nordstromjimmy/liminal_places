import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/scene_model.dart';
import '../painters/noise_painter.dart';
import '../services/audio_service.dart';
import '../services/scene_service.dart';
import '../services/xp_service.dart';
import '../utils/color_filters.dart';
import '../widgets/ready_pill.dart';
import 'summary_screen.dart';

class SceneScreen extends StatefulWidget {
  const SceneScreen({super.key});

  @override
  State<SceneScreen> createState() => _SceneScreenState();
}

class _SceneScreenState extends State<SceneScreen>
    with SingleTickerProviderStateMixin {
  static const _leaveButtonDelay = Duration(seconds: 10);

  final _sceneService = SceneService();
  final _xpService = XpService();
  final _audio = AudioService();

  late final AnimationController _controller;

  double _sceneOpacity = 0.0;
  bool _isLeaving = false;

  final _rand = math.Random();
  Timer? _leaveTimer;
  Timer? _autoBreathTimer;

  Scene? _currentScene;
  DateTime? _enteredAt;

  bool _showLeave = false;
  double _breath = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat(reverse: true);

    _startSession();
  }

  Future<void> _startSession() async {
    final scene = _sceneService.getRandomScene();
    if (!mounted) return;

    // Reset session state
    setState(() {
      _currentScene = scene;
      _enteredAt = DateTime.now();
      _showLeave = false;
      _breath = 0.0;
      _sceneOpacity = 0.0; // start invisible
      _isLeaving = false;
    });

    // Preload the image so overlays don't "show first"
    try {
      await precacheImage(AssetImage(scene.imagePath), context);
    } catch (_) {
      // If precache fails, still continue
    }
    if (!mounted) return;

    // Now fade the whole place in
    setState(() => _sceneOpacity = 1.0);

    // Start ambient slightly after the image begins fading in (feels calmer)
    await Future.delayed(const Duration(milliseconds: 350));
    await _audio.startAmbient(
      targetVolume: 0.22,
      fadeDuration: const Duration(milliseconds: 1200),
    );

    // Show "leave" after some time
    _leaveTimer?.cancel();
    _leaveTimer = Timer(_leaveButtonDelay, () {
      if (!mounted) return;
      setState(() => _showLeave = true);
    });

    // Schedule automatic breath events
    _scheduleNextBreath();
  }

  void _scheduleNextBreath() {
    _autoBreathTimer?.cancel();
    if (_isLeaving) return;

    final nextSeconds = 12 + _rand.nextInt(25); // 12..36s
    _autoBreathTimer = Timer(Duration(seconds: nextSeconds), () async {
      if (!mounted || _isLeaving) return;

      setState(() => _breath = 0.18);
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted || _isLeaving) return;
      setState(() => _breath = 0.0);

      if (_rand.nextDouble() < 0.45) {
        await _audio.playRandomCue(volume: 0.28);
      }

      _scheduleNextBreath();
    });
  }

  bool _isNight(DateTime now) {
    final h = now.hour;
    return (h >= 20 || h < 6);
  }

  Future<void> _leave() async {
    if (_isLeaving) return; // prevent double tap
    _isLeaving = true;

    final enteredAt = _enteredAt ?? DateTime.now();
    final secondsSpent = DateTime.now().difference(enteredAt).inSeconds;

    // Start visual fade out immediately
    if (!mounted) return;

    setState(() {
      _showLeave = false; // hide the pill while leaving
      _sceneOpacity = 0.0; // fade out the place
    });

    // Fade audio out in parallel
    await _audio.fadeOutAndStopAmbient(
      duration: const Duration(milliseconds: 900),
    );

    // Ensure opacity animation completes (match AnimatedOpacity duration)
    await Future.delayed(const Duration(milliseconds: 900));

    _autoBreathTimer?.cancel();
    _leaveTimer?.cancel();

    final result = await _xpService.commitSession(secondsSpent: secondsSpent);
    if (!mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SummaryScreen(
          secondsSpent: result.secondsSpent,
          sessionResult: result,
          scene: _currentScene!,
        ),
      ),
    );
    _isLeaving = false;
  }

  @override
  void dispose() {
    _autoBreathTimer?.cancel();
    _leaveTimer?.cancel();
    _controller.dispose();
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _currentScene;
    final now = DateTime.now();
    final isNight = _isNight(now);

    // Day/night grading
    final double darkness = isNight ? 0.55 : 0.08;
    final double desat = isNight ? 0.25 : 0.05;
    final double cool = isNight ? 0.10 : 0.00;

    return Scaffold(
      body: scene == null
          ? const Center(child: CircularProgressIndicator())
          : AnimatedOpacity(
              opacity: _sceneOpacity,
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Scene image with slow drift/zoom
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final t = _controller.value;

                      final zoom = 1.03 + (0.015 * t);
                      final dx = (t - 0.5) * 18;
                      final dy = math.sin(t * math.pi) * 8;

                      return Transform.translate(
                        offset: Offset(dx, dy),
                        child: Transform.scale(
                          scale: zoom,
                          child: Image.asset(
                            scene.imagePath,
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      );
                    },
                  ),

                  // Vignette
                  IgnorePointer(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(0, 0.1),
                          radius: 1.05,
                          colors: [Colors.transparent, Colors.black38],
                          stops: [0.55, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Desaturation
                  IgnorePointer(
                    child: ColorFiltered(
                      colorFilter: ColorFilter.matrix(
                        saturationMatrix(1.0 - desat),
                      ),
                      child: Container(color: Colors.transparent),
                    ),
                  ),

                  // Cool tint at night
                  IgnorePointer(
                    child: Container(color: Color.fromRGBO(30, 60, 120, cool)),
                  ),

                  // Darkness overlay (reduced by "breath")
                  IgnorePointer(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeOut,
                      color: Colors.black.withValues(
                        alpha: (darkness - _breath).clamp(0.0, 0.9),
                      ),
                    ),
                  ),

                  // Grain/noise overlay (changes daily)
                  IgnorePointer(
                    child: Opacity(
                      opacity: 0.06,
                      child: CustomPaint(painter: NoisePainter(seed: now.day)),
                    ),
                  ),

                  // Leave pill
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 36,
                    child: Center(
                      child: IgnorePointer(
                        ignoring: !_showLeave,
                        child: AnimatedOpacity(
                          opacity: _showLeave ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          child: AnimatedSlide(
                            offset: _showLeave
                                ? Offset.zero
                                : const Offset(0, 0.15),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutCubic,
                            child: ReadyPill(
                              onPressed: _leave,
                              text: 'Tap to leave this place',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
