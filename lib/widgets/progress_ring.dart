import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_theme.dart';

/// Circular progress ring showing completed/total tasks.
/// Uses CustomPainter with animated gradient fill.
class ProgressRing extends StatefulWidget {
  final int completed;
  final int total;
  final double size;

  const ProgressRing({
    super.key,
    required this.completed,
    required this.total,
    this.size = 72,
  });

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late Animation<double> _progress;
  double _prevTarget = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _updateAnimation(0);
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(ProgressRing old) {
    super.didUpdateWidget(old);
    if (old.completed != widget.completed || old.total != widget.total) {
      _prevTarget = _progress.value;
      _updateAnimation(_prevTarget);
      _ctrl
        ..reset()
        ..forward();
    }
  }

  void _updateAnimation(double from) {
    final target =
        widget.total == 0 ? 0.0 : widget.completed / widget.total;
    _progress = Tween<double>(begin: from, end: target).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (_, __) => SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _RingPainter(progress: _progress.value),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${widget.completed}',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
                Text(
                  'of ${widget.total}',
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;

  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - 10) / 2;
    final strokeWidth = 6.0;

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = AppTheme.primary.withValues(alpha: 0.2),
    );

    if (progress <= 0) return;

    // Gradient arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradientPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -pi / 2,
        endAngle: -pi / 2 + 2 * pi * progress,
        colors: [AppTheme.purple, AppTheme.pink, AppTheme.blue],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(rect);

    canvas.drawArc(
      rect,
      -pi / 2,
      2 * pi * progress,
      false,
      gradientPaint,
    );

    // Glow at the leading edge
    final angle = -pi / 2 + 2 * pi * progress;
    final dotX = center.dx + radius * cos(angle);
    final dotY = center.dy + radius * sin(angle);
    canvas.drawCircle(
      Offset(dotX, dotY),
      4,
      Paint()
        ..color = AppTheme.pink
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
