import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/app_theme.dart';
import '../models/task_model.dart';

/// Animated mood scanner overlay for the text field.
/// Shows a sweeping scan line, pulsing border, and status pill.
class MoodScanner extends StatefulWidget {
  final bool isScanning;
  final String? detectedMood;
  final ToneMode? detectedTone;
  final bool isStormMode;
  final Widget child; // The text field to overlay

  const MoodScanner({
    super.key,
    required this.isScanning,
    required this.child,
    this.detectedMood,
    this.detectedTone,
    this.isStormMode = false,
  });

  @override
  State<MoodScanner> createState() => _MoodScannerState();
}

class _MoodScannerState extends State<MoodScanner>
    with TickerProviderStateMixin {
  late final AnimationController _scanCtrl;
  late final AnimationController _borderCtrl;
  late final Animation<double> _scanPos;
  late final Animation<Color?> _borderColor;

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _scanPos = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanCtrl, curve: Curves.easeInOut),
    );

    _borderCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _borderColor = ColorTween(
      begin: AppTheme.primary,
      end: AppTheme.secondary,
    ).animate(_borderCtrl);
  }

  @override
  void didUpdateWidget(MoodScanner old) {
    super.didUpdateWidget(old);
    if ((widget.isScanning || widget.isStormMode) && !(old.isScanning || old.isStormMode)) {
      _scanCtrl.repeat();
      _borderCtrl.repeat(reverse: true);
    } else if (!(widget.isScanning || widget.isStormMode) && (old.isScanning || old.isStormMode)) {
      _scanCtrl.stop();
      _borderCtrl.stop();
    }
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    _borderCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Animated border around child
        AnimatedBuilder(
          animation: _borderColor,
          builder: (_, child) => Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: (widget.isScanning || widget.isStormMode)
                  ? Border.all(
                      color: widget.isStormMode ? AppTheme.stormElectric : (_borderColor.value ?? AppTheme.primary),
                      width: 2.0,
                    )
                  : null,
            ),
            child: child,
          ),
          child: widget.child,
        ),

        // Scan line
        if (widget.isScanning)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: AnimatedBuilder(
                animation: _scanPos,
                builder: (_, __) => CustomPaint(
                  painter: _ScanLinePainter(_scanPos.value),
                ),
              ),
            ),
          ),

        // Status pill
        if (widget.isScanning || widget.detectedMood != null)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, 14),
                child: _buildPill(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPill() {
    final text = widget.isScanning
        ? '🔍 Reading your energy...'
        : widget.detectedTone != null
            ? 'Detected: ${widget.detectedMood} → ${widget.detectedTone!.emoji} ${widget.detectedTone!.label}'
            : '';

    if (text.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A0535),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isScanning
              ? AppTheme.primary.withValues(alpha: 0.6)
              : AppTheme.secondary.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.2),
            blurRadius: 12,
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: widget.isScanning ? AppTheme.primary : AppTheme.secondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.3);
  }
}

class _ScanLinePainter extends CustomPainter {
  final double progress;
  _ScanLinePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * progress;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          AppTheme.primary.withValues(alpha: 0.6),
          AppTheme.highlight.withValues(alpha: 0.4),
          Colors.transparent,
        ],
        stops: const [0.0, 0.3, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, y - 10, size.width, 20))
      ..strokeWidth = 1.5
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(0, y - 8, size.width, 8), paint);
  }

  @override
  bool shouldRepaint(_ScanLinePainter old) => old.progress != progress;
}
