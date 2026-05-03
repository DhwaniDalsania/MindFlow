import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A small dot with a continuous breathing scale animation.
class PulsingDot extends StatelessWidget {
  final Color color;
  final double size;
  final Duration duration;
  final double minScale;
  final double maxScale;

  const PulsingDot({
    super.key,
    required this.color,
    this.size = 8,
    this.duration = const Duration(milliseconds: 900),
    this.minScale = 0.6,
    this.maxScale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.5),
            blurRadius: size * 0.8,
            spreadRadius: 0,
          ),
        ],
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(
          begin: minScale,
          end: maxScale,
          duration: duration,
          curve: Curves.easeInOut,
        );
  }
}
