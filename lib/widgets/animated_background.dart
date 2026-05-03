import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_theme.dart';
import '../services/parallax_provider.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final bool isStormMode;
  const AnimatedBackground({
    super.key, 
    required this.child, 
    this.isStormMode = false,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late final AnimationController _ticker;
  late final AnimationController _shootingStarCtrl;
  
  final List<_Star> _deepStars = [];
  final List<_Star> _midStars = [];
  final List<_Star> _dustParticles = [];
  
  _ShootingStar? _shootingStar;
  final _random = Random(42);

  @override
  void initState() {
    super.initState();
    
    // Layer 0: Deep stars (150 total)
    for (int i = 0; i < 100; i++) {
      _deepStars.add(_Star.random(_random, 1.0));
    }
    // Layer 2: Mid stars (50 total)
    for (int i = 0; i < 50; i++) {
      _midStars.add(_Star.random(_random, 2.0));
    }
    // Layer 4: Dust particles (40 total)
    for (int i = 0; i < 40; i++) {
      _dustParticles.add(_Star.random(_random, 3.0, isDust: true));
    }

    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();

    _shootingStarCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _scheduleNextShootingStar();
  }

  void _scheduleNextShootingStar() {
    if (!mounted) return;
    final delay = 10000 + _random.nextInt(5000);
    Future.delayed(Duration(milliseconds: delay), () {
      if (!mounted) return;
      _fireShootingStar();
      _scheduleNextShootingStar();
    });
  }

  void _fireShootingStar() {
    final type = _random.nextInt(3);
    Color color;
    double speed;
    
    switch (type) {
      case 1: // Cyan streak
        color = const Color(0xFF22D3EE);
        speed = 0.8;
        break;
      case 2: // White slow comet
        color = Colors.white;
        speed = 0.4;
        break;
      default: // Gold micro-star
        color = AppTheme.primary;
        speed = 1.0;
        break;
    }

    final startX = 0.3 + _random.nextDouble() * 0.7;
    final startY = -0.2 + _random.nextDouble() * 0.3;
    
    _shootingStar = _ShootingStar(
      start: Offset(startX, startY),
      end: Offset(startX - 0.8, startY + 0.9),
      color: color,
      speed: speed,
    );
    
    _shootingStarCtrl.duration = Duration(milliseconds: (2500 / speed).round());
    _shootingStarCtrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _shootingStarCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // We assume ParallaxProvider is provided higher up or we use a global instance
    // For this implementation, we'll assume it's injected or we use a ListenableBuilder
    // on a shared instance. Let's assume we pass it down or find it.
    
    return RepaintBoundary(
      child: Stack(
        children: [
          Container(color: AppTheme.bgDark),
          
          // Background Layers 0, 1, 2, 4
          // We wrap in AnimatedBuilder to use the ticker for twinkling
          AnimatedBuilder(
            animation: _ticker,
            builder: (context, _) {
              // We'll look for the provider in the context
              // If not found, we use a default Offset.zero
              final parallax = _getParallax(context);
              
              return Stack(
                children: [
                  // Layer 0: Deep stars (0.05x scroll, ±8px tilt)
                  _buildParallaxLayer(
                    parallax,
                    scrollSpeed: 0.05,
                    tiltFactor: 8.0,
                    painter: _StarfieldPainter(
                      stars: _deepStars,
                      time: _ticker.value * (widget.isStormMode ? 400 : 100),
                      isStorm: widget.isStormMode,
                    ),
                  ),
                  
                  // Layer 1: Nebula blobs (0.15x scroll, ±20px tilt, rotate)
                  _buildParallaxLayer(
                    parallax,
                    scrollSpeed: 0.15,
                    tiltFactor: 20.0,
                    painter: _NebulaPainter(
                      scrollOffset: parallax.scrollOffset,
                      tilt: parallax.tilt,
                    ),
                  ),
                  
                  // Layer 2: Mid stars (0.25x scroll, ±12px tilt)
                  _buildParallaxLayer(
                    parallax,
                    scrollSpeed: 0.25,
                    tiltFactor: 12.0,
                    painter: _StarfieldPainter(
                      stars: _midStars,
                      time: _ticker.value * (widget.isStormMode ? 600 : 150),
                      isStorm: widget.isStormMode,
                    ),
                  ),
                  
                  // Layer 4: Dust particles (0.6x scroll, ±30px tilt)
                  _buildParallaxLayer(
                    parallax,
                    scrollSpeed: 0.6,
                    tiltFactor: 30.0,
                    painter: _StarfieldPainter(
                      stars: _dustParticles,
                      time: _ticker.value * 50,
                      isDust: true,
                    ),
                  ),
                  
                  // Layer 3: Shooting stars (0.4x scroll, ±15px tilt)
                  _buildParallaxLayer(
                    parallax,
                    scrollSpeed: 0.4,
                    tiltFactor: 15.0,
                    painter: _ShootingStarPainter(
                      star: _shootingStar,
                      progress: _shootingStarCtrl.value,
                    ),
                  ),
                ],
              );
            },
          ),

          // Vignette
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    Colors.transparent,
                    AppTheme.bgDark.withValues(alpha: 0.5),
                  ],
                  stops: const [0.6, 1.0],
                ),
              ),
            ),
          ),

          widget.child,
        ],
      ),
    );
  }

  Widget _buildParallaxLayer(
    ParallaxProvider parallax, {
    required double scrollSpeed,
    required double tiltFactor,
    required CustomPainter painter,
  }) {
    // Calculate horizontal and vertical shift based on tilt
    final tiltX = parallax.tilt.dx * tiltFactor;
    final tiltY = parallax.tilt.dy * tiltFactor;
    
    // Vertical shift based on scroll
    final scrollY = -parallax.scrollOffset * scrollSpeed;

    return Positioned.fill(
      child: Transform.translate(
        offset: Offset(tiltX, tiltY + scrollY),
        child: RepaintBoundary(
          child: CustomPaint(painter: painter),
        ),
      ),
    );
  }

  ParallaxProvider _getParallax(BuildContext context) {
    // This is a placeholder. In a real app, you'd use context.watch<ParallaxProvider>()
    // For now, I'll return a mock or expect it to be handled by the parent
    // Actually, I'll update home_screen.dart to provide it.
    try {
      // We'll assume a global access or similar for this demo
      // or we can use a basic implementation if context search fails
      return ParallaxProvider(); 
    } catch (_) {
      return ParallaxProvider();
    }
  }
}

class _Star {
  final double x;
  final double y;
  final double size;
  final double baseOpacity;
  final double twinkleSpeed;
  final double twinklePhase;
  final bool isDust;

  _Star({
    required this.x,
    required this.y,
    required this.size,
    required this.baseOpacity,
    required this.twinkleSpeed,
    required this.twinklePhase,
    this.isDust = false,
  });

  factory _Star.random(Random r, double baseSize, {bool isDust = false}) {
    return _Star(
      x: r.nextDouble(),
      y: r.nextDouble(),
      size: baseSize + r.nextDouble() * baseSize,
      baseOpacity: isDust ? 0.1 + r.nextDouble() * 0.2 : 0.3 + r.nextDouble() * 0.7,
      twinkleSpeed: 0.5 + r.nextDouble() * 1.5,
      twinklePhase: r.nextDouble() * pi * 2,
      isDust: isDust,
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  final List<_Star> stars;
  final double time;
  final bool isDust;
  final bool isStorm;

  _StarfieldPainter({
    required this.stars,
    required this.time,
    this.isDust = false,
    this.isStorm = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    
    for (final star in stars) {
      final x = star.x * size.width;
      final y = star.y * size.height;
      
      final twinkle = sin(time * star.twinkleSpeed + star.twinklePhase);
      final opacity = (star.baseOpacity + twinkle * 0.2).clamp(0.05, 1.0);
      
      if (isDust) {
        paint.color = AppTheme.secondary.withValues(alpha: opacity * (isStorm ? 0.8 : 0.4));
        canvas.drawCircle(Offset(x, y), star.size * (isStorm ? 1.5 : 1.0), paint);
      } else {
        paint.color = (isStorm ? AppTheme.stormElectric : Colors.white).withValues(alpha: opacity);
        canvas.drawCircle(Offset(x, y), (star.size / 2) * (isStorm ? 2.0 : 1.0), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StarfieldPainter old) => old.time != time;
}

class _NebulaPainter extends CustomPainter {
  final double scrollOffset;
  final Offset tilt;

  _NebulaPainter({required this.scrollOffset, required this.tilt});

  @override
  void paint(Canvas canvas, Size size) {
    final rotation = (scrollOffset / 100) * (pi / 180) * 0.5; // 0.5° per 100px
    
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(rotation);
    canvas.translate(-size.width / 2, -size.height / 2);

    // Purple blob
    _drawBlob(canvas, size, const Offset(0.8, 0.2), AppTheme.highlight.withValues(alpha: 0.12), size.width * 0.6);
    // Blue blob
    _drawBlob(canvas, size, const Offset(0.2, 0.8), const Color(0xFF3B82F6).withValues(alpha: 0.1), size.width * 0.7);
    // Gold blob
    _drawBlob(canvas, size, const Offset(0.5, 0.5), AppTheme.primary.withValues(alpha: 0.08), size.width * 0.5);
    
    canvas.restore();
  }

  void _drawBlob(Canvas canvas, Size size, Offset centerRatio, Color color, double radius) {
    final center = Offset(size.width * centerRatio.dx, size.height * centerRatio.dy);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_NebulaPainter old) => old.scrollOffset != scrollOffset || old.tilt != tilt;
}

class _ShootingStar {
  final Offset start;
  final Offset end;
  final Color color;
  final double speed;

  _ShootingStar({
    required this.start,
    required this.end,
    required this.color,
    required this.speed,
  });
}

class _ShootingStarPainter extends CustomPainter {
  final _ShootingStar? star;
  final double progress;

  _ShootingStarPainter({required this.star, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (star == null || progress <= 0 || progress >= 1) return;

    final startX = star!.start.dx * size.width;
    final startY = star!.start.dy * size.height;
    final endX = star!.end.dx * size.width;
    final endY = star!.end.dy * size.height;

    // 3D Perspective scaling: far (small) -> near (large) -> far (small)
    // We'll use a curve for the scale
    final perspectiveScale = sin(progress * pi) * 2.0 + 0.5;

    final currentX = startX + (endX - startX) * progress;
    final currentY = startY + (endY - startY) * progress;

    final tailLen = size.width * 0.25 * progress;
    final dx = endX - startX;
    final dy = endY - startY;
    final dist = sqrt(dx * dx + dy * dy);
    final tailX = currentX - (dx / dist) * tailLen;
    final tailY = currentY - (dy / dist) * tailLen;

    final paint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.transparent, star!.color.withValues(alpha: 0.8)],
      ).createShader(Rect.fromPoints(Offset(tailX, tailY), Offset(currentX, currentY)))
      ..strokeWidth = 1.0 * perspectiveScale
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(tailX, tailY), Offset(currentX, currentY), paint);
    
    // Star head glow
    canvas.drawCircle(
      Offset(currentX, currentY),
      2.0 * perspectiveScale,
      Paint()
        ..color = star!.color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * perspectiveScale),
    );
  }

  @override
  bool shouldRepaint(_ShootingStarPainter old) => old.progress != progress;
}
