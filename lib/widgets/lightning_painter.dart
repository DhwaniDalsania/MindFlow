import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_theme.dart';

class LightningPainter extends CustomPainter {
  final double opacity;
  final List<Offset> points;
  final Random random = Random();

  LightningPainter({required this.opacity, required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0 || points.isEmpty) return;

    final paintCore = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final paintGlow = Paint()
      ..color = AppTheme.stormElectric.withValues(alpha: opacity * 0.5)
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path();
    path.moveTo(points.first.dx, points.first.dy);
    
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, paintGlow);
    canvas.drawPath(path, paintCore);
    
    // Draw tiny branches
    if (opacity > 0.5) {
      for (int i = 1; i < points.length - 1; i += 3) {
        if (random.nextDouble() > 0.7) {
          _drawBranch(canvas, points[i], opacity * 0.6);
        }
      }
    }
  }

  void _drawBranch(Canvas canvas, Offset start, double branchOpacity) {
    final branchPaint = Paint()
      ..color = AppTheme.stormElectric.withValues(alpha: branchOpacity)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final end = start + Offset(random.nextDouble() * 40 - 20, random.nextDouble() * 30 + 10);
    canvas.drawLine(start, end, branchPaint);
  }

  @override
  bool shouldRepaint(covariant LightningPainter oldDelegate) => oldDelegate.opacity != opacity;
}
