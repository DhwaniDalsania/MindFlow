import 'dart:math';
import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/app_theme.dart';

class ConstellationMap extends StatefulWidget {
  final List<TaskModel> tasks;
  final List<bool> completedTasks;
  final double width;
  final double height;
  final Offset tilt;
  final double scrollOffset;

  const ConstellationMap({
    super.key,
    required this.tasks,
    required this.completedTasks,
    this.width = double.infinity,
    this.height = 160,
    this.tilt = Offset.zero,
    this.scrollOffset = 0,
  });

  @override
  State<ConstellationMap> createState() => _ConstellationMapState();
}

class _ConstellationMapState extends State<ConstellationMap> with SingleTickerProviderStateMixin {
  late final AnimationController _twinkleCtrl;
  final List<double> _phaseOffsets = [];
  final _random = Random(42);

  @override
  void initState() {
    super.initState();
    _twinkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    for (int i = 0; i < 50; i++) { // enough for most task lists
      _phaseOffsets.add(_random.nextDouble() * pi * 2);
    }
  }

  @override
  void dispose() {
    _twinkleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: AppTheme.bgDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AnimatedBuilder(
          animation: _twinkleCtrl,
          builder: (context, _) {
            return CustomPaint(
              painter: _ConstellationPainter(
                tasks: widget.tasks,
                completedTasks: widget.completedTasks,
                tilt: widget.tilt,
                time: _twinkleCtrl.value * pi * 2,
                phaseOffsets: _phaseOffsets,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ConstellationPainter extends CustomPainter {
  final List<TaskModel> tasks;
  final List<bool> completedTasks;
  final Offset tilt;
  final double time;
  final List<double> phaseOffsets;

  _ConstellationPainter({
    required this.tasks,
    required this.completedTasks,
    required this.tilt,
    required this.time,
    required this.phaseOffsets,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (tasks.isEmpty) return;

    final random = Random(42);
    final points = <Offset>[];
    
    // Parallax shift for the whole map
    // Revealing hidden stars at edges: ±15px tilt shift
    final tiltShiftX = tilt.dx * 15.0;
    final tiltShiftY = tilt.dy * 15.0;
    
    // Constellation dots remain static within the container

    for (int i = 0; i < tasks.length; i++) {
      final segmentWidth = size.width / tasks.length;
      final baseX = segmentWidth * i + segmentWidth / 2;
      
      final x = baseX + (random.nextDouble() - 0.5) * segmentWidth * 0.6 + tiltShiftX;
      final y = size.height * 0.3 + random.nextDouble() * size.height * 0.4 + tiltShiftY;
      
      points.add(Offset(x, y));
    }

    // Draw connecting lines
    final linePaint = Paint()
      ..color = AppTheme.primary.withValues(alpha: 0.1)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length - 1; i++) {
      // Only draw if within bounds
      canvas.drawLine(points[i], points[i + 1], linePaint);
    }

    // Draw stars
    for (int i = 0; i < points.length; i++) {
      final task = tasks[i];
      final isCompleted = completedTasks[i];
      
      // Twinkle independently
      final twinkle = sin(time * 1.5 + phaseOffsets[i]);
      final twinkleFactor = 0.8 + twinkle * 0.2;

      double starSize = 3.0;
      double glowOpacity = 0.2;
      
      if (task.priority.toLowerCase() == 'high') {
        starSize = 5.0;
        glowOpacity = 0.5;
      } else if (task.priority.toLowerCase() == 'medium') {
        starSize = 4.0;
        glowOpacity = 0.3;
      }

      if (isCompleted) {
        starSize *= 1.4;
        glowOpacity = 0.7;
      }

      final color = isCompleted ? AppTheme.primary : AppTheme.secondary;

      // Glow
      canvas.drawCircle(
        points[i],
        starSize * 3 * twinkleFactor,
        Paint()
          ..color = color.withValues(alpha: glowOpacity * twinkleFactor)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );

      // Core
      canvas.drawCircle(
        points[i],
        starSize * twinkleFactor,
        Paint()..color = isCompleted ? Colors.white : color,
      );
    }
  }

  @override
  bool shouldRepaint(_ConstellationPainter old) => 
    old.time != time || 
    old.tilt != tilt || 
    old.completedTasks != completedTasks;
}
