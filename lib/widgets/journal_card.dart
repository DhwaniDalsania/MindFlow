import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_theme.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

class JournalCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Offset tilt;

  const JournalCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.tilt = Offset.zero,
  });

  @override
  State<JournalCard> createState() => _JournalCardState();
}

class _JournalCardState extends State<JournalCard> with SingleTickerProviderStateMixin {
  late final AnimationController _tapCtrl;
  late final Animation<double> _tapScale;
  bool _lifted = false;

  @override
  void initState() {
    super.initState();
    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _tapScale = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _tapCtrl, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    debugPrint('JournalCard: _handleTap called');
    _tapCtrl.forward(from: 0).then((_) => _tapCtrl.reverse());
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    // Gyroscope tilt: shift ±3°
    final tiltX = widget.tilt.dx * 0.052; // roughly 3 degrees in radians
    final tiltY = widget.tilt.dy * 0.052;

    return AnimatedBuilder(
      animation: _tapScale,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(-tiltY)
            ..rotateY(tiltX)
            ..scaleByVector3(Vector3(_tapScale.value, _tapScale.value, 1.0)),
          child: GestureDetector(
            onTap: _handleTap,
            onLongPress: () => setState(() => _lifted = true),
            onLongPressEnd: (_) => setState(() => _lifted = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              transform: _lifted
                  ? (Matrix4.identity()..translateByVector3(Vector3(0.0, -8.0, 0.0)))
                  : Matrix4.identity(),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: _lifted || _tapCtrl.value > 0.5 ? 0.3 : 0.08),
                    blurRadius: _lifted ? 50 : (30 + _tapCtrl.value * 20),
                    offset: Offset(0, _lifted ? 16 : (8 + _tapCtrl.value * 8)),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    // Paper texture noise
                    Positioned.fill(
                      child: CustomPaint(painter: _PaperTexturePainter()),
                    ),
                    
                    // Specular Highlight (white gradient, top edge)
                    // Moves based on gyroscope tilt
                    Positioned(
                      top: 0, left: 0, right: 0,
                      child: Container(
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment(-1.0 + widget.tilt.dx, -1.0),
                            end: Alignment(1.0 + widget.tilt.dx, 1.0),
                            colors: [
                              Colors.white.withValues(alpha: 0.1 + widget.tilt.dy.abs() * 0.1),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Top edge gold line
                    Positioned(
                      top: 0, left: 0, right: 0,
                      child: Container(
                        height: 1.5,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppTheme.primary.withValues(alpha: 0.6),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Content
                    Padding(
                      padding: widget.padding ?? const EdgeInsets.all(20),
                      child: widget.child,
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

class _PaperTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);
    final paint = Paint()
      ..color = AppTheme.secondary.withValues(alpha: 0.03)
      ..style = PaintingStyle.fill;
      
    for (int i = 0; i < (size.width * size.height * 0.05).toInt(); i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
