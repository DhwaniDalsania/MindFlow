import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/app_theme.dart';
import 'lightning_painter.dart';

class StormBackground extends StatefulWidget {
  final bool isActive;
  const StormBackground({super.key, required this.isActive});

  @override
  State<StormBackground> createState() => _StormBackgroundState();
}

class _StormBackgroundState extends State<StormBackground> with TickerProviderStateMixin {
  late final AnimationController _rotate1;
  late final AnimationController _rotate2;
  late final AnimationController _rotate3;
  
  double _lightningOpacity = 0.0;
  List<Offset> _lightningPoints = [];
  Timer? _lightningTimer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _rotate1 = AnimationController(vsync: this, duration: const Duration(minutes: 3))..repeat();
    _rotate2 = AnimationController(vsync: this, duration: const Duration(minutes: 2))..repeat();
    _rotate3 = AnimationController(vsync: this, duration: const Duration(milliseconds: 75000))..repeat();
    
    if (widget.isActive) _startLightning();
  }

  void _startLightning() {
    _lightningTimer?.cancel();
    _lightningTimer = Timer.periodic(Duration(seconds: _random.nextInt(3) + 2), (timer) {
      if (!mounted || !widget.isActive) return;
      _triggerLightning();
    });
  }

  void _triggerLightning() async {
    // Generate bolt points
    final startX = _random.nextDouble() * 400;
    List<Offset> points = [Offset(startX, 0)];
    double currentY = 0;
    double currentX = startX;
    
    while (currentY < 800) {
      currentY += _random.nextDouble() * 50 + 20;
      currentX += _random.nextDouble() * 60 - 30;
      points.add(Offset(currentX, currentY));
    }

    setState(() {
      _lightningPoints = points;
      _lightningOpacity = 1.0;
    });

    // Fade out
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) setState(() => _lightningOpacity = 0.0);
  }

  @override
  void didUpdateWidget(StormBackground old) {
    super.didUpdateWidget(old);
    if (widget.isActive && !old.isActive) {
      _startLightning();
    } else if (!widget.isActive && old.isActive) {
      _lightningTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _rotate1.dispose();
    _rotate2.dispose();
    _rotate3.dispose();
    _lightningTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Layer 1: Dark Crimson Clouds
        RotationTransition(
          turns: _rotate1,
          child: _buildCloudLayer(AppTheme.stormCrimson.withValues(alpha: 0.3), 1.5),
        ),
        // Layer 2: Deep Purple Storm
        RotationTransition(
          turns: _rotate2,
          child: _buildCloudLayer(AppTheme.stormPurple.withValues(alpha: 0.4), 1.2),
        ),
        // Layer 3: Electric Highlights
        RotationTransition(
          turns: _rotate3,
          child: _buildCloudLayer(AppTheme.stormElectric.withValues(alpha: 0.15), 1.0),
        ),
        
        // Lightning Bolts
        CustomPaint(
          painter: LightningPainter(
            opacity: _lightningOpacity,
            points: _lightningPoints,
          ),
          size: Size.infinite,
        ),
        
        // Edge Pulse
        if (widget.isActive)
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.stormCrimson.withValues(alpha: 0.3),
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.stormCrimson.withValues(alpha: 0.2),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .color(begin: Colors.transparent, end: AppTheme.stormCrimson.withValues(alpha: 0.1), duration: 1.seconds),
      ],
    );
  }

  Widget _buildCloudLayer(Color color, double scale) {
    return Transform.scale(
      scale: scale,
      child: CustomPaint(
        painter: _CloudPainter(color: color),
        size: const Size(600, 600),
      ),
    );
  }
}

class _CloudPainter extends CustomPainter {
  final Color color;
  _CloudPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);
      
    final random = Random(color.hashCode);
    for (int i = 0; i < 5; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 100 + 100;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
