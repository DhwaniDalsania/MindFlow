import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class ParallaxProvider extends ChangeNotifier {
  Offset _tilt = Offset.zero;
  Offset get tilt => _tilt;

  double _scrollOffset = 0;
  double get scrollOffset => _scrollOffset;

  bool _hasSensor = false;
  double _fallbackTime = 0;
  Timer? _fallbackTimer;
  StreamSubscription? _sensorSub;

  ParallaxProvider() {
    _initSensors();
  }

  void _initSensors() {
    // Listen to gyroscope events
    _sensorSub = gyroscopeEventStream().listen((GyroscopeEvent event) {
      _hasSensor = true;
      _stopFallback();
      
      // event.y is horizontal tilt, event.x is vertical tilt
      // We lerp for smoothness (0.08 as requested)
      final targetX = event.y.clamp(-1.0, 1.0);
      final targetY = event.x.clamp(-1.0, 1.0);
      
      _tilt = Offset(
        _lerp(_tilt.dx, targetX, 0.08),
        _lerp(_tilt.dy, targetY, 0.08),
      );
      notifyListeners();
    });

    // Fallback if no sensor data received within 500ms
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!_hasSensor) {
        _startFallback();
      }
    });
  }

  void _startFallback() {
    _fallbackTimer?.cancel();
    _fallbackTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      _fallbackTime += 0.016;
      
      // 6 second cycle sine wave, ±5px drift (normalized here to 1.0)
      final swayX = sin(_fallbackTime * 2 * pi / 6);
      final swayY = cos(_fallbackTime * 2 * pi / 8); // slightly different cycle for organic feel
      
      _tilt = Offset(swayX, swayY);
      notifyListeners();
    });
  }

  void _stopFallback() {
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
  }

  void updateScroll(double offset) {
    _scrollOffset = offset;
    notifyListeners();
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void dispose() {
    _sensorSub?.cancel();
    _fallbackTimer?.cancel();
    super.dispose();
  }
}
