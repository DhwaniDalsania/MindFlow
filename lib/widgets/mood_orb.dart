import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_theme.dart';

class MoodOrb extends StatefulWidget {
  final String? detectedMood;
  final int textLength;
  final Offset tilt; // Accept tilt from ParallaxProvider

  final bool isStormMode;

  const MoodOrb({
    super.key,
    this.detectedMood,
    required this.textLength,
    this.tilt = Offset.zero,
    this.isStormMode = false,
  });

  @override
  State<MoodOrb> createState() => _MoodOrbState();
}

class _MoodOrbState extends State<MoodOrb> with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AnimationController _rotateCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void didUpdateWidget(MoodOrb old) {
    super.didUpdateWidget(old);
    // Faster pulse when typing
    final duration = max(800, 3000 - (widget.textLength * 10)).toInt();
    if (_pulseCtrl.duration?.inMilliseconds != duration) {
      _pulseCtrl.duration = Duration(milliseconds: duration);
      if (_pulseCtrl.isAnimating) _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _rotateCtrl.dispose();
    super.dispose();
  }

  Color get _orbColor {
    if (widget.isStormMode) return AppTheme.stormElectric;
    switch (widget.detectedMood?.toLowerCase()) {
      case 'calm':
        return const Color(0xFF60A5FA);
      case 'stressed':
        return AppTheme.highlight;
      case 'overwhelmed':
        return const Color(0xFFF87171);
      case 'motivated':
      default:
        return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseCtrl, _rotateCtrl]),
      builder: (context, _) {
        final pulseVal = widget.isStormMode 
            ? (sin(DateTime.now().millisecondsSinceEpoch * 0.015) + 1) / 2
            : _pulseCtrl.value;
            
        final scale = 1.0 + (pulseVal * (widget.isStormMode ? 0.2 : 0.08));
        final color = _orbColor;

        // Orb responds to gyroscope: tilts and shifts position ±15px
        final shiftX = widget.tilt.dx * 15;
        final shiftY = widget.tilt.dy * 15;

        // Outer glow ring stretches slightly in tilt direction (asymmetric BoxShadow)
        final glowOffset = Offset(widget.tilt.dx * 10, widget.tilt.dy * 10);

        return Transform.translate(
          offset: Offset(shiftX, shiftY),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  // Asymmetric Outer glow
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 40 + (_pulseCtrl.value * 20),
                    spreadRadius: 5 + (_pulseCtrl.value * 10),
                    offset: glowOffset,
                  ),
                  // Inner tight glow
                  BoxShadow(
                    color: color.withValues(alpha: 0.8),
                    blurRadius: 15,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: ClipOval(
                child: Stack(
                  children: [
                    Container(color: color.withValues(alpha: 0.5)),
                    
                    // Rotating inner gradient influenced by tilt
                    Transform.rotate(
                      angle: _rotateCtrl.value * 2 * pi,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: SweepGradient(
                            center: Alignment.center,
                            colors: [
                              color.withValues(alpha: 0.2),
                              Colors.white.withValues(alpha: 0.6),
                              color.withValues(alpha: 0.2),
                              color.withValues(alpha: 0.8),
                              color.withValues(alpha: 0.2),
                            ],
                            stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
                          ),
                        ),
                      ),
                    ),

                    CustomPaint(
                      painter: _OrbNoisePainter(),
                      size: const Size(120, 120),
                    ),

                    // Inner rim highlight - shifts slightly with tilt
                    Positioned.fill(
                      child: Transform.translate(
                        offset: Offset(-widget.tilt.dx * 4, -widget.tilt.dy * 4),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OrbNoisePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
      
    for (int i = 0; i < 400; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final dx = x - size.width / 2;
      final dy = y - size.height / 2;
      if (dx * dx + dy * dy <= (size.width / 2) * (size.width / 2)) {
        canvas.drawRect(Rect.fromLTWH(x, y, 1.2, 1.2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
