import 'dart:math';
import 'package:flutter/material.dart';

/// A CustomPainter field of 20 tiny particles drifting upward.
class ParticleField extends StatefulWidget {
  final int count;
  final Color color;

  const ParticleField({
    super.key,
    this.count = 20,
    this.color = Colors.white,
  });

  @override
  State<ParticleField> createState() => _ParticleFieldState();
}

class _ParticleFieldState extends State<ParticleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Particle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _particles = List.generate(
      widget.count,
      (_) => _Particle(_random),
    );
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _ctrl.addListener(_updateParticles);
  }

  void _updateParticles() {
    for (final p in _particles) {
      p.update();
    }
    // No setState needed — CustomPainter is repainted by addListener
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => CustomPaint(
          painter: _ParticlePainter(_particles, widget.color),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Particle {
  final Random _random;
  double x = 0;
  double y = 0;
  double speed = 0;
  double size = 0;
  double opacity = 0;

  _Particle(this._random) {
    _reset(randomY: true);
  }

  void _reset({bool randomY = false}) {
    x = _random.nextDouble();
    y = randomY ? _random.nextDouble() : 1.0 + _random.nextDouble() * 0.1;
    speed = 0.0008 + _random.nextDouble() * 0.0012;
    size = 1.5 + _random.nextDouble() * 2.0;
    opacity = 0.15 + _random.nextDouble() * 0.35;
  }

  void update() {
    y -= speed;
    if (y < -0.02) _reset();
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final Color color;

  _ParticlePainter(this.particles, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final paint = Paint()
        ..color = color.withValues(alpha: p.opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.0);
      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}
