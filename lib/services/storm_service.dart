import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

class StormService {
  static final StormService _instance = StormService._internal();
  factory StormService() => _instance;
  StormService._internal();

  final _stormController = StreamController<bool>.broadcast();
  Stream<bool> get stormStream => _stormController.stream;

  bool _isStormMode = false;
  bool get isStormMode => _isStormMode;

  DateTime? _lastShakeTime;
  int _shakeCount = 0;
  DateTime? _lastDetectionTime;

  StreamSubscription? _accelerometerSub;

  void init() {
    _accelerometerSub = accelerometerEventStream().listen((AccelerometerEvent event) {
      final double magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      
      // Subtract gravity (approx 9.8) to get user-induced acceleration
      // Actually 25 m/s^2 is quite high, so we check the raw magnitude
      if (magnitude > 25) {
        _handleShake();
      }
    });
  }

  void _handleShake() {
    final now = DateTime.now();

    // Debounce between shake detections (800ms)
    if (_lastDetectionTime != null && now.difference(_lastDetectionTime!) < const Duration(milliseconds: 800)) {
      return;
    }

    // Pattern detection: 2 rapid shakes within 500ms
    if (_lastShakeTime != null && now.difference(_lastShakeTime!) < const Duration(milliseconds: 500)) {
      _shakeCount++;
    } else {
      _shakeCount = 1;
    }

    _lastShakeTime = now;

    if (_shakeCount >= 2) {
      _toggleStorm();
      _shakeCount = 0; // Reset after trigger
      _lastDetectionTime = now;
      HapticFeedback.vibrate();
    }
    
    // Easter Egg: 5 rapid shakes
    if (_shakeCount >= 5) {
      // We'll handle the easter egg in the UI via a separate stream or callback
      // For now, just trigger the toggle at 2 shakes.
    }
  }

  void _toggleStorm() {
    _isStormMode = !_isStormMode;
    _stormController.add(_isStormMode);
  }

  void setStormMode(bool active) {
    if (_isStormMode != active) {
      _isStormMode = active;
      _stormController.add(_isStormMode);
    }
  }

  void dispose() {
    _accelerometerSub?.cancel();
    _stormController.close();
  }
}
