import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_theme.dart';

/// Animated neural network loader — nodes + edges with electricity-flowing effect.
/// Replaces the old ThinkingLoader.
class NeuralLoader extends StatefulWidget {
  const NeuralLoader({super.key});

  @override
  State<NeuralLoader> createState() => _NeuralLoaderState();
}

class _NeuralLoaderState extends State<NeuralLoader>
    with TickerProviderStateMixin {
  late final AnimationController _flowCtrl;
  late final AnimationController _pulseCtrl;
  late final List<String> _messages;
  int _msgIndex = 0;

  @override
  void initState() {
    super.initState();
    _messages = [
      'Neural pathways activating...',
      'Mapping thought clusters...',
      'Synthesizing action nodes...',
      'Crystallizing your plan...',
    ];
    _flowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();

    _flowCtrl.addListener(() {
      final newIdx = (_flowCtrl.value * _messages.length).floor() %
          _messages.length;
      if (newIdx != _msgIndex && mounted) {
        setState(() => _msgIndex = newIdx);
      }
    });
  }

  @override
  void dispose() {
    _flowCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 160,
          height: 120,
          child: AnimatedBuilder(
            animation: _flowCtrl,
            builder: (_, __) => CustomPaint(
              painter: _NeuralPainter(_flowCtrl.value),
            ),
          ),
        ),
        const SizedBox(height: 28),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position:
                  Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
                      .animate(anim),
              child: child,
            ),
          ),
          child: Text(
            _messages[_msgIndex],
            key: ValueKey(_msgIndex),
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 13.5,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _NeuralPainter extends CustomPainter {
  final double progress;

  static const List<Offset> _nodePositions = [
    // Layer 1 (input)
    Offset(0.1, 0.2),
    Offset(0.1, 0.5),
    Offset(0.1, 0.8),
    // Layer 2 (hidden)
    Offset(0.45, 0.15),
    Offset(0.45, 0.42),
    Offset(0.45, 0.68),
    Offset(0.45, 0.9),
    // Layer 3 (output)
    Offset(0.85, 0.3),
    Offset(0.85, 0.7),
  ];

  // Edges as (from, to) node index pairs
  static const List<(int, int)> _edges = [
    (0, 3), (0, 4), (0, 5),
    (1, 3), (1, 4), (1, 5), (1, 6),
    (2, 4), (2, 5), (2, 6),
    (3, 7), (3, 8),
    (4, 7), (4, 8),
    (5, 7), (5, 8),
    (6, 8),
  ];

  _NeuralPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final edgePaint = Paint()
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Draw edges with animated electricity
    for (int i = 0; i < _edges.length; i++) {
      final (from, to) = _edges[i];
      final p1 = Offset(
        _nodePositions[from].dx * size.width,
        _nodePositions[from].dy * size.height,
      );
      final p2 = Offset(
        _nodePositions[to].dx * size.width,
        _nodePositions[to].dy * size.height,
      );

      // Edge phase offset
      final phase = (i / _edges.length + progress) % 1.0;
      final brightness = (sin(phase * 2 * pi) + 1) / 2;

      edgePaint.color = AppTheme.primary.withValues(alpha: 0.1 + brightness * 0.5);

      // Draw animated pulse dot along the edge
      canvas.drawLine(p1, p2, edgePaint);

      // Electricity particle traveling along the edge
      final t = (progress * 2 + i * 0.17) % 1.0;
      final px = p1.dx + (p2.dx - p1.dx) * t;
      final py = p1.dy + (p2.dy - p1.dy) * t;
      canvas.drawCircle(
        Offset(px, py),
        2.0,
        Paint()
          ..color = AppTheme.highlight.withValues(alpha: 0.9)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }

    // Draw nodes
    for (int i = 0; i < _nodePositions.length; i++) {
      final pos = Offset(
        _nodePositions[i].dx * size.width,
        _nodePositions[i].dy * size.height,
      );

      final phase = (i / _nodePositions.length + progress * 1.5) % 1.0;
      final glow = (sin(phase * 2 * pi) + 1) / 2;

      // Glow
      canvas.drawCircle(
        pos,
        7 + glow * 4,
        Paint()
          ..color = AppTheme.primary.withValues(alpha: 0.15 + glow * 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );

      // Node body
      canvas.drawCircle(
        pos,
        4.5,
        Paint()
          ..color = Color.lerp(
            AppTheme.primary.withValues(alpha: 0.4),
            AppTheme.highlight,
            glow,
          )!,
      );
    }
  }

  @override
  bool shouldRepaint(_NeuralPainter old) => old.progress != progress;
}
