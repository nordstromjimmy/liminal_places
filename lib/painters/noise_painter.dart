import 'dart:math' as math;
import 'package:flutter/material.dart';

class NoisePainter extends CustomPainter {
  NoisePainter({required this.seed});
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final rand = math.Random(seed);

    final count = (size.width * size.height / 18000)
        .clamp(120.0, 600.0)
        .toInt();
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final a = rand.nextDouble() * 0.6;
      paint.color = Colors.white.withOpacity(a);
      canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant NoisePainter oldDelegate) =>
      oldDelegate.seed != seed;
}
