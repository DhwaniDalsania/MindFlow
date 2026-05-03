import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

/// Wraps any child with a drag-based tilt effect (3-5° max).
/// Also supports long-press lift (scale + shadow).
class TiltCard extends StatefulWidget {
  final Widget child;
  final double maxTiltDegrees;
  final bool enableLift;

  const TiltCard({
    super.key,
    required this.child,
    this.maxTiltDegrees = 4.0,
    this.enableLift = true,
  });

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _liftCtrl;
  late final Animation<double> _liftScale;

  double _tiltX = 0;
  double _tiltY = 0;
  bool _lifted = false;

  @override
  void initState() {
    super.initState();
    _liftCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _liftScale = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _liftCtrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _liftCtrl.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails d, BoxConstraints box) {
    final maxRad = widget.maxTiltDegrees * pi / 180;
    setState(() {
      _tiltY = (d.localPosition.dx / box.maxWidth - 0.5) * 2 * maxRad;
      _tiltX = -(d.localPosition.dy / box.maxHeight - 0.5) * 2 * maxRad;
    });
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() {
      _tiltX = 0;
      _tiltY = 0;
    });
  }

  void _onLongPress() {
    if (!widget.enableLift) return;
    setState(() => _lifted = true);
    _liftCtrl.forward();
  }

  void _onLongPressEnd(LongPressEndDetails _) {
    setState(() => _lifted = false);
    _liftCtrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanUpdate: (d) => _onPanUpdate(d, constraints),
          onPanEnd: _onPanEnd,
          onLongPress: _onLongPress,
          onLongPressEnd: _onLongPressEnd,
          child: AnimatedBuilder(
            animation: _liftScale,
            builder: (_, child) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // perspective
                ..rotateX(_tiltX)
                ..rotateY(_tiltY)
                ..scaleByVector3(Vector3(_liftScale.value, _liftScale.value, 1.0)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  boxShadow: _lifted
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.45),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ]
                      : [],
                ),
                child: child,
              ),
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}
