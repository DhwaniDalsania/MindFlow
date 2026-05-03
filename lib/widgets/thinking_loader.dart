import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/app_theme.dart';
import 'dart:math';

class ThinkingLoader extends StatefulWidget {
  const ThinkingLoader({super.key});

  @override
  State<ThinkingLoader> createState() => _ThinkingLoaderState();
}

class _ThinkingLoaderState extends State<ThinkingLoader>
    with SingleTickerProviderStateMixin {
  final List<String> _messages = [
    'Reading your thoughts...',
    'Finding patterns...',
    'Building your plan...',
    'Almost there...',
  ];
  int _msgIndex = 0;
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _ctrl.addListener(() {
      final newIdx =
          (_ctrl.value * _messages.length).floor() % _messages.length;
      if (newIdx != _msgIndex && mounted) {
        setState(() => _msgIndex = newIdx);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pulsing orb
        AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            final pulse = 1.0 + 0.15 * sin(_ctrl.value * 2 * pi);
            return Transform.scale(
              scale: pulse,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      AppTheme.primary,
                      AppTheme.highlight,
                      AppTheme.secondary,
                      AppTheme.primary,
                    ],
                    transform: GradientRotation(_ctrl.value * 6.28),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: CircleAvatar(
                    backgroundColor: Color(0xFF120328),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logo.png',
                        width: 28,
                        height: 28,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        // Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primary,
              ),
            )
                .animate(onPlay: (c) => c.repeat())
                .scaleXY(
                  begin: 0.5,
                  end: 1.3,
                  delay: Duration(milliseconds: i * 180),
                  duration: 500.ms,
                  curve: Curves.easeInOut,
                )
                .then()
                .scaleXY(begin: 1.3, end: 0.5, duration: 500.ms);
          }),
        ),

        const SizedBox(height: 20),

        // Animated message
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: Text(
            _messages[_msgIndex],
            key: ValueKey(_msgIndex),
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 14,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }
}
