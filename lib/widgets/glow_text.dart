import 'package:flutter/material.dart';

/// Text with an animated soft outer glow using Stack + blur.
class GlowText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Color glowColor;
  final double glowRadius;
  final Duration pulseDuration;

  const GlowText({
    super.key,
    required this.text,
    required this.style,
    required this.glowColor,
    this.glowRadius = 12,
    this.pulseDuration = const Duration(milliseconds: 1500),
  });

  @override
  State<GlowText> createState() => _GlowTextState();
}

class _GlowTextState extends State<GlowText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.pulseDuration)
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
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
      animation: _glow,
      builder: (_, __) => Stack(
        children: [
          // Glow layer
          Text(
            widget.text,
            style: widget.style.copyWith(
              foreground: Paint()
                ..maskFilter = MaskFilter.blur(
                  BlurStyle.normal,
                  widget.glowRadius * _glow.value,
                )
                ..color = widget.glowColor.withValues(alpha: 0.7 * _glow.value),
            ),
          ),
          // Actual text on top
          Text(widget.text, style: widget.style),
        ],
      ),
    );
  }
}
