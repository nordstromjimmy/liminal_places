import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/scene_model.dart';
import '../services/scene_service.dart';
import '../services/xp_service.dart';
import 'start_screen.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({
    super.key,
    required this.secondsSpent,
    required this.sessionResult,
    required this.scene,
  });

  final int secondsSpent;
  final SessionResult sessionResult;
  final Scene scene;

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _glowController;
  late AnimationController _xpController;
  late AnimationController _progressController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _glowAnimation;
  late Animation<int> _xpAnimation;
  late Animation<double> _progressAnimation;

  late Scene _currentScene;

  @override
  void initState() {
    super.initState();
    _currentScene = widget.scene;

    // Gentle fade-in
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    // Subtle breathing glow
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat(reverse: true);
    _glowAnimation = CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    );

    // XP count-up animation
    _xpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _xpAnimation = IntTween(
      begin: 0,
      end: widget.sessionResult.xpEarned,
    ).animate(CurvedAnimation(parent: _xpController, curve: Curves.easeOut));

    // Progress bar fill animation
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _progressAnimation =
        Tween<double>(
          begin: widget.sessionResult.oldLevelProgress.progress,
          end: widget.sessionResult.newLevelProgress.progress,
        ).animate(
          CurvedAnimation(
            parent: _progressController,
            curve: Curves.easeOutCubic,
          ),
        );

    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        _xpController.forward();
        _progressController.forward();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _glowController.dispose();
    _xpController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) {
      return '$seconds sec';
    } else if (seconds < 3600) {
      final minutes = seconds ~/ 60;
      final remainingSeconds = seconds % 60;
      if (remainingSeconds == 0) {
        return '$minutes min';
      }
      return '$minutes min $remainingSeconds sec';
    } else {
      final hours = seconds ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      if (minutes == 0) {
        return '$hours hr';
      }
      return '$hours hr $minutes min';
    }
  }

  Future<void> _toggleFavorite() async {
    await SceneService().toggleFavorite(_currentScene.id);
    if (!mounted) return;
    setState(() {
      _currentScene = SceneService().getSceneById(_currentScene.id)!;
    });
  }

  @override
  Widget build(BuildContext context) {
    final newProgress = widget.sessionResult.newLevelProgress;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          Container(color: const Color(0xFF0a0a0a)),

          // Subtle gradient
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 1.0,
                  colors: [Colors.white.withOpacity(0.03), Colors.transparent],
                ),
              ),
            ),
          ),

          // Gentle vignette
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.9,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.25)],
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 40),

                      // Duration stayed
                      Text(
                        'You remained',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withOpacity(0.5),
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w300,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _formatDuration(widget.secondsSpent),
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              color: Colors.white.withOpacity(0.95),
                              fontWeight: FontWeight.w300,
                              letterSpacing: 1.0,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'in this place.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withOpacity(0.5),
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w300,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),

                      // Scene info card
                      Container(
                        constraints: const BoxConstraints(maxWidth: 320),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.08),
                            width: 1,
                          ),
                          color: Colors.white.withOpacity(0.03),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Scene thumbnail
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                _currentScene.imagePath,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Scene info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _currentScene.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Colors.white.withOpacity(0.9),
                                          fontWeight: FontWeight.w400,
                                          letterSpacing: 0.3,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _currentScene.description,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Colors.white.withOpacity(0.5),
                                          fontSize: 12,
                                          height: 1.4,
                                          letterSpacing: 0.2,
                                        ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  // Author credit
                                  if (_currentScene.author != null)
                                    Text(
                                      'Photo by ${_currentScene.author}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.white.withOpacity(
                                              0.35,
                                            ),
                                            fontSize: 10,
                                            letterSpacing: 0.3,
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                ],
                              ),
                            ),
                            // Favorite button
                            IconButton(
                              onPressed: _toggleFavorite,
                              icon: Icon(
                                _currentScene.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: _currentScene.isFavorite
                                    ? Colors.white.withOpacity(0.9)
                                    : Colors.white.withOpacity(0.5),
                                size: 20,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Level & Progress section
                      AnimatedBuilder(
                        animation: _glowAnimation,
                        builder: (context, child) {
                          return Container(
                            constraints: const BoxConstraints(maxWidth: 180),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(
                                    0.04 + (_glowAnimation.value * 0.03),
                                  ),
                                  blurRadius: 16 + (_glowAnimation.value * 8),
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: child,
                          );
                        },
                        child: Column(
                          children: [
                            // XP earned
                            AnimatedBuilder(
                              animation: _xpAnimation,
                              builder: (context, child) {
                                return Text(
                                  '+${_xpAnimation.value} xp',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(
                                        color: Colors.white.withOpacity(0.9),
                                        fontWeight: FontWeight.w300,
                                        letterSpacing: 0.5,
                                      ),
                                );
                              },
                            ),

                            const SizedBox(height: 20),

                            // Level indicator
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Level',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Colors.white.withOpacity(0.5),
                                        letterSpacing: 0.8,
                                        fontWeight: FontWeight.w300,
                                      ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${newProgress.currentLevel}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color: Colors.white.withOpacity(0.95),
                                        fontWeight: FontWeight.w300,
                                        letterSpacing: 0.5,
                                      ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Progress bar
                            AnimatedBuilder(
                              animation: _progressAnimation,
                              builder: (context, child) {
                                return Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.08),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Stack(
                                          children: [
                                            FractionallySizedBox(
                                              widthFactor:
                                                  _progressAnimation.value,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      Colors.white.withOpacity(
                                                        0.6,
                                                      ),
                                                      Colors.white.withOpacity(
                                                        0.4,
                                                      ),
                                                    ],
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.white
                                                          .withOpacity(0.3),
                                                      blurRadius: 8,
                                                      spreadRadius: 0,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      '${newProgress.xpInCurrentLevel} / ${newProgress.xpNeededForNextLevel} to Level ${newProgress.currentLevel + 1}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.white.withOpacity(
                                              0.45,
                                            ),
                                            letterSpacing: 0.3,
                                            fontSize: 12,
                                          ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 64),

                      // Return button
                      FilledButton(
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            PageRouteBuilder(
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      const StartScreen(),
                              transitionDuration: const Duration(
                                milliseconds: 800,
                              ),
                              reverseTransitionDuration: const Duration(
                                milliseconds: 600,
                              ),
                              transitionsBuilder:
                                  (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return FadeTransition(
                                      opacity: CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOut,
                                      ),
                                      child: child,
                                    );
                                  },
                            ),
                            (route) => false,
                          );
                        },
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          backgroundColor: Colors.white.withOpacity(0.12),
                          foregroundColor: Colors.white.withOpacity(0.95),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                            side: BorderSide(
                              color: Colors.white.withOpacity(0.15),
                              width: 1,
                            ),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Home',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Close app option (subtle)
                      TextButton(
                        onPressed: () => SystemNavigator.pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white.withOpacity(0.4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Close App',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
