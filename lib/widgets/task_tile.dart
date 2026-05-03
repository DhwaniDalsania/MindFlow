import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/task_model.dart';
import '../models/app_theme.dart';
import 'journal_card.dart';
import 'shimmer_badge.dart';

class TaskTile extends StatefulWidget {
  final TaskModel task;
  final int index;
  final bool isCompleted;
  final VoidCallback onToggle;

  const TaskTile({
    super.key,
    required this.task,
    required this.index,
    required this.isCompleted,
    required this.onToggle,
  });

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> with TickerProviderStateMixin {
  late final AnimationController _checkCtrl;
  late final AnimationController _burstCtrl;
  late final Animation<double> _checkScale;
  late final Animation<double> _burstScale;
  late final Animation<double> _burstOpacity;
  final List<_Particle> _particles = [];
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _checkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _checkScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.15), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _checkCtrl, curve: Curves.easeOut));

    _burstCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _burstScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _burstCtrl, curve: Curves.easeOutCubic),
    );
    _burstOpacity = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _burstCtrl, curve: Curves.easeIn),
    );

    if (widget.isCompleted) _checkCtrl.value = 1.0;
  }

  @override
  void didUpdateWidget(TaskTile old) {
    super.didUpdateWidget(old);
    if (widget.isCompleted && !old.isCompleted) {
      _checkCtrl.forward(from: 0);
      _triggerBurst();
    } else if (!widget.isCompleted && old.isCompleted) {
      _checkCtrl.reverse();
    }
  }

  void _triggerBurst() {
    _particles.clear();
    for (int i = 0; i < 12; i++) {
      _particles.add(_Particle(_random));
    }
    _burstCtrl.forward(from: 0);
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
    _burstCtrl.dispose();
    super.dispose();
  }

  Color get _checkColor => AppTheme.primary;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(widget.task.priority);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 400),
      opacity: widget.isCompleted ? 0.65 : 1.0,
      child: JournalCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Stack(
          children: [
            Row(
              children: [
                // Custom animated checkbox
                GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    widget.onToggle();
                  },
                  child: AnimatedBuilder(
                    animation: _checkCtrl,
                    builder: (_, __) => Transform.scale(
                      scale: _checkScale.value,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.isCompleted
                              ? _checkColor.withValues(alpha: 0.15)
                              : Colors.transparent,
                          border: Border.all(
                            color: widget.isCompleted
                                ? _checkColor
                                : AppTheme.textMuted.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                          boxShadow: widget.isCompleted
                              ? [
                                  BoxShadow(
                                    color: _checkColor.withValues(alpha: 0.3),
                                    blurRadius: 10,
                                  ),
                                ]
                              : [],
                        ),
                        child: widget.isCompleted
                            ? Icon(Icons.star, color: _checkColor, size: 14)
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Task index (Roman numeral)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _toRoman(widget.index + 1),
                      style: AppTheme.headerStyle.copyWith(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Task title with animated strikethrough
                Expanded(
                  child: Text(
                    widget.task.title,
                    style: AppTheme.bodyStyle.copyWith(
                      color: widget.isCompleted
                          ? AppTheme.textMuted
                          : AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      decoration: widget.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: _checkColor.withValues(alpha: 0.7),
                      decorationThickness: 1.5,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Shimmer priority badge
                ShimmerBadge.fromPriority(widget.task.priority),
              ],
            ),

            // Particle burst overlay (Sparkles)
            if (_particles.isNotEmpty)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _burstCtrl,
                  builder: (_, __) => CustomPaint(
                    painter: _BurstPainter(
                      _particles,
                      _burstScale.value,
                      _burstOpacity.value,
                      color,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ).animate(delay: Duration(milliseconds: 80 * widget.index)).fadeIn().slideX(
          begin: 0.1,
          curve: Curves.easeOutCubic,
        );
  }

  String _toRoman(int number) {
    if (number < 1 || number > 3999) return number.toString();
    const roman = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'];
    if (number <= 10) return roman[number - 1];
    return number.toString(); // Fallback for larger numbers
  }
}

class _Particle {
  final double angle;
  final double speed;
  final double size;

  _Particle(Random r)
      : angle = r.nextDouble() * 2 * pi,
        speed = 25 + r.nextDouble() * 35,
        size = 1.5 + r.nextDouble() * 2.5;
}

class _BurstPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final double opacity;
  final Color color;

  _BurstPainter(this.particles, this.progress, this.opacity, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(30, size.height / 2); // near checkbox
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final dist = p.speed * progress;
      final dx = center.dx + dist * cos(p.angle);
      final dy = center.dy + dist * sin(p.angle);
      paint.color = Colors.white.withValues(alpha: opacity * 0.9);
      
      // Draw diamond-like sparkle
      final path = Path()
        ..moveTo(dx, dy - p.size)
        ..lineTo(dx + p.size / 2, dy)
        ..lineTo(dx, dy + p.size)
        ..lineTo(dx - p.size / 2, dy)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) =>
      old.progress != progress || old.opacity != opacity;
}
